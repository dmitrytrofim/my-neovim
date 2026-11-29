-- lua/custom/plugins/telescope.lua
local gh = function(repo)
    return 'https://github.com/' .. repo
end

vim.pack.add {gh 'nvim-lua/plenary.nvim', gh 'nvim-telescope/telescope.nvim',
              gh 'nvim-telescope/telescope-ui-select.nvim'}

local telescope = require('telescope')
local actions = require('telescope.actions')

telescope.setup {
    defaults = {
        mappings = {
            i = {
                ['<Esc>'] = actions.close
            }
        }
    },
    pickers = {
        -- Позволяет удалять метки прямо из списка <leader>mm по Ctrl+d или dd
        marks = {
            mappings = {
                i = {
                    ['<C-d>'] = actions.delete_mark
                },
                n = {
                    ['dd'] = actions.delete_mark
                }
            }
        }
    },
    extensions = {
        ['ui-select'] = {require('telescope.themes').get_dropdown {}}
    }
}

pcall(telescope.load_extension, 'ui-select')

local builtin = require('telescope.builtin')

local function get_root()
    return vim.fs.root(0, {'.git', 'package.json', 'Makefile', 'go.mod', 'Cargo.toml'}) or vim.fn.getcwd()
end

vim.keymap.set('n', '<F3>', function()
    builtin.find_files({
        cwd = get_root()
    })
end, {
    desc = 'Find files (Project Root)'
})

vim.keymap.set('n', '<F4>', function()
    builtin.live_grep({
        cwd = get_root()
    })
end, {
    desc = 'Search by Grep (Project Root)'
})

vim.keymap.set({'n', 'v'}, '<leader>tg', function()
    builtin.grep_string({
        cwd = get_root()
    })
end, {
    desc = '[T]elescope [G]rep word under cursor'
})

vim.keymap.set('n', '<leader>tr', builtin.resume, {
    desc = '[T]elescope [R]esume last search'
})
vim.keymap.set('n', '<leader>td', builtin.diagnostics, {
    desc = '[T]elescope [D]iagnostics'
})
vim.keymap.set('n', '<leader>th', builtin.help_tags, {
    desc = '[T]elescope [H]elp'
})
vim.keymap.set('n', '<leader>tk', builtin.keymaps, {
    desc = '[T]elescope [K]eymaps'
})
vim.keymap.set('n', '<leader>t.', builtin.oldfiles, {
    desc = '[T]elescope Recent Files'
})

