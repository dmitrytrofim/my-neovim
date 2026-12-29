vim.pack.add {'https://github.com/folke/snacks.nvim', 'https://github.com/nvim-tree/nvim-web-devicons'}

local ok, snacks = pcall(require, 'snacks')
if not ok then
    vim.notify('snacks.nvim не установлен. Запусти :lua vim.pack.update()', vim.log.levels.WARN)
    return
end

local function open_in_imv(raw_path)
    if not raw_path or raw_path == '' then
        return false
    end

    local buf_dir = vim.fn.expand('%:p:h')
    local root = vim.fs.root(0, {'.git', 'package.json', 'tsconfig.json', 'index.html', 'vite.config.js',
                                 'vite.config.ts'}) or vim.fn.getcwd()
    local clean_path = raw_path:gsub('^@/', ''):gsub('^/', '')

    local candidates = {vim.fn.expand(raw_path), buf_dir .. '/' .. raw_path, root .. '/src/' .. clean_path,
                        root .. '/public/' .. clean_path, root .. '/' .. clean_path}

    for _, candidate in ipairs(candidates) do
        if vim.fn.filereadable(candidate) == 1 then
            local full_path = vim.fn.fnamemodify(candidate, ':p')
            vim.fn.jobstart({'imv', '-n', vim.fn.fnamemodify(full_path, ':t'), vim.fn.fnamemodify(full_path, ':h')}, {
                detach = true
            })
            return true
        end
    end

    vim.notify('Картинка не найдена: ' .. raw_path, vim.log.levels.WARN)
    return false
end

_G.Snacks = snacks

-- Открываем пикер проектов напрямую, без создания пустого буфера
_G.OpenProjects = function()
    Snacks.picker.projects()
end

vim.g.snacks_animate = false

local function snacks_preview_scroll(dir)
    return function(picker)
        local win = picker.preview and picker.preview.win and picker.preview.win.win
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

snacks.setup {
    -- Включаем модуль image: в Neovide без Kitty-протокола он автоматически
    -- подхватит chafa или конвертацию для превью в пикерах
    image = {
        enabled = false,
        doc = {
            enabled = false -- отключаем рендер внутри markdown-буферов (в Neovide не работает)
        }
    },
    picker = {
        enabled = true,
        previewers = {
            diff = {
                wo = {
                    wrap = false
                }
            }
        },
        actions = {
            preview_scroll_left = snacks_preview_scroll('left'),
            preview_scroll_right = snacks_preview_scroll('right'),
            preview_scroll_down = snacks_preview_scroll('down'),
            preview_scroll_up = snacks_preview_scroll('up')
        },
        win = {
            preview = {
                wo = {
                    wrap = false
                }
            },
            input = {
                keys = {
                    ['<Esc>'] = {
                        'focus_list',
                        mode = {'i'}
                    },
                    ['l'] = {
                        'confirm',
                        mode = {'n'}
                    },
                    ['h'] = {
                        'close',
                        mode = {'n'}
                    },
                    ['<A-m>'] = {
                        'toggle_maximize',
                        mode = {'n'}
                    },
                    ['<C-h>'] = {
                        'preview_scroll_left',
                        mode = {'i', 'n'}
                    },
                    ['<C-l>'] = {
                        'preview_scroll_right',
                        mode = {'i', 'n'}
                    },
                    ['<C-j>'] = {
                        'preview_scroll_down',
                        mode = {'i', 'n'}
                    },
                    ['<C-k>'] = {
                        'preview_scroll_up',
                        mode = {'i', 'n'}
                    }
                }
            },
            list = {
                keys = {
                    ['l'] = 'confirm',
                    ['h'] = 'close',
                    ['d'] = 'bufdelete',
                    ['m'] = 'toggle_maximize',
                    ['<C-h>'] = 'preview_scroll_left',
                    ['<C-l>'] = 'preview_scroll_right',
                    ['<C-j>'] = 'preview_scroll_down',
                    ['<C-k>'] = 'preview_scroll_up'
                }
            }
        },
        sources = {
            buffers = {
                focus = 'list',
                filter = {
                    filter = function(item)
                        -- Скрываем пустые буферы
                        if not item.file or item.file == '' then
                            return false
                        end
                        -- Скрываем служебные буферы (терминалы, окна помощи, quickfix)
                        if item.buf and vim.bo[item.buf].buftype ~= '' then
                            return false
                        end
                        -- Скрываем виртуальные URI-буферы (health://, fugitive://, oil:// и т.д.)
                        if item.file:match('^[a-zA-Z0-9_-]+://') then
                            return false
                        end
                        -- Скрываем временные скратч-буферы
                        return not item.file:match('%[Scratch%]')
                    end
                }

            },
            projects = {
                focus = 'list',
                dirs = {"~/Main/WebDev/practice", "~/Main/WebDev"},
                -- Переопределяем действие при нажатии Enter:
                confirm = function(picker, item)
                    if not item then
                        return
                    end
                    -- Меняем рабочую директорию и сразу открываем файлы внутри этого же окна пикера
                    vim.fn.chdir(item.file)
                    picker:action("picker_files")
                end
            },
            explorer = {
                auto_close = false,
                win = {
                    list = {
                        keys = {
                            ["<Left>"] = "explorer_close",
                            ["H"] = "explorer_close_all",
                            ["<Right>"] = "confirm_smart",
                            ["<CR>"] = "confirm_smart",
                            ["l"] = "confirm_smart"
                        }
                    }
                },
                actions = {
                    confirm_smart = function(picker, item, action)
                        if not item then
                            return
                        end
                        if not item.dir then
                            local path = Snacks.picker.util.path(item)
                            local ext = path and path:match('%.([^%.]+)$')
                            local img_exts = {
                                png = true,
                                jpg = true,
                                jpeg = true,
                                gif = true,
                                webp = true,
                                svg = true,
                                ico = true,
                                bmp = true,
                                avif = true,
                                tiff = true
                            }
                            if ext and img_exts[ext:lower()] then
                                open_in_imv(path)
                                return
                            end

                        end

                        require('snacks.explorer.actions').actions.confirm(picker, item, action)

                        if not item.dir then
                            vim.schedule(function()
                                if not picker.closed then
                                    picker:close()
                                end
                            end)
                        end
                    end
                }
            }
        }
    },
    terminal = {
        enabled = true
    },
    notifier = {
        enabled = true
    },
    indent = {
        enabled = true,
        indent = {
            char = " ", -- пробел для фоновых (серых) линий
            only_scope = true
        },
        animate = {
            enabled = false
        },
        scope = {
            enabled = true,
            char = "│", -- сплошная черта для текущей секции
            hl = "SnacksIndentScope"
        }
    },
    scope = {
        enabled = true
    },
    scroll = {
        enabled = false
    },
    explorer = {
        enabled = true
    },
    dashboard = {
        enabled = false
    }
}

-- Открываем картинки из проводника/пикера сразу через imv -s shrink вместо сырых байтов в буфере
vim.api.nvim_create_autocmd('BufReadCmd', {
    pattern = {'*.png', '*.jpg', '*.jpeg', '*.gif', '*.webp', '*.svg', '*.ico', '*.bmp', '*.avif', '*.tiff', '*.PNG',
               '*.JPG', '*.JPEG', '*.GIF', '*.WEBP', '*.SVG', '*.ICO', '*.BMP', '*.AVIF', '*.TIFF'},
    callback = function(ev)
        open_in_imv(ev.file)
        vim.schedule(function()
            if vim.api.nvim_buf_is_valid(ev.buf) then
                vim.api.nvim_buf_delete(ev.buf, {
                    force = true
                })
            end
        end)
    end
})

vim.keymap.set('n', '<leader>p', function()
    open_in_imv(vim.fn.expand('<cfile>'))
end, {
    desc = '[P]review image'
})
vim.keymap.set("n", "<F1>", function()
    Snacks.picker.buffers()
end, {
    desc = "Buffers"
})
vim.keymap.set("n", "<F2>", function()
    Snacks.explorer()
end, {
    desc = "Explorer"
})
vim.keymap.set('n', 'H', '<cmd>bprevious<cr>', {
    desc = 'Предыдущий буфер'
})
vim.keymap.set('n', 'L', '<cmd>bnext<cr>', {
    desc = 'Следующий буфер'
})
-- Список изменённых файлов в Git (1 файл = 1 строка + счётчик + превью)
vim.keymap.set('n', '<leader>hf', function()
    require('snacks').picker.git_status({
        focus = 'list'
    })
end, {
    desc = 'Git modified [F]iles (список изменённых файлов)'
})
