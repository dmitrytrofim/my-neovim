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

-- Регистрация подсказок для текстовых объектов mini.ai
local wk = require('which-key')

local ai_objects = {{
    ' ',
    desc = 'whitespace'
}, {
    '"',
    desc = '" string'
}, {
    "'",
    desc = "' string"
}, {
    '`',
    desc = '` string'
}, {
    '(',
    desc = '() block'
}, {
    ')',
    desc = '() block with ws'
}, {
    '<',
    desc = '<> block'
}, {
    '>',
    desc = '<> block with ws'
}, {
    '[',
    desc = '[] block'
}, {
    ']',
    desc = '[] block with ws'
}, {
    '{',
    desc = '{} block'
}, {
    '}',
    desc = '{} block with ws'
}, {
    '?',
    desc = 'user prompt'
}, {
    'U',
    desc = 'use/call without dot'
}, {
    'a',
    desc = 'argument'
}, {
    'b',
    desc = ')]} block'
}, {
    'c',
    desc = 'class'
}, {
    'd',
    desc = 'digit(s)'
}, {
    'e',
    desc = 'CamelCase / snake_case word'
}, {
    'f',
    desc = 'function call'
}, {
    'g',
    desc = 'entire file'
}, {
    'i',
    desc = 'indent'
}, {
    'o',
    desc = 'block, conditional, loop'
}, {
    'q',
    desc = 'quote `"\''
}, {
    't',
    desc = 'tag'
}, {
    'u',
    desc = 'use/call'
}}

local ret = {
    mode = {'o', 'x'}
}
for prefix, name in pairs({
    i = 'inside',
    a = 'around',
    il = 'last inside',
    al = 'last around',
    ['in'] = 'next inside',
    an = 'next around'
}) do
    ret[#ret + 1] = {
        prefix,
        group = name
    }
    for _, obj in ipairs(ai_objects) do
        ret[#ret + 1] = {
            prefix .. obj[1],
            desc = obj.desc
        }
    end
end

wk.add(ret, {
    notify = false
})
