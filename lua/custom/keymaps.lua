-- ============================================================
-- lua/custom/keymaps.lua
-- Подключается из init.lua: require 'custom.keymaps'
-- ВАЖНО: файл зависит от плагинов (snacks, conform, bufferline, lsp).
-- Поэтому require 'custom.keymaps' должен идти ПОСЛЕ require 'custom.plugins'.
-- ============================================================
local macros = require('custom.macros') -- NOTE: путь custom.*, не config.*

-- Копировать класс как CSS-правило
vim.keymap.set('n', '<F11>', macros.copy_class_to_right_window, {
    desc = 'Send class to right window'
})
vim.keymap.set('n', '<F12>', macros.copy_class_to_clipboard, {
    desc = 'Copy class'
})

-- Alt+Shift+h/l — двигать вкладки bufferline
-- NOTE: в Neovide/Gnome <A-S-h> часто приходит как <A-H>. Проверь :verbose nmap <A-S-h>.
-- Если не срабатывает — замени на <A-H>/<A-L>.
vim.keymap.set('n', '<A-S-h>', '<cmd>BufferLineMovePrev<cr>', {
    desc = 'Сдвинуть вкладку влево'
})
vim.keymap.set('n', '<A-S-l>', '<cmd>BufferLineMoveNext<cr>', {
    desc = 'Сдвинуть вкладку вправо'
})

-- gf: умный переход по импортам (через snacks.picker), иначе родной gf
pcall(vim.keymap.del, 'n', 'gf')
vim.keymap.set('n', 'gf', function()
    local line = vim.api.nvim_get_current_line()
    if line:match('import') or line:match('from') or line:match('require') then
        local path = line:match("['\"`]([^'\"`]+)['\"`]")
        if path then
            local filename = vim.fs.basename(path)
            require('snacks').picker.files({
                search = filename,
                title = 'Jump to: ' .. filename,
                auto_confirm = true
            })
            return
        end
    end
    -- NOTE: было "normal! f" (опечатка) — родной gf это "normal! gf".
    local ok = pcall(vim.cmd, 'normal! gf')
    if not ok then
        vim.notify('Путь не найден', vim.log.levels.WARN)
    end
end, {
    desc = 'True Alias Go to File (gf)',
    silent = true
})

-- Insert-mode навигация по словам
vim.keymap.set('i', '<C-Left>', '<C-o>b', {
    desc = 'Прыжок на слово назад'
})
vim.keymap.set('i', '<C-Right>', '<C-o>e<Right>', {
    desc = 'Прыжок на слово вперед'
})

-- Удаление слова слева (два кода — для терминалов и Neovide)
vim.keymap.set('i', '<C-Backspace>', '<C-w>', {
    desc = 'Удалить слово слева'
})
vim.keymap.set('i', '<C-H>', '<C-w>', {
    desc = 'Удалить слово слева (fallback)'
})

-- Ctrl+Enter — новая строка снизу
vim.keymap.set('i', '<C-CR>', '<C-o>o', {
    desc = 'Создать чистую строку снизу'
})
vim.keymap.set('i', '<C-NL>', '<C-o>o', {
    desc = 'Создать чистую строку снизу (fallback)'
})

-- Ctrl+Shift+Enter — новая строка сверху
vim.keymap.set('i', '<C-S-CR>', '<C-o>O', {
    desc = 'Создать чистую строку сверху'
})
vim.keymap.set('i', '<C-S-NL>', '<C-o>O', {
    desc = 'Создать чистую строку сверху (fallback)'
})

-- Сброс зависших диагностик
-- NOTE: было :edit! — отбрасывает несохранённые правки. Опасно.
-- Убрал bang: :e перечитывает с диска только если нет изменений (иначе предупреждение).
vim.keymap.set('n', '<leader>dr', function()
    vim.diagnostic.reset()
    vim.cmd('edit')
end, {
    desc = 'Сбросить зависшие ошибки (LSP Refresh)'
})

-- Shift+Space — в конец строки (insert)
vim.keymap.set('i', '<S-Space>', '<End>', {
    desc = 'В конец строки'
})

-- Ctrl+a — в начало строки (insert)
-- NOTE: перебивает встроенное C-a (вставка ранее введённого). Осознанно?
vim.keymap.set('i', '<C-a>', '<Home>', {
    desc = 'В начало строки'
})

vim.keymap.set('n', '<F9>', vim.lsp.buf.hover, {
    desc = 'Показать документацию/типы'
})
vim.keymap.set('i', '<F9>', function()
    vim.lsp.buf.hover()
end, {
    desc = 'Показать документацию/типы'
})

-- F10 — rename (normal + insert)
vim.keymap.set('n', '<F10>', vim.lsp.buf.rename, {
    desc = 'Переименовать сущность'
})
vim.keymap.set('i', '<F10>', function()
    vim.lsp.buf.rename()
end, {
    desc = 'Переименовать сущность'
})

-- Вставить строку ниже/выше, остаться в normal
-- NOTE: "o<Esc>" оставляет курсор на новой строке (сдвиг на символ влево от начала).
-- Если нужно «курсор на пустой строке» — проверь поведение.
vim.keymap.set('n', '<leader>o', 'o<Esc>', {
    desc = 'Insert line below (stay in normal mode)'
})
vim.keymap.set('n', '<leader>O', 'O<Esc>', {
    desc = 'Insert line above (stay in normal mode)'
})

-- Терминал в корне проекта
-- NOTE: Snacks — глобал, доступен только после require('snacks').setup{}.
-- Если keymaps.lua грузится до custom.plugins — упадёт. Грузи после.
local function open_root_terminal()
    require('snacks').terminal(nil, {
        cwd = vim.fn.getcwd()
    })
end
vim.keymap.set('n', '<leader>ft', open_root_terminal, {
    desc = 'Terminal (Root Dir)'
})
vim.keymap.set('n', '<C-/>', open_root_terminal, {
    desc = 'Terminal (Root Dir)'
})
vim.keymap.set('t', '<C-/>', open_root_terminal, {
    desc = 'Terminal (Root Dir)'
})
-- NOTE: если <C-/> не доходит в твоём терминале/Neovide — добавь дубль:
-- vim.keymap.set({ 'n', 't' }, '<C-_>', open_root_terminal, { desc = 'Terminal (Root Dir)' })

-- Вставка из системного буфера в терминале
vim.keymap.set('t', '<C-S-v>', '<C-\\><C-n>"+pi', {
    desc = 'Вставить из системного буфера'
})

local map = vim.keymap.set

-- Разделение экрана (сплиты)
map('n', '<leader>wv', '<C-w>v', {
    desc = 'Split window vertically (справа)'
})
map('n', '<leader>ws', '<C-w>s', {
    desc = 'Split window horizontally (снизу)'
})
map('n', '<leader>we', '<C-w>=', {
    desc = 'Make splits equal size (выровнять)'
})
map('n', '<leader>wx', '<cmd>close<CR>', {
    desc = 'Close current split (закрыть)'
})
map('n', '<leader>wo', '<cmd>only<CR>', {
    desc = 'Close other splits (оставить одно)'
})

-- Навигация между окнами через <leader>w
map('n', '<leader>wh', '<C-w>h', {
    desc = 'Go to left window'
})
map('n', '<leader>wj', '<C-w>j', {
    desc = 'Go to lower window'
})
map('n', '<leader>wk', '<C-w>k', {
    desc = 'Go to upper window'
})
map('n', '<leader>wl', '<C-w>l', {
    desc = 'Go to right window'
})
map('n', '<leader>ww', '<C-w>w', {
    desc = 'Switch to next window'
})

-- ============================================================
-- Группа <leader>o: Operations / Open
-- ============================================================

-- Docker (lazydocker в плавающем терминале Snacks)
vim.keymap.set('n', '<leader>od', function()
    Snacks.terminal('lazydocker')
end, {
    desc = '[O]pen [D]ocker'
})

-- Минификация (сжатие в одну строку)
vim.keymap.set('v', '<leader>om', ':s/\\n\\s*//g<CR>:nohlsearch<CR>', {
    desc = '[O]peration: [M]inify selection'
})
vim.keymap.set('n', '<leader>om', ':%s/\\n\\s*//g<CR>:nohlsearch<CR>', {
    desc = '[O]peration: [M]inify file'
})

vim.keymap.set('n', '<C-h>', '<C-w><C-h>', {
    desc = 'Move focus to the left window'
})
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', {
    desc = 'Move focus to the right window'
})
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', {
    desc = 'Move focus to the lower window'
})
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', {
    desc = 'Move focus to the upper window'
})

local function clear_all_hints()
    vim.cmd('nohlsearch')
    vim.b.lsp_highlight_paused = true
    vim.b.lsp_paused_pos = vim.api.nvim_win_get_cursor(0)
    vim.lsp.buf.clear_references()

    for name, ns in pairs(vim.api.nvim_get_namespaces()) do
        if not name:find('document_color', 1, true) then
            pcall(vim.api.nvim_buf_clear_namespace, 0, ns, 0, -1)
        end
    end

    local ok_blink, blink = pcall(require, 'blink.cmp')
    if ok_blink then
        blink.hide()
        blink.hide_documentation()
        if blink.hide_signature then
            blink.hide_signature()
        end
    end

    local ok_ls, luasnip = pcall(require, 'luasnip')
    if ok_ls then
        local buf = vim.api.nvim_get_current_buf()
        if luasnip.in_snippet() or luasnip.session.current_nodes[buf] then
            luasnip.unlink_current()
            luasnip.session.current_nodes[buf] = nil
        end
    end

    if vim.snippet and vim.snippet.active() then
        vim.snippet.stop()
    end
end

-- В Insert/Select:
-- 1-е нажатие (если открыто меню blink.cmp): скрывает только меню и оставляет в Insert mode с активными прыжками сниппета
-- 2-е нажатие (если меню закрыто): чистит все подсказки/сниппеты и выходит в Normal mode
vim.keymap.set({'i', 's'}, '<Esc>', function()
    local ok_blink, blink = pcall(require, 'blink.cmp')
    if ok_blink and blink.is_visible() then
        blink.hide()
        blink.hide_documentation()
        if blink.hide_signature then
            blink.hide_signature()
        end
        return
    end

    clear_all_hints()
    local esc = vim.api.nvim_replace_termcodes('<Esc>', true, false, true)
    vim.api.nvim_feedkeys(esc, 'n', false)
end, {
    desc = 'Hide completion menu or clear all hints and exit to Normal mode',
    silent = true
})

-- В Normal: чистит все подсветки, LSP-ссылки, Snacks и UI2
vim.keymap.set('n', '<Esc>', function()
    clear_all_hints()

    local ok_snacks, s = pcall(require, 'snacks')
    if ok_snacks and s.picker then
        for _, picker in ipairs(s.picker.get()) do
            if not picker.closed then
                picker:close()
            end
        end
    end

    for _, win in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_is_valid(win) then
            local buf = vim.api.nvim_win_get_buf(win)
            local ft = vim.bo[buf].filetype
            if (ft == 'msg' or ft == 'pager') and vim.api.nvim_win_get_config(win).relative ~= '' then
                pcall(vim.api.nvim_win_close, win, true)
            end
        end
    end
end, {
    desc = 'Unified Esc: clear all hints, highlights, Snacks and UI2',
    silent = true
})

-- Перемещение строк вверх и вниз с сохранением исходного отступа
vim.keymap.set('n', '<A-j>', '<cmd>m .+1<cr>', {
    desc = 'Move line down'
})
vim.keymap.set('n', '<A-k>', '<cmd>m .-2<cr>', {
    desc = 'Move line up'
})

-- Перемещение выделенных блоков вверх и вниз
vim.keymap.set('v', '<A-j>', ":m '>+1<cr>gv", {
    desc = 'Move selection down'
})
vim.keymap.set('v', '<A-k>', ":m '<-2<cr>gv", {
    desc = 'Move selection up'
})

-- Перевод HEX (#fff / #ffffff) в rgba(r, g, b, 0.5)
vim.keymap.set('n', '<leader>oc', function()
    local line = vim.api.nvim_get_current_line()
    local s, e, hex = line:find('#([0-9a-fA-F]+)')
    if not hex or (#hex ~= 3 and #hex ~= 4 and #hex ~= 6 and #hex ~= 8) then
        vim.notify('HEX-цвет в строке не найден', vim.log.levels.WARN)
        return
    end

    if #hex == 3 or #hex == 4 then
        hex = hex:gsub('.', '%1%1')
    end

    local r = tonumber(hex:sub(1, 2), 16)
    local g = tonumber(hex:sub(3, 4), 16)
    local b = tonumber(hex:sub(5, 6), 16)
    local a = #hex == 8 and string.format('%.2f', tonumber(hex:sub(7, 8), 16) / 255):gsub('0+$', ''):gsub('%.$', '') or
                  '0.5'

    local rgba = string.format('rgba(%d, %d, %d, %s)', r, g, b, a)
    local new_line = line:sub(1, s - 1) .. rgba .. line:sub(e + 1)
    vim.api.nvim_set_current_line(new_line)

    -- Ставим курсор прямо на значение прозрачности (перед закрывающей скобкой)
    local alpha_col = s - 1 + #rgba - 2
    vim.api.nvim_win_set_cursor(0, {vim.api.nvim_win_get_cursor(0)[1], alpha_col})
end, {
    desc = '[C]olor: HEX to [R]GBA'
})

vim.keymap.set({'n', 'v'}, '<Space>', '<Nop>', {
    silent = true
})

-- Открыть шпаргалку по Neovim
vim.keymap.set('n', '<leader>oh', function()
    local path = vim.fn.stdpath('config') .. '/cheatsheet.md'
    vim.cmd('vsplit ' .. vim.fn.fnameescape(path))
    vim.keymap.set('n', 'q', '<cmd>close<cr>', {
        buffer = true,
        silent = true
    })
end, {
    desc = 'Open Neovim Cheatsheet'
})

-- Найти все git-конфликты и открыть в Quickfix (<leader>hc)
vim.keymap.set('n', '<leader>hc', function()
    local output = vim.fn.systemlist('git grep -n "^<<<<<<< "')
    if vim.v.shell_error ~= 0 or #output == 0 then
        vim.notify('Git-конфликты не найдены', vim.log.levels.INFO)
        return
    end
    vim.fn.setqflist({}, ' ', {
        title = 'Git Conflicts',
        lines = output,
        efm = '%f:%l:%m'
    })
    vim.cmd('copen')
    vim.cmd('cc 1')
end, {
    desc = 'Git [C]onflicts (список конфликтов)'
})

vim.keymap.set('n', 'gl', function()
    vim.diagnostic.open_float(nil, {
        focusable = true
    })
end, {
    desc = 'Show line diagnostics'
})
