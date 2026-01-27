return {
    "olimorris/codecompanion.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-treesitter/nvim-treesitter",
        "MeanderingProgrammer/render-markdown.nvim",
        "folke/snacks.nvim",
        "lalitmee/codecompanion-spinners.nvim",
    },
    opts = {
        -- NOTE: The log_level is in `opts.opts`
        opts = {
            log_level = "DEBUG", -- or "TRACE"
        },
    },
    config = function()
        --setup for model
        require("codecompanion").setup({
            display = {
                chat = {
                    auto_scroll = false,
                    intro_message = "Welcome to CodeCompanion ✨! Press ? for options",
                    separator = "─", -- The separator between the different messages in the chat buffer
                    show_context = true, -- Show context (from slash commands and variables) in the chat buffer?
                    show_header_separator = false, -- Show header separators in the chat buffer? Set this to false if you're using an external markdown formatting plugin
                    show_settings = false, -- Show LLM settings at the top of the chat buffer?
                    show_token_count = true, -- Show the token count for each response?
                    show_tools_processing = true, -- Show the loading message when tools are being executed?
                    start_in_insert_mode = false, -- Open the chat buffer in insert mode?
                    window = {
                        buflisted = false, -- List the chat buffer in the buffer list?
                        sticky = false, -- Chat buffer remains open when switching tabs
                        position = "right", -- This places the chat buffer on the right side
                        layout = "vertical", -- Ensures vertical layout works with position
                        full_height = true,
                        width = 0.45, -- Adjust width as needed (0.5 = 50% of editor width)
                        height = 0.8,
                        border = "single",
                        relative = "editor",
                        -- Ensure that long paragraphs of markdown are wrapped
                        opts = {
                            breakindent = true,
                            linebreak = true,
                            wrap = true,
                        },
                    },
                },
                action_palette = {
                    provider = "snacks", -- Use the telescope provider
                    width = 95,
                    height = 10,
                    prompt = "Prompt ",                  -- Prompt used for interactive LLM calls
                    opts = {
                        show_preset_actions = true,      -- Show the preset actions in the action palette?
                        show_preset_prompts = true,      -- Show the preset prompts in the action palette?
                        title = "CodeCompanion actions", -- The title of the action palette
                    },
                },
            },
            interactions = {
                inline = {
                    adapter = "openai_responses",
                },
                chat   = {
                    adapter = "openrouter",
                    slash_commands = {
                        ["file"] = {
                            -- Use Telescope as the provider for the /file command
                            opts = {
                                provider = "telescope", -- Can be "default", "telescope", "fzf_lua", "mini_pick" or "snacks"
                            },
                        },
                    },
                    variables = {
                        ["buffer"] = {
                            opts = {
                                default_params = "diff",
                            },
                        },
                    },
                    opts = {
                        completion_provider = "cmp", -- blink|cmp|coc|default
                    }
                },
            },
            adapters = {
                http = {
                    anthropic = function()
                        return require("codecompanion.adapters").extend("anthropic", {
                            env = {
                                api_key =
                                "cmd:cat ~/personal/secrets/anthropic.key",
                            },
                            schema = {
                                model = {
                                    default = "claude-haiku-4-5",
                                    choices = {
                                        ["claude-haiku-4-5"] = {
                                            opts = {
                                                can_reason = false,
                                            },
                                        },
                                    },
                                },
                            }
                        })
                    end,
                    openai_responses = function()
                        return require("codecompanion.adapters").extend("openai_responses", {
                            env = {
                                api_key =
                                "cmd:cat ~/personal/secrets/openai.key",
                            },
                            schema = {
                                model = {
                                    default = "gpt-5-mini",
                                },
                                ["reasoning.effort"] = {
                                    default = "minimal",
                                }
                            }
                        })
                    end,
                    openrouter = function()
                        return require("codecompanion.adapters").extend("openai_compatible", {
                            env = {
                                url = "https://openrouter.ai/api",
                                api_key = "cmd:cat ~/personal/secrets/openrouter.key",
                                chat_url = "/v1/chat/completions",
                            },
                            schema = {
                                model = {
                                    default = "upstage/solar-pro-3:free",
                                },
                            },
                        })
                    end

                },
            },
            extensions = {
                spinner = {
                    enabled = true, -- This is the default
                    opts = {
                        -- Available: "cursor-relative", "snacks", "fidget", "lualine", "native"
                        style = "snacks",
                        -- Custom icons/messages if you want to tweak them
                        content = {
                            thinking = { icon = "⚛", message = "Lemme Cook ..." },
                            receiving = { icon = "", message = "Cooking ..." },
                            done = { icon = "", message = "Done Lil Bro 😎" },
                            stopped = { icon = "", message = "Why Stop Cooking?", }
                        },
                    },
                },
            }
        })
        --remaps
        vim.keymap.set({ "n", "v" }, "<leader>ci", "<cmd>CodeCompanion<cr>", { noremap = true, silent = true })
        vim.keymap.set("n", "<leader>ch", "<cmd>CodeCompanionChat<cr>", { noremap = true, silent = true })
        vim.keymap.set("n", "<leader>cf", function()
            vim.ui.input({ prompt = "Prompt: " }, function(input)
                -- Check if the user provided input and didn't cancel (Esc)
                if input and input ~= "" then
                    -- Run the command
                    vim.cmd("CodeCompanion " .. input .. " #{buffer}")
                end
            end)
        end, { noremap = true, silent = true, desc = "CodeCompanion with Buffer" })
    end
}
