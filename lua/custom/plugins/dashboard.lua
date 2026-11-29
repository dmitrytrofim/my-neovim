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
                Snacks.picker.projects()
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

-- Быстрый возврат на стартовую страницу (dashboard) и закрытие всех сплитов
vim.keymap.set('n', '<A-BS>', function()
    local ok, aerial = pcall(require, 'aerial')
    if ok then
        aerial.close_all()
    end
    vim.cmd('silent! only')
    vim.fn.chdir(vim.fn.expand('~'))
    vim.cmd('Dashboard')

    -- Страховка: если Aerial успел переоткрыться при смене буфера, закрываем его после рендера
    vim.schedule(function()
        if ok then
            aerial.close_all()
        end
        vim.cmd('silent! only')
    end)
end, {
    desc = 'Open home'
})
