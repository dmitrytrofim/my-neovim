-- ============================================================
-- lua/custom/autocmds.lua
-- Автокоманды: защита readonly-буферов, web-indent, терминал, autoread.
-- Подключается из init.lua: require 'custom.autocmds'
-- ============================================================
-- ------------------------------------------------------------
-- Защита от случайных нажатий в read-only и служебных буферах
-- ------------------------------------------------------------
local readonly_protection_group = vim.api.nvim_create_augroup('ReadonlyProtection', {
    clear = true
})

-- filetype'ы, где readonly — это норма, а не защита от случайного ввода.
-- NOTE: дополни своими по факту (:set ft? в нужном буфере).
local readonly_skip_ft = {
    snacks_picker_input = true,
    snacks_picker_list = true,
    snacks_explorer = true,
    snacks_terminal = true,
    snacks_notif = true,
    snacks_win = true,
    noice = true,
    lazy = true,
    mason = true,
    help = true,
    qf = true,
    dashboard = true,
    codecompanion = true -- проверь фактический ft у chat/history
}

-- Клавиши, которые реально опасны в readonly-буфере.
-- NOTE: c/C/s/S сюда осознанно НЕ включены — в readonly они просто дают
-- ошибку (нормальный фидбэк), а блокировать их маппингом — сомнительно.
local readonly_block_keys = {'i', 'I', 'a', 'A', 'o', 'O'}

-- Снимаем <Nop>-маппинги, если буфер снова стал изменяемым.
-- Иначе они висят мёртвым грузом до закрытия буфера.
local function readonly_unmap(bufnr)
    for _, key in ipairs(readonly_block_keys) do
        pcall(vim.keymap.del, 'n', key, {
            buffer = bufnr
        })
    end
end

vim.api.nvim_create_autocmd({'BufWinEnter', 'BufEnter'}, {
    group = readonly_protection_group,
    pattern = '*',
    callback = function()
        local bufnr = vim.api.nvim_get_current_buf()

        -- Служебные буферы не трогаем
        if readonly_skip_ft[vim.bo[bufnr].filetype] then
            return
        end
        -- terminal/prompt/nofile/quickfix/help и пр. — не трогаем
        local bt = vim.bo[bufnr].buftype
        if bt ~= '' and bt ~= 'acwrite' then
            return
        end

        if not vim.bo[bufnr].modifiable or vim.bo[bufnr].readonly then
            for _, key in ipairs(readonly_block_keys) do
                vim.keymap.set('n', key, '<Nop>', {
                    buffer = bufnr,
                    silent = true,
                    nowait = true
                })
            end
        else
            -- Буфер изменяем — на всякий случай снимаем возможные <Nop>
            readonly_unmap(bufnr)
        end
    end
})

-- Если readonly/modifiable меняется на лету (:set ma / :set noma) —
-- приводим маппинги в соответствие.
vim.api.nvim_create_autocmd('OptionSet', {
    group = readonly_protection_group,
    pattern = {'readonly', 'modifiable'},
    callback = function()
        local bufnr = vim.api.nvim_get_current_buf()
        if readonly_skip_ft[vim.bo[bufnr].filetype] then
            return
        end
        local bt = vim.bo[bufnr].buftype
        if bt ~= '' and bt ~= 'acwrite' then
            return
        end

        if not vim.bo[bufnr].modifiable or vim.bo[bufnr].readonly then
            for _, key in ipairs(readonly_block_keys) do
                vim.keymap.set('n', key, '<Nop>', {
                    buffer = bufnr,
                    silent = true,
                    nowait = true
                })
            end
        else
            readonly_unmap(bufnr)
        end
    end
})

-- Терминал: мгновенный выход из terminal-mode по <Esc>
local term_group = vim.api.nvim_create_augroup('TerminalEscFix', {
    clear = true
})

vim.api.nvim_create_autocmd('TermOpen', {
    group = term_group,
    callback = function(event)
        -- NOTE: 'timeoutlen' — глобальная опция, opt_local писал в глобал.
        -- Для точного маппинга <Esc> задержка не нужна, поэтому строку убрали.
        -- Если нужен ttimeoutlen для терминальных escape-последовательностей —
        -- ему место в options.lua (vim.opt.ttimeoutlen = 10).
        vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]], {
            buffer = event.buf,
            silent = true,
            desc = 'Instant escape terminal mode'
        })
    end
})

-- Автообновление файлов при внешних изменениях
local autoread_group = vim.api.nvim_create_augroup('AutoReadReload', {
    clear = true
})

-- NOTE: CursorHold при updatetime=250 — это checktime каждые 250 мс
-- бездействия (stat() по буферам). На локальном SSD незаметно, на сетевой
-- ФС / большом репо — лишний I/O. FocusGained + BufEnter обычно хватает.
-- Оставляем CursorHold осознанно — на перепроверку поведения.
vim.api.nvim_create_autocmd({'FocusGained', 'BufEnter', 'CursorHold'}, {
    group = autoread_group,
    pattern = '*',
    callback = function()
        if vim.fn.mode() ~= 'c' then
            vim.cmd('checktime')
        end
    end,
    desc = 'Перечитывать файл с диска при внешних изменениях'
})

-- Удобная навигация в окне Quickfix (список меток, ошибок и т.д.)
vim.api.nvim_create_autocmd('FileType', {
    pattern = 'qf',
    group = vim.api.nvim_create_augroup('QuickfixNavigation', {
        clear = true
    }),
    callback = function(event)
        local opts = {
            buffer = event.buf,
            silent = true
        }

        vim.keymap.set('n', 'l', '<CR>', opts)
        vim.keymap.set('n', 'q', '<cmd>cclose<CR>', opts)
    end
})

-- После загрузки сессии закрываем все лишние сплиты, оставляя одно окно
vim.api.nvim_create_autocmd('SessionLoadPost', {
    group = vim.api.nvim_create_augroup('single-window-session', {
        clear = true
    }),
    callback = function()
        vim.cmd('silent! only')
    end
})

-- Hover-подсказка при удержании курсора
vim.api.nvim_create_autocmd("CursorHold", {
    callback = function()
        vim.diagnostic.open_float(nil, {
            focusable = false
        })
    end
})

local inlay_hints_group = vim.api.nvim_create_augroup("DisableInlayHints", {
    clear = true
})
vim.api.nvim_create_autocmd("LspAttach", {
    group = inlay_hints_group,
    callback = function(args)
        vim.lsp.inlay_hint.enable(false, {
            bufnr = args.buf
        })
    end
})

-- [[ Авто-cd в корень проекта ]]
-- Заменяет LazyVim-переменную vim.g.root_spec на нативные маркеры.
local root_markers = {".git", "package.json", "tsconfig.json", "vite.config.ts", "vite.config.js"}
local project_cwd_group = vim.api.nvim_create_augroup("ProjectRootCwd", {
    clear = true
})

vim.api.nvim_create_autocmd({"BufEnter", "BufReadPost", "VimEnter"}, {
    group = project_cwd_group,
    callback = function()
        if vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= "" then
            local root = vim.fs.root(0, root_markers)
            if root and root ~= vim.fn.getcwd() then
                vim.cmd("cd " .. vim.fn.fnameescape(root))
            end
        end
    end
})
