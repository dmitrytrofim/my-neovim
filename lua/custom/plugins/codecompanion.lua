-- lua/custom/plugins/codecompanion.lua
vim.pack
    .add {'https://github.com/olimorris/codecompanion.nvim', 'https://github.com/nvim-lua/plenary.nvim' -- treesitter у нас уже есть в базовом init.lua, но если нужно, можно добавить
}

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
                                ['deepseek/deepseek-v4.1-flash'] = {
                                    opts = {
                                        can_reason = true
                                    }
                                },
                                ['openrouter/free'] = {}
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
            opts = {
                system_prompt = function()
                    return concise_prompt
                end
            },
            tools = {
                opts = {
                    default_tools = {},
                    system_prompt = {
                        enabled = false
                    }
                }
            }
        },
        inline = {
            adapter = {
                name = 'openrouter',
                model = 'deepseek/deepseek-v4.1-flash'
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
