local gh = function(repo)
    return 'https://github.com/' .. repo
end

vim.pack.add {gh 'stevearc/aerial.nvim'}

require('aerial').setup {
    backends = {
        _ = {'lsp', 'treesitter', 'markdown', 'man'},
        javascriptreact = {'treesitter', 'lsp'},
        typescriptreact = {'treesitter', 'lsp'},
        html = {'treesitter'}
    },

    -- Делаем панель заметно шире, чтобы влезали теги с классами и длинные имена
    layout = {
        max_width = {85, 0.35},
        min_width = 50,
        default_direction = 'right',
        placement = 'window'
    },

    nerd_font = true,

    icons = {
        Struct = '' -- Иконка тега <> вместо монеток (если покажет квадрат, замени на '<>')
    },

    show_guides = true,
    guides = {
        mid_item = '├─',
        last_item = '└─',
        nested_top = '│ ',
        whitespace = '  '
    },

    -- Возвращаем переменные и константы (чтобы видеть хуки, пропсы и стрелочные функции)
    filter_kind = {
        _ = {'Class', 'Constructor', 'Enum', 'Function', 'Interface', 'Module', 'Method', 'Struct', 'TypeParameter',
             'Variable', 'Constant'},
        html = {'Struct'},
        javascriptreact = {'Function', 'Class', 'Struct', 'Method', 'Interface', 'TypeParameter', 'Variable', 'Constant'},
        typescriptreact = {'Function', 'Class', 'Struct', 'Method', 'Interface', 'TypeParameter', 'Variable', 'Constant'}
    },

    -- Дописываем классы строго из className / class + разделяем иконки React-компонентов и HTML-тегов
    post_parse_symbol = function(bufnr, item, ctx)
        -- 1. Переменная/константа с вызовом хука (= use...) -> иконка Function
        if (item.kind == 'Variable' or item.kind == 'Constant') and item.lnum then
            local lines = vim.api.nvim_buf_get_lines(bufnr, item.lnum - 1, item.lnum, false)
            local line = table.concat(lines, ' ')
            local hook_name = line:match('=%s*(use[%w_]+)%s*[<(]')
            if hook_name then
                item.kind = 'Function'
            end
        end

        -- 2. Если это функция-компонент (с заглавной буквы), ищем внутри хуки-вызовы без присваивания (useEffect, useClickOutside и т.д.)
        if item.kind == 'Function' and item.name:match('^[A-Z]') and item.lnum and item.end_lnum then
            item.children = item.children or {}
            local lines = vim.api.nvim_buf_get_lines(bufnr, item.lnum - 1, item.end_lnum, false)
            for idx, l in ipairs(lines) do
                local hook = l:match('^%s*(use[%w_]+)%s*[<(]')
                if hook then
                    local lnum = item.lnum + idx - 1
                    -- Ищем закрывающую скобку хука на том же уровне отступа, чтобы работала подсветка всего блока хука
                    local indent = l:match('^(%s*)') or ''
                    local end_lnum = lnum
                    for j = idx + 1, #lines do
                        if lines[j]:match('^' .. indent .. '[%)}%]]') then
                            end_lnum = item.lnum + j - 1
                            break
                        end
                    end

                    table.insert(item.children, {
                        kind = 'Function',
                        name = hook,
                        level = (item.level or 0) + 1,
                        lnum = lnum,
                        end_lnum = end_lnum,
                        col = (l:find(hook) or 1) - 1,
                        end_col = #l,
                        parent = item
                    })
                end
            end
        end

        -- 3. Разделяем React-компоненты и HTML-теги + вытаскиваем классы из className / class
        if item.kind == 'Struct' and item.lnum then
            if item.name:match('^[A-Z]') then
                item.kind = 'Class'
            end

            local lines = vim.api.nvim_buf_get_lines(bufnr, item.lnum - 1, item.lnum + 14, false)
            local tag_head = ''
            for _, l in ipairs(lines) do
                tag_head = tag_head .. ' ' .. l
                local without_arrows = l:gsub('=>', '')
                if without_arrows:find('>') then
                    break
                end
            end

            local attr = tag_head:match('className%s*=%s*(%b{})') or tag_head:match('className%s*=%s*(%b"")') or
                             tag_head:match("className%s*=%s*(%b'')") or tag_head:match('class%s*=%s*(%b"")') or
                             tag_head:match("class%s*=%s*(%b'')")

            local classes = {}
            if attr then
                if attr:sub(1, 1) == '{' then
                    for cls_name in attr:gmatch('[%w_]+%.([%w_-]+)') do
                        table.insert(classes, cls_name)
                    end
                    if #classes == 0 then
                        for str_cls in attr:gmatch('["\']([%w_-]+)["\']') do
                            table.insert(classes, str_cls)
                        end
                    end
                else
                    local inner = attr:sub(2, -2)
                    for word in inner:gmatch('%S+') do
                        table.insert(classes, word)
                    end
                end
            end

            if #classes > 0 then
                item.name = item.name .. '.' .. table.concat(classes, '.')
            end
        end
        return true
    end,

    -- Сортируем всё собранное дерево строго по порядку строк в файле перед отрисовкой
    post_add_all_symbols = function(bufnr, items, ctx)
        local function sort_tree(list)
            table.sort(list, function(a, b)
                return (a.lnum or 0) < (b.lnum or 0)
            end)
            for _, node in ipairs(list) do
                if node.children and #node.children > 0 then
                    sort_tree(node.children)
                end
            end
        end

        sort_tree(items)
        return items
    end,

    highlight_mode = 'split_width',
    highlight_closest = true,
    highlight_on_hover = true,
    highlight_on_jump = 300,
    autojump = false,

    keymaps = {
        ['<LeftRelease>'] = function()
            local aerial = require('aerial')
            local actions = require('aerial.actions')
            local buf = vim.api.nvim_get_current_buf()
            local line = vim.fn.line('.')

            if vim.b[buf].last_clicked_line == line then
                vim.b[buf].last_clicked_line = nil
                aerial.close()
            else
                vim.b[buf].last_clicked_line = line
                actions.jump.callback()
            end
        end,
        ['l'] = function()
            local aerial_win = vim.api.nvim_get_current_win()
            require('aerial').select()
            if vim.api.nvim_win_is_valid(aerial_win) then
                vim.api.nvim_set_current_win(aerial_win)
            end
        end,
        ['<CR>'] = function()
            local aerial = require('aerial')
            aerial.select()
            aerial.close()
        end,
        ['h'] = function()
            local aerial = require('aerial')
            aerial.select()
            aerial.close()
        end,
        ['<Esc>'] = function()
            local aerial = require('aerial')
            aerial.close()
        end
    },

    close_automatic_events = {'unsupported'},
    float = {
        border = 'rounded'
    }
}

vim.keymap.set('n', '<leader>e', function()
    local aerial = require('aerial')
    if vim.bo.filetype == 'aerial' then
        aerial.select()
        aerial.close()
    else
        aerial.toggle()
    end
end, {
    desc = 'Toggle Code Structure (Outline)'
})

