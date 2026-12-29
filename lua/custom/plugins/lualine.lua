-- lua/custom/plugins/lualine.lua
local gh = function(repo)
    return 'https://github.com/' .. repo
end

-- Отключаем вывод нажатых клавиш (вроде <t_end>) в статусбар при cmdheight = 0
vim.o.showcmd = false

vim.pack.add {gh 'nvim-lualine/lualine.nvim'}

require('lualine').setup {
    options = {
        theme = 'auto'
    },
    sections = {
        -- Обрезаем название ветки до 20 символов + "..."
        lualine_b = {{
            'branch',
            fmt = function(str)
                if #str > 20 then
                    return str:sub(1, 20) .. '...'
                end
                return str
            end
        }, 'diff', 'diagnostics'},

        -- Центральная секция: только путь до текущего файла
        lualine_c = {{
            'filename',
            path = 1
        }},

        -- Убираем пингвина (fileformat), оставляем только тип файла
        lualine_x = {'filetype'},

        -- Правая угловая секция с индикатором сохранения
        lualine_z = {{
            function()
                return vim.bo.modified and '●' or '✓'
            end,
            color = function()
                return vim.bo.modified and {
                    fg = '#1e1e2e',
                    bg = '#f38ba8',
                    gui = 'bold'
                } or {
                    fg = '#1e1e2e',
                    bg = '#a6e3a1',
                    gui = 'bold'
                }
            end
        }}
    }
}
