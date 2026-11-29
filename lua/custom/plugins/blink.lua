local vars = require 'custom.vars'

local gh = function(repo)
    return 'https://github.com/' .. repo
end

vim.pack.add {gh 'L3MON4D3/LuaSnip', {
    src = gh 'saghen/blink.cmp',
    version = vim.version.range('1.*')
}}

require('luasnip').setup {}

require('blink.cmp').setup {
    keymap = {
        preset = 'default',
        -- Твоя фишка: При нажатии <Esc> сначала принудительно очищаем сниппет, затем скрываем меню
        -- В файле lua/custom/plugins/blink.lua внутри keymap = { ... }
        ['<CR>'] = {'fallback'}, -- Enter всегда просто переносит строку и никогда не принимает подсказки
        ['<Tab>'] = {'accept', 'snippet_forward', 'fallback'},
        ['<S-Tab>'] = {'snippet_backward', 'select_prev', 'fallback'},
        ['<C-l>'] = {'accept', 'fallback'},
        ['<Up>'] = {'select_prev', 'fallback'},
        ['<Down>'] = {'select_next', 'fallback'},
        ['<C-j>'] = {'select_next', 'fallback'},
        ['<C-k>'] = {'select_prev', 'fallback'}
    },

    cmdline = {
        enabled = true,
        completion = {
            menu = {
                auto_show = true -- <--- ВОТ ЭТО включает автопоказ в командной строке
            }
        },
        keymap = {
            preset = 'cmdline',
            ['<Tab>'] = {'accept', 'fallback'},
            ['<S-Tab>'] = {'select_prev', 'fallback'},
            ['<Up>'] = {'select_prev', 'fallback'},
            ['<Down>'] = {'select_next', 'fallback'},
            ['<Right>'] = {'accept', 'fallback'}
        }
    },

    sources = {
        default = {'lsp', 'path', 'snippets', 'buffer'}
    },

    snippets = {
        preset = 'luasnip'
    },

    fuzzy = {
        implementation = 'lua'
    },

    completion = {
        trigger = {
            show_on_insert_on_trigger_character = false, -- Твоя настройка: не открывать при вводе спецсимволов
            show_on_trigger_character = true,
            show_on_keyword = true,
            prefetch_on_insert = true
        },
        list = {
            selection = {
                preselect = true,
                auto_insert = false
            }
        },
        menu = {
            auto_show = true,
            auto_show_delay_ms = 50 -- задержка 50мс перед показом
        },
        documentation = {
            auto_show = true,
            auto_show_delay_ms = 100 -- задержка перед показом описания (можно поставить 0 или 200)
        }
    }
}

vim.api.nvim_create_autocmd('FileType', {
    pattern = {'html', 'javascript', 'typescript', 'javascriptreact', 'typescriptreact', 'vue', 'xml'},
    group = vim.api.nvim_create_augroup('WebIndentSettings', {
        clear = true
    }),
    callback = function()
        -- Отключаем старый smartindent, чтобы он не мешал ESLint/Prettier
        vim.opt_local.indentexpr = ''
        vim.opt_local.smartindent = false
        vim.opt_local.autoindent = true

        -- NOTE: определение «проект уже задал отступы» здесь ненадёжно.
        -- FileType приходит ДО LspAttach/editorconfig, поэтому shiftwidth
        -- в этот момент ещё дефолтный. Оставляем как было — на перепроверку.
        -- Vim-way: вынести 2 пробела в ftplugin/javascript.lua (и т.д.),
        -- либо отдать editorconfig / LSP.
        local current_sw = vim.bo.shiftwidth
        if current_sw == 8 or current_sw == 0 then
            vim.opt_local.expandtab = true
            vim.opt_local.shiftwidth = vars.indent_width
            vim.opt_local.tabstop = vars.indent_width
            vim.opt_local.softtabstop = vars.indent_width
        end

        vim.keymap.set('i', '<CR>', function()
            -- 1. СНАЧАЛА проверяем символы слева и справа от курсора для разрыва ><
            -- Если курсор стоит между тегами (например, <div>|</div>), всегда делаем разрыв с отступом
            local line = vim.api.nvim_get_current_line()
            local col = vim.api.nvim_win_get_cursor(0)[2]
            local before = line:sub(col, col)
            local after = line:sub(col + 1, col + 1)

            if before == '>' and after == '<' then
                local ok_ls, luasnip = pcall(require, 'luasnip')
                if ok_ls and luasnip.in_snippet() then
                    luasnip.unlink_current()
                end

                local keys = vim.api.nvim_replace_termcodes('<CR><C-o>O<C-t>', true, false, true)
                vim.api.nvim_feedkeys(keys, 'n', false)
                return
            end

            -- 2. Если мы НЕ между тегами и открыто меню blink.cmp — принимаем подсказку
            local ok_blink, blink = pcall(require, 'blink.cmp')
            if ok_blink and blink.is_visible() then
                blink.accept()
                return
            end

            -- 3. Если меню закрыто — сбрасываем активный сниппет, чтобы палочки-подсказки исчезли
            local ok_ls, luasnip = pcall(require, 'luasnip')
            if ok_ls and luasnip.in_snippet() then
                luasnip.unlink_current()
            end

            -- 4. Обычный перенос строки
            local cr = vim.api.nvim_replace_termcodes('<CR>', true, false, true)
            vim.api.nvim_feedkeys(cr, 'n', false)
        end, {
            buffer = true,
            silent = true
        })

    end
})
