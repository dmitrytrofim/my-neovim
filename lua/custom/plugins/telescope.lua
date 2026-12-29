-- lua/custom/plugins/telescope.lua
local gh = function(repo)
    return 'https://github.com/' .. repo
end

vim.pack.add {gh 'nvim-lua/plenary.nvim', gh 'nvim-telescope/telescope.nvim',
              gh 'nvim-telescope/telescope-ui-select.nvim'}

local telescope = require('telescope')
local actions = require('telescope.actions')
local action_layout = require('telescope.actions.layout')
local action_state = require('telescope.actions.state')
local previewers = require('telescope.previewers')

local function telescope_preview_scroll(dir)
    return function(prompt_bufnr)
        local picker = action_state.get_current_picker(prompt_bufnr)
        local win = picker and picker.previewer and picker.previewer.state and picker.previewer.state.winid
        if not (win and vim.api.nvim_win_is_valid(win)) then
            return
        end
        vim.api.nvim_win_call(win, function()
            if dir == 'left' or dir == 'right' then
                local view = vim.fn.winsaveview()
                local delta = dir == 'right' and 15 or -15
                view.leftcol = math.max(0, view.leftcol + delta)
                vim.fn.winrestview(view)
            elseif dir == 'down' then
                local tc = vim.api.nvim_replace_termcodes('20<C-e>', true, false, true)
                vim.cmd('normal! ' .. tc)
            elseif dir == 'up' then
                local tc = vim.api.nvim_replace_termcodes('20<C-y>', true, false, true)
                vim.cmd('normal! ' .. tc)
            end
        end)
    end
end

telescope.setup {
    defaults = {
        cycle_layout_list = {{
            layout_strategy = 'vertical',
            layout_config = {
                width = 0.96,
                height = 0.96,
                preview_height = 0.75,
                mirror = false
            }
        }, {
            layout_strategy = 'horizontal',
            layout_config = {
                width = 0.80,
                height = 0.80,
                preview_width = 0.55
            }
        }},

        mappings = {
            i = {
                ['<Esc>'] = false,
                ['<A-m>'] = action_layout.cycle_layout_next,
                ['<C-h>'] = telescope_preview_scroll('left'),
                ['<C-l>'] = telescope_preview_scroll('right'),
                ['<C-j>'] = telescope_preview_scroll('down'),
                ['<C-k>'] = telescope_preview_scroll('up')

            },
            n = {
                ['<Esc>'] = actions.close,
                ['l'] = actions.select_default,
                ['m'] = action_layout.cycle_layout_next,
                ['<C-h>'] = telescope_preview_scroll('left'),
                ['<C-l>'] = telescope_preview_scroll('right'),
                ['<C-j>'] = telescope_preview_scroll('down'),
                ['<C-k>'] = telescope_preview_scroll('up')

            }
        },
        buffer_previewer_maker = function(filepath, bufnr, opts)
            filepath = vim.fn.expand(filepath)
            local ext = filepath:match("^.+%.(.+)$")
            local image_exts = {
                png = true,
                jpg = true,
                jpeg = true,
                gif = true,
                webp = true,
                ico = true,
                svg = true
            }

            if ext and image_exts[ext:lower()] then
                local stat = vim.uv.fs_stat(filepath)
                local size_kb = stat and string.format("%.1f KB", stat.size / 1024) or "неизвестно"
                local info = vim.fn.system({"file", "-b", filepath}):gsub("\n", "")

                local lines = {"Файл:       " .. vim.fn.fnamemodify(filepath, ":t"),
                               "Размер:     " .. size_kb, "Параметры:  " .. info, "",
                               "Нажмите Enter, чтобы открыть в imv"}

                vim.schedule(function()
                    if vim.api.nvim_buf_is_valid(bufnr) then
                        vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
                    end
                end)
            else
                previewers.buffer_previewer_maker(filepath, bufnr, opts)
            end
        end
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
