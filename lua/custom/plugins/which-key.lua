-- lua/custom/plugins/which-key.lua
local gh = function(repo)
    return 'https://github.com/' .. repo
end

vim.pack.add {gh 'folke/which-key.nvim'}

require('which-key').setup {
    preset = "helix",
    icons = {
        mappings = vim.g.have_nerd_font,
        rules = false
    },
    -- Убираем искусственную задержку перед показом меню
    delay = 0,

    -- Дополнительная оптимизация анимации окон для Neovide
    win = {
        no_overlap = true, -- Окно не будет перекрывать курсор
        padding = {1, 2} -- Аккуратные отступы без лишней графической нагрузки
    },

    -- Добавляем группы для твоих кастомных хоткеев (чтобы было красиво)
    spec = {{
        "<leader>f",
        group = "Find/Format"
    }, {
        "<leader>t",
        group = "Telescope"
    }, {
        "<leader>d",
        group = "Diagnostics"
    }, {
        "<leader>o",
        group = "[O]perations / Open",
        mode = {"n", "v"}
    }, {
        "<leader>w",
        group = "[W]indows"
    }}
}
