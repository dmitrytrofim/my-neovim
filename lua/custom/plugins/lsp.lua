local gh = function(repo)
    return 'https://github.com/' .. repo
end

-- 1. Установка плагинов LSP и Mason
vim.pack.add {gh 'j-hui/fidget.nvim', gh 'neovim/nvim-lspconfig', gh 'mason-org/mason.nvim',
              gh 'mason-org/mason-lspconfig.nvim', gh 'WhoIsSethDaniel/mason-tool-installer.nvim'}

require('fidget').setup {}
require('mason').setup {}

-- Переводит имена серверов nvim-lspconfig (например, cssls) в имена пакетов Mason (css-lsp)
require('mason-lspconfig').setup {
    automatic_enable = false
}

-- 2. Хоткеи и подсветка при подключении LSP к буферу
vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('CustomLspAttach', {
        clear = true
    }),
    callback = function(event)
        local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, {
                buffer = event.buf,
                desc = 'LSP: ' .. desc
            })
        end

        map('<leader>k', function()
            vim.lsp.buf.hover {
                border = 'rounded',
                focusable = true
            }
        end, 'Hover Documentation')

        map('grd', function()
            local ft = vim.bo.filetype
            if ft ~= 'scss' and ft ~= 'sass' then
                require('telescope.builtin').lsp_definitions()
                return
            end

            local client = vim.lsp.get_clients({
                bufnr = 0,
                method = 'textDocument/definition'
            })[1]
            local encoding = client and client.offset_encoding or 'utf-16'
            local params = vim.lsp.util.make_position_params(0, encoding)

            vim.lsp.buf_request_all(0, 'textDocument/definition', params, function(results)
                local has_definitions = false
                for _, res in pairs(results or {}) do
                    if res.result and not vim.tbl_isempty(res.result) then
                        has_definitions = true
                        break
                    end
                end

                if has_definitions then
                    require('telescope.builtin').lsp_definitions()
                else
                    local word = vim.fn.expand('<cword>')
                    require('telescope.builtin').grep_string({
                        search = '@mixin ' .. word,
                        prompt_title = 'SCSS Mixin: ' .. word
                    })
                end
            end)
        end, '[G]oto [D]efinition')

        map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
        map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', {'n', 'x'})

        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client:supports_method('textDocument/documentHighlight', event.buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', {
                clear = false
            })
            vim.api.nvim_create_autocmd({'CursorHold'}, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = function()
                    if not vim.b[event.buf].lsp_highlight_paused then
                        vim.lsp.buf.document_highlight()
                    end
                end
            })
            vim.api.nvim_create_autocmd({'CursorMoved'}, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = function()
                    -- Снимаем паузу только если курсор реально сдвинулся на другую позицию после Esc
                    local pos = vim.api.nvim_win_get_cursor(0)
                    local last = vim.b[event.buf].lsp_paused_pos
                    if last and (last[1] ~= pos[1] or math.abs(last[2] - pos[2]) > 1) then
                        vim.b[event.buf].lsp_highlight_paused = false
                        vim.b[event.buf].lsp_paused_pos = nil
                    end
                    vim.lsp.buf.clear_references()
                end
            })
        end

        if client and client:supports_method('textDocument/documentColor', event.buf) then
            vim.lsp.document_color.enable(true, {
                bufnr = event.buf
            }, {
                style = 'virtual'
            })
        end

    end
})

-- 3. Capabilities от blink.cmp для всех серверов
local capabilities = vim.lsp.protocol.make_client_capabilities()
local has_blink, blink = pcall(require, 'blink.cmp')
if has_blink then
    capabilities = blink.get_lsp_capabilities(capabilities)
else
    capabilities.textDocument.completion.completionItem.snippetSupport = true
end

vim.lsp.config('*', {
    capabilities = capabilities
})

-- 4. Индивидуальные настройки серверов
vim.lsp.config('lua_ls', {
    on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false
        if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if path ~= vim.fn.stdpath 'config' and
                (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then
                return
            end
        end
        local current_settings = client.config.settings
        client.config.settings.Lua = vim.tbl_deep_extend('force', current_settings.Lua, {
            runtime = {
                version = 'LuaJIT',
                path = {'lua/?.lua', 'lua/?/init.lua'}
            },
            workspace = {
                checkThirdParty = false,
                -- Оставляем только API самого Neovim вместо сканирования 4000+ файлов плагинов
                library = {vim.env.VIMRUNTIME, '${3rd}/luv/library'}
            },
            diagnostics = {
                -- Не запускать фоновую проверку всего воркспейса по закрытым файлам
                workspaceDelay = -1
            }
        })
    end,
    settings = {
        Lua = {
            format = {
                enable = false
            }
        }
    }
})

vim.lsp.config('cssls', {
    settings = {
        css = {
            lint = {
                emptyRules = 'ignore'
            }
        },
        scss = {
            lint = {
                emptyRules = 'ignore'
            }
        },
        less = {
            lint = {
                emptyRules = 'ignore'
            }
        }
    }
})

vim.lsp.config('somesass_ls', {
    settings = {
        somesass = {
            suggestAllFromOpenDocument = true,
            workspace = {
                importAliases = {
                    ['@/'] = 'src/' -- замени 'src/' на путь, куда указывает алиас в твоем проекте
                }
            }
        }
    }
})

vim.lsp.config('emmet_language_server', {
    init_options = {
        showExpandedAbbreviation = 'always',
        showAbbreviationSuggestions = false
    }
})

-- 5. Единый список серверов и инструментов для автоматической установки и запуска
local servers = {'lua_ls', 'html', 'cssls', 'somesass_ls', 'jsonls', 'emmet_language_server', 'vtsls', 'eslint',
                 'dockerls', 'docker_compose_language_service'}

local ensure_installed = vim.list_extend(vim.deepcopy(servers), {'stylua', 'prettierd', 'eslint_d'})

require('mason-tool-installer').setup {
    ensure_installed = ensure_installed
}

for _, server in ipairs(servers) do
    vim.lsp.enable(server)
end
