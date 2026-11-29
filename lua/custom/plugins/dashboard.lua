local gh = function(repo)
    return 'https://github.com/' .. repo
end

vim.pack.add {gh 'nvimdev/dashboard-nvim'}

require('dashboard').setup {
    theme = 'hyper',
    config = {
        header = {"", "", "",
                  "███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
                  "████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
                  "██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
                  "██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
                  "██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
                  "╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
                  ""},
        shortcut = {{
            desc = ' Find File',
            group = 'Label',
            action = 'Telescope find_files',
            key = 'f'
        }, {
            desc = ' Recent Files',
            group = 'Label',
            action = 'Telescope oldfiles',
            key = 'r'
        }, {
            desc = ' Grep',
            group = 'Label',
            action = 'Telescope live_grep',
            key = 'g'
        }, {
            desc = ' Projects',
            group = 'Label',
            action = function()
                vim.fn.chdir(vim.fn.expand('~'))
                Snacks.picker.projects({
                    cwd = vim.fn.expand('~')
                })
            end,
            key = 'p'
        }, {
            desc = ' Config',
            group = 'Label',
            action = 'edit ~/.config/nvim/init.lua',
            key = 'c'
        }, {
            desc = ' Quit',
            group = 'Label',
            action = 'qa',
            key = 'q'
        }},
        project = {
            enable = false
        },
        mru = {
            enable = false
        }
    }
}

local original_guicursor = vim.go.guicursor
local dash_group = vim.api.nvim_create_augroup('DashboardCursor', {
    clear = true
})

local function hide_dashboard_cursor()
    -- Берем актуальный цвет фона темы, чтобы курсор полностью слился с ним
    local normal_hl = vim.api.nvim_get_hl(0, {
        name = 'Normal',
        link = false
    })
    local bg = normal_hl.bg or '#000000'

    vim.api.nvim_set_hl(0, 'DashboardHiddenCursor', {
        fg = bg,
        bg = bg,
        nocombine = true
    })

    -- Делаем курсор линией шириной 1% и красим в цвет фона (обходит баг Neovide с blend=100)
    vim.opt.guicursor = 'a:ver1-DashboardHiddenCursor'
end

-- Скрываем курсор при входе в буфер, смене темы или после закрытия окон/пикеров
vim.api.nvim_create_autocmd({'FileType', 'BufEnter', 'WinEnter', 'ColorScheme'}, {
    group = dash_group,
    callback = function()
        if vim.bo.filetype == 'dashboard' then
            vim.schedule(function()
                if vim.bo.filetype == 'dashboard' then
                    hide_dashboard_cursor()
                end
            end)
        end
    end
})

-- Восстанавливаем нормальный курсор при уходе с дашборда
vim.api.nvim_create_autocmd('BufLeave', {
    group = dash_group,
    callback = function()
        if vim.bo.filetype == 'dashboard' then
            vim.schedule(function()
                if vim.bo.filetype ~= 'dashboard' then
                    vim.opt.guicursor = original_guicursor
                end
            end)
        end
    end
})

-- Быстрый возврат на стартовую страницу (dashboard), закрытие всех панелей и очистка буферов
vim.keymap.set('n', '<A-BS>', function()
    -- 1. Проверяем несохранённые файлы
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted and vim.bo[buf].modified then
            vim.notify(
                'Есть несохранённые файлы! Сначала сохрани (:wa) или закрой их вручную.',
                vim.log.levels.WARN)
            return
        end
    end

    -- 2. Закрываем Aerial и Snacks Explorer
    local ok_aerial, aerial = pcall(require, 'aerial')
    if ok_aerial then
        aerial.close_all()
    end
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
        if ft == 'snacks_picker_list' or ft == 'snacks_picker_input' or ft == 'aerial' then
            pcall(vim.api.nvim_win_close, win, true)
        end
    end

    -- 3. Оставляем одно окно, сбрасываем директорию на ~ и открываем Dashboard
    vim.cmd('silent! only')
    vim.fn.chdir(vim.fn.expand('~'))
    vim.cmd('Dashboard')

    local dash_buf = vim.api.nvim_get_current_buf()

    -- 4. Удаляем все остальные буферы (кроме самого Dashboard)
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if buf ~= dash_buf and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
            pcall(vim.api.nvim_buf_delete, buf, {
                force = false
            })
        end
    end

    -- 5. Финальная зачистка после рендера, чтобы не оставалось полосы WinSeparator
    vim.schedule(function()
        if ok_aerial then
            aerial.close_all()
        end
        vim.cmd('silent! only')
    end)
end, {
    desc = 'Open home'
})

