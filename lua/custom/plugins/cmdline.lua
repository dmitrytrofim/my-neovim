local gh = function(repo)
    return 'https://github.com/' .. repo
end

-- ВАЖНО: tiny-cmdline требует cmdheight=0 и включенный ui2
vim.o.cmdheight = 0

-- Время показа всплывающих сообщений (в мс) теперь задаётся здесь [1.3.2]
vim.opt.messagesopt:append('timeout:10000')

require('vim._core.ui2').enable({
    enable = true,
    msg = {
        targets = 'msg', -- выводит сообщения во всплывающем окне над статусбаром, не трогая cmdline
        msg = {
            height = 0.3 -- максимальная высота окна сообщений (30% экрана)
        },
        pager = {
            height = 0.5 -- для длинных выводов (например, :messages или ошибок)
        }
    }
})

-- Устанавливаем плагин
vim.pack.add {gh 'rachartier/tiny-cmdline.nvim'}

-- Подключаем адаптер для blink.cmp, чтобы меню автодополнения не уезжало
require('tiny-cmdline').setup({
    on_reposition = require('tiny-cmdline').adapters.blink
})
