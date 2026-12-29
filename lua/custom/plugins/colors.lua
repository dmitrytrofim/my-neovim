local gh = function(repo)
    return 'https://github.com/' .. repo
end

vim.pack.add {gh 'brenoprata10/nvim-highlight-colors'}

require('nvim-highlight-colors').setup {
    -- Отображать аккуратный квадратик перед цветом (как тебе понравилось)
    render = 'virtual',
    virtual_symbol = '■',
    virtual_symbol_prefix = '',
    virtual_symbol_suffix = ' ',
    virtual_symbol_position = 'inline',

    -- Включаем поддержку Tailwind и CSS-переменных
    enable_tailwind = true,
    enable_var_usage = true,
    enable_named_colors = true
}
