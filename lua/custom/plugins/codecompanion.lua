-- lua/custom/plugins/codecompanion.lua
local function gh(repo)
    return 'https://github.com/' .. repo
end

vim.pack.add {gh 'olimorris/codecompanion.nvim', gh 'nvim-lua/plenary.nvim'}

local concise_prompt = [[
You are a concise coding assistant inside Neovim.
STRICT RULES:
- Respond ONLY in Russian.
- Always provide a clean, complete code block with the single best standard solution.
- NO introductions, NO alternative methods, NO lists of edge cases, NO follow-up questions.
- Explanation: maximum 1 short sentence below the code block, ONLY if critical.
]]

require('codecompanion').setup {
    opts = {
        language = 'Russian',
        system_prompt = function()
            return concise_prompt
        end
    },
    adapters = {
        http = {
            openrouter = function()
                return require('codecompanion.adapters').extend('openai_compatible', {
                    env = {
                        url = 'https://openrouter.ai' .. '/api',
                        api_key = 'OPENROUTER_API_KEY'
                    },
                    schema = {
                        model = {
                            default = 'deepseek/deepseek-v4.1-flash',
                            choices = {
                                ['openrouter/free'] = {},
                                ['deepseek/deepseek-v4.1-flash'] = {
                                    opts = {
                                        can_reason = true
                                    }
                                }
                            }
                        }
                    }
                })
            end
        }
    },
    interactions = {
        chat = {
            adapter = {
                name = 'openrouter',
                model = 'openrouter/free'
            },
            keymaps = {
                send = {
                    modes = {
                        n = '<F5>',
                        i = '<F5>'
                    }
                }
            },
            tools = {
                opts = {
                    default_tools = {},
                    system_prompt = {
                        enabled = true
                    }
                }
            }
        },
        inline = {
            adapter = {
                name = 'openrouter',
                model = 'deepseek/deepseek-v4.1-flash'
            }
        },
        background = {
            chat = {
                opts = {
                    enabled = false
                }
            }
        }
    }
}

-- Хоткеи
vim.keymap.set('n', '<leader>ai', '<cmd>CodeCompanionChat Toggle<cr>', {
    desc = 'AI: Chat'
})
vim.keymap.set('n', '<leader>aa', '<cmd>CodeCompanionActions<cr>', {
    desc = 'AI: Actions'
})
vim.keymap.set({'n', 'v'}, '<leader>ae', '<cmd>CodeCompanion<cr>', {
    desc = 'AI: Inline Edit'
})

-- В самый низ lua/custom/plugins/codecompanion.lua
vim.api.nvim_create_autocmd('User', {
    pattern = 'CodeCompanionChatCreated',
    callback = function(args)
        local chat = require('codecompanion').buf_get_chat(args.data.bufnr)
        if chat then
            -- Удаляем дефолтный системный промпт на 396 токенов и ставим свой
            chat.messages = vim.tbl_filter(function(msg)
                return msg.role ~= 'system'
            end, chat.messages)
            chat:add_message({
                role = 'system',
                content = concise_prompt
            }, {
                visible = false
            })
        end
    end
})
