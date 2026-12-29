-- lua/custom/plugins/luasnip.lua
-- 1. Добавляем сам LuaSnip и friendly-snippets
vim.pack.add {'https://github.com/L3MON4D3/LuaSnip', 'https://github.com/rafamadriz/friendly-snippets'}

-- 2. Настраиваем LuaSnip
local luasnip = require('luasnip')
local types = require('luasnip.util.types')

luasnip.setup {
    history = false, -- Отключаем хранение истории завершённых сниппетов, чтобы палочки не висели
    region_check_events = 'CursorMoved,CursorMovedI,InsertEnter', -- Убирает метки, как только курсор ушёл из зоны сниппета
    delete_check_events = 'TextChanged,TextChangedI',
    update_events = 'TextChanged,TextChangedI',
    ext_opts = {
        -- Показываем метку только для промежуточных точек ($1, $2 и т.д.)
        [types.insertNode] = {
            passive = {
                virt_text = {{'│', 'Comment'}},
                virt_text_pos = 'inline'
            }
        },
        -- Для финальной точки ($0) метку не рисуем, чтобы она не зависала после выхода
        [types.exitNode] = {
            passive = {
                virt_text = {}
            }
        }
    }
}

-- 3. Загружаем сниппеты (встроенные + твои кастомные)
require('luasnip.loaders.from_vscode').lazy_load()
require('luasnip.loaders.from_vscode').lazy_load {
    paths = {vim.fn.stdpath('config') .. '/snippets'}
}

-- 4. Быстрые единицы измерения (генерируются циклом, чтобы blink.cmp видел их в меню)
local s = luasnip.snippet
local t = luasnip.text_node
local style_snippets = {}

-- Генерируем от 1 до 100 для процентов (100p -> 100%) и пикселей (100x -> 100px)
for i = 1, 100 do
    table.insert(style_snippets, s({
        trig = i .. 'p',
        name = i .. '%',
        desc = 'Percent',
        priority = 2000
    }, {t(i .. '%')}))

    table.insert(style_snippets, s({
        trig = i .. 'x',
        name = i .. 'px',
        desc = 'Pixels',
        priority = 1900
    }, {t(i .. 'px')}))
end

-- Популярные значения для rem (включая дробные)
local rem_values = {'0.25', '0.5', '0.75', '1', '1.25', '1.5', '2', '2.5', '3', '4', '5'}
for _, val in ipairs(rem_values) do
    table.insert(style_snippets, s({
        trig = val .. 'r',
        name = val .. 'rem',
        desc = 'Rem',
        priority = 1800
    }, {t(val .. 'rem')}))
end

luasnip.add_snippets('scss', style_snippets)
luasnip.filetype_extend('css', {'scss'})

