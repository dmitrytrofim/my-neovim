-- lua/custom/options.lua
-- Персональные опции для kickstart.nvim (перенесено из LazyVim)
-- [[ Базовый вид ]]
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.smoothscroll = false
vim.o.showtabline = 0

-- Сохраняем только буферы и текущую папку, без сплитов
vim.opt.sessionoptions = {'buffers', 'curdir', 'folds', 'help'}

-- [[ Neovide ]]
if vim.g.neovide then
    -- Убираем размытие/тени плавающих окон — главная причина фризов в Linux
    vim.g.neovide_floating_blur_amount_x = 0.0
    vim.g.neovide_floating_blur_amount_y = 0.0
    vim.g.neovide_floating_shadow = false

    -- ВАЖНО: сверьте с реальной герцовкой монитора (xrandr / GNOME Settings)
    vim.g.neovide_refresh_rate = 100

    -- Позволяем GPU засыпать, когда на экране ничего не меняется
    vim.g.neovide_no_idle = false

    -- Жёсткий ноль для всех GUI-анимаций
    vim.g.neovide_scroll_animation_length = 0.0
    vim.g.neovide_position_animation_length = 0.0
    vim.g.neovide_window_animation_length = 0.0

    -- Полное отключение анимации курсора
    vim.g.neovide_cursor_animation_length = 0.0
    vim.g.neovide_cursor_trail_size = 0
    vim.g.neovide_cursor_vfx_mode = "none"
    vim.g.neovide_cursor_animate_command_line = false

    -- Скорость прокрутки колесиком
    vim.opt.mousescroll = "ver:7,hor:6"

    -- Комфорт
    vim.g.neovide_hide_mouse_when_typing = true
    vim.g.neovide_progress_bar_enabled = false
end

-- [[ Поиск файлов ]]
vim.opt.path:append({".", "src"})
vim.opt.suffixesadd:append({".tsx", ".ts", ".jsx", ".js", ".vue", ".json"})

-- [[ Отзывчивость ]]
-- updatetime НЕ ставим: kickstart уже выставляет 250 (быстрее ваших 400).
vim.o.timeoutlen = 300

-- [[ Файлы ]]
vim.opt.backupcopy = "yes" -- не пересоздавать файл (для Vite/Webpack watcher'ов)
vim.o.autoread = true
vim.opt.mouse = "a"

-- [[ Inlay hints ]]
vim.lsp.inlay_hint.enable(false)

-- [[ Filetype ]]
vim.filetype.add({
    extension = {
        ejs = "ejs.html"
    }
})

-- [[ Отступы ]]
-- Проверьте: kickstart уже ставит tabstop=8, softtabstop=4, shiftwidth=4.
-- Если хотите именно 4/4/4 — оставьте этот блок.
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.smartindent = false

-- Скрыть '~' на пустых строках и '~' после конца файла (EndOfBuffer)
vim.opt.fillchars:append{
    eob = ' '
}

-- Освобождаем <Tab> от встроенного wildmenu, чтобы blink.cmp корректно вставлял первый пункт по <Tab>
vim.opt.wildchar = 0

-- Разрешаем символу @ быть частью имени файла при нажатии gf
vim.opt.isfname:append('@')

-- Подменяем @/ на src/ при поиске файла через gf
vim.opt.path:append('src')
vim.opt.includeexpr = "substitute(v:fname, '^@/', 'src/', '')"

