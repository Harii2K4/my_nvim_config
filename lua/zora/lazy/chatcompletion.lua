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
        local adapters_list = { "anthropic", "openai_responses", "openrouter", "ollama" }
        local default_adapter_inline = "openai_responses"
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
                    adapter = default_adapter_inline,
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
                                    default = "inception/mercury-2",
                                },
                            },
                        })
                    end,
                    ollama = function()
                        return require("codecompanion.adapters").extend("ollama", {
                            schema = {
                                model = {
                                    default = "qwen3.5:4b",
                                },
                                options = {
                                    temperature = 0.1, -- Low temp for deterministic code
                                    num_ctx = 4096,
                                },
                            },
                            params = {
                                think = false,
                                system =
                                "You are a code completion assistant. Respond with ONLY the requested code. No markdown, no explanations, no comments about what you're doing."
                            },

                        })
                    end,
                    handlers = {
                        form_output = function(self, data, context)
                            -- Debug: confirm this function is actually being called
                            vim.notify("Handler triggered!", vim.log.levels.INFO)

                            -- Safety check
                            if not data then
                                vim.notify("No data received", vim.log.levels.WARN)
                                return ""
                            end

                            -- Parse Ollama JSON response
                            local ok, decoded = pcall(vim.json.decode, data)
                            if not ok then
                                vim.notify("JSON parse fail: " .. tostring(decoded), vim.log.levels.ERROR)
                                return ""
                            end

                            if not decoded.response then
                                vim.notify("No .response field", vim.log.levels.WARN)
                                return ""
                            end

                            local output = decoded.response
                            vim.notify("Raw response: " .. output, vim.log.levels.INFO)

                            -- Strip markdown fences
                            output = output:gsub("```[%w]*\n?", ""):gsub("```", "")
                            -- Trim whitespace
                            output = output:gsub("^%s+", ""):gsub("%s+$", "")

                            -- CRITICAL: Never return nil
                            if output == "" then
                                vim.notify("Output empty after processing", vim.log.levels.WARN)
                                return ""
                            end

                            return output
                        end
                    },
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
        vim.keymap.set("n", "<leader>ch", "<cmd>CodeCompanionChat<cr>", { noremap = true, silent = true })
        -- Expand 'cc' into 'CodeCompanion' in the command line
        vim.cmd([[cab cc CodeCompanion]])
        vim.keymap.set({ "n", "v" }, "<C-a>", "<cmd>CodeCompanionActions<cr>", { noremap = true, silent = true })
        -- inline command
        vim.keymap.set({ "n", "v" }, "<leader>ci", function()
            local mode = vim.fn.mode()
            -- This function runs AFTER you type your prompt
            local function callback(input)
                if not input or input == "" then return end
                if mode == "v" or mode == "V" or mode == "\22" then
                    vim.cmd(string.format("'<,'>CodeCompanion adapter=%s %s", default_adapter_inline, input))
                else
                    vim.cmd(string.format("CodeCompanion adapter=%s %s", default_adapter_inline, input))
                end
            end
            if mode == "v" or mode == "V" or mode == "\22" then
                -- Force exit visual mode to update the '< and '> marks
                vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
                vim.schedule(function()
                    vim.ui.input({ prompt = string.format("Ask Me Lil Bro{%s}: ", default_adapter_inline) }, callback)
                end)
            else
                vim.ui.input({ prompt = string.format("Ask Me Lil Bro{%s}: ", default_adapter_inline) }, callback)
            end
        end, { noremap = true, silent = true })
        --for change inline model adapter
        local function change_adapter()
            vim.ui.select(
                adapters_list,
                {
                    prompt = "Select Adapter",
                    format_item = function(item)
                        if item == default_adapter_inline then
                            return item .. " (current)"
                        end
                        return item
                    end
                },
                function(choice)
                    if choice then
                        default_adapter_inline = choice
                        vim.notify("Adapter changed to " .. choice, "info")
                    end
                end


            )
        end
        vim.keymap.set("n", "<leader>cm", change_adapter, { noremap = true, silent = true })
    end
}
