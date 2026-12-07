local vars = require 'custom.vars'
local indent = tostring(vars.indent_width)

-- lua/custom/plugins/conform.lua
vim.pack.add {'https://github.com/stevearc/conform.nvim'}

-- Генерируем дефолтный конфиг для prettierd на основе vars.indent_width,
-- чтобы он работал в проектах без локального .prettierrc
local default_prettierrc = vim.fn.stdpath('cache') .. '/default.prettierrc.json'
vim.fn.writefile({vim.json.encode({
    tabWidth = vars.indent_width,
    useTabs = false,
    htmlWhitespaceSensitivity = 'ignore',
    bracketSameLine = true
})}, default_prettierrc)

require('conform').setup {
    -- Важно: format_after_save работает асинхронно ПОСЛЕ записи и не блокирует Neovide
    -- Либо убери его совсем, если форматируешь только по F5 и <leader>f
    format_after_save = {
        lsp_format = 'fallback'
    },
    formatters_by_ft = {
        javascript = {
            'prettierd',
            'prettier',
            stop_after_first = true
        },
        typescript = {
            'prettierd',
            'prettier',
            stop_after_first = true
        },
        javascriptreact = {
            'prettierd',
            'prettier',
            stop_after_first = true
        },
        typescriptreact = {
            'prettierd',
            'prettier',
            stop_after_first = true
        },
        json = {
            'prettierd',
            'prettier',
            stop_after_first = true
        },
        jsonc = {
            'prettierd',
            'prettier',
            stop_after_first = true
        },
        css = {
            'prettierd',
            'prettier',
            stop_after_first = true
        },
        scss = {
            'prettierd',
            'prettier',
            stop_after_first = true
        },
        html = {
            'prettierd',
            'prettier',
            stop_after_first = true
        }
    },
    formatters = {
        prettierd = {
            env = {
                PRETTIERD_DEFAULT_CONFIG = default_prettierrc
            }
        },
        prettier = {
            prepend_args = {'--tab-width', indent, '--use-tabs', 'false', '--html-whitespace-sensitivity', 'ignore',
                            '--bracket-same-line'}
        }
    }
}

local function format_and_save()
    require('conform').format({
        async = true,
        lsp_format = 'fallback'
    }, function()
        -- Сохраняем все изменённые файлы в любом случае, даже если форматтер выдал ошибку
        vim.cmd('silent! noautocmd wa')
    end)
end

-- F5: форматировать и сохранить (normal)
vim.keymap.set('n', '<F5>', format_and_save, {
    desc = 'Форматировать и сохранить все файлы'
})

-- F5: форматировать и сохранить (insert)
vim.keymap.set('i', '<F5>', function()
    vim.cmd('stopinsert')
    format_and_save()
end, {
    desc = 'Форматировать и сохранить все файлы'
})
