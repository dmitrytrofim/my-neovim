local vars = require 'custom.vars'

local gh = function(repo)
    return 'https://github.com/' .. repo
end

vim.pack.add {gh 'L3MON4D3/LuaSnip', {
    src = gh 'saghen/blink.cmp',
    version = vim.version.range('1.*')
}}

require('blink.cmp').setup {
    keymap = {
        preset = 'default',
        ['<Esc>'] = {'fallback'},
        ['<CR>'] = {function()
            local line = vim.api.nvim_get_current_line()
            local col = vim.api.nvim_win_get_cursor(0)[2]
            local before = line:sub(col, col)
            local after = line:sub(col + 1, col + 1)

            -- 1. Разрыв между скобками {} или тегами >< с точным сохранением отступа
            if (before == '{' and after == '}') or (before == '>' and after == '<') then
                local ok_ls, luasnip = pcall(require, 'luasnip')
                if ok_ls and luasnip.in_snippet() then
                    luasnip.unlink_current()
                end
                local keys = vim.api.nvim_replace_termcodes('<CR><C-o>O<C-t>', true, false, true)
                vim.api.nvim_feedkeys(keys, 'n', false)
                return true
            end

            -- 2. Сбрасываем активный сниппет перед обычным переносом
            local ok_ls, luasnip = pcall(require, 'luasnip')
            if ok_ls and luasnip.in_snippet() then
                luasnip.unlink_current()
            end

            return false
        end, 'fallback'},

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
            ['<Right>'] = {'accept', 'fallback'},
            ['<C-j>'] = {'select_next', 'fallback'},
            ['<C-k>'] = {'select_prev', 'fallback'},
            ['<C-l>'] = {'accept', 'fallback'}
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
    pattern = {'html', 'css', 'scss', 'javascript', 'typescript', 'javascriptreact', 'typescriptreact', 'vue', 'xml'},
    group = vim.api.nvim_create_augroup('WebIndentSettings', {
        clear = true
    }),
    callback = function()
        vim.opt_local.indentexpr = ''
        vim.opt_local.smartindent = false
        vim.opt_local.cindent = false
        vim.opt_local.autoindent = true

        vim.opt_local.expandtab = true
        vim.opt_local.shiftwidth = vars.indent_width
        vim.opt_local.tabstop = vars.indent_width
        vim.opt_local.softtabstop = vars.indent_width
    end
})
