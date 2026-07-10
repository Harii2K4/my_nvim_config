return {
    "neovim/nvim-lspconfig",
    opts = {},
    dependencies = {
        'stevearc/conform.nvim',
        "mason-org/mason.nvim",
        "mason-org/mason-lspconfig.nvim",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "hrsh7th/cmp-cmdline",
        "hrsh7th/nvim-cmp",
        "folke/snacks.nvim",
        "onsails/lspkind.nvim"
    },

    config = function()
        local cmp = require("cmp")
        local lspkind = require('lspkind')
        cmp.setup {
            formatting = {
                fields = { 'icon', 'abbr', 'kind', 'menu' },
                format = lspkind.cmp_format({
                    maxwidth = {
                        menu = 50,            -- leading text (labelDetails)
                        abbr = 50,            -- actual suggestion item
                    },
                    ellipsis_char = '...',    -- when popup menu exceed maxwidth, the truncated part would show ellipsis_char instead (must define maxwidth first)
                    show_labelDetails = true, -- show labelDetails in menu. Disabled by default
                })
            },
            window = {
                completion = cmp.config.window.bordered({
                    border = "rounded", -- "single"|"double"|"rounded"|"solid"
                    scrollbar = false,
                }),
                documentation = cmp.config.window.bordered({
                    border = "rounded",
                    winhighlight = "Normal:CmpDocNormal",
                }),
            },
        }

        -- Setup for search commands (/ and ?)
        cmp.setup.cmdline({ '/', '?' }, {
            mapping = cmp.mapping.preset.cmdline(),
            sources = {
                { name = 'buffer' }
            }
        })

        -- Setup for command mode (:)
        cmp.setup.cmdline(':', {
            mapping = cmp.mapping.preset.cmdline(),
            sources = cmp.config.sources({
                { name = 'path' }
            }, {
                { name = 'cmdline' }
            }),
            matching = { disallow_symbol_nonprefix_matching = false }
        })
        local server_list = { "pyright", "jsonls", "lua_ls", "rust_analyzer", "vtsls",
            "tailwindcss", "ruff", "eslint", "html", "cssls", "bashls", "clangd" }
        local default_server = { "jsonls", "rust_analyzer", "html", "cssls", "bashls", "clangd" }
        --conform setup
        require("conform").setup({
            formatters_by_ft = {
                python = { "ruff_format", "ruff_fix" },
                javascript = { "prettier" },
                typescript = { "prettier" },
                json = { "prettier" },
                javascriptreact = { "prettier" },
                typescriptreact = { "prettier" },
            },
            format_on_save = {
                -- These options will be passed to conform.format()
                timeout_ms = 500,
                lsp_format = "fallback",
            }
        })
        --capabilities setup helps override and give advanced capabilities to lsp
        local cmp_lsp = require("cmp_nvim_lsp")
        local capabilities = vim.tbl_deep_extend(
            "force",
            {},
            vim.lsp.protocol.make_client_capabilities(), --the client lsp stuff
            cmp_lsp.default_capabilities())              -- the cmp advanced capabilities

        --lsp config  setups
        --lua
        vim.lsp.config('lua_ls', {
            --lua server config
            capabilities = capabilities,
            settings = {
                Lua = {
                    format = {
                        enable = true,
                        defaultConfig = {
                            indent_style = "space",
                            indent_size = "2",
                        },
                    },
                    diagnostics = {
                        globals = { "vim" },
                    },
                    workspace = {
                        library = {
                            vim.fn.expand("$VIMRUNTIME/lua"),
                            vim.fn.stdpath("config") .. "/lua",
                        },
                        checkThirdParty = false,
                    },
                    runtime = {
                        version = 'LuaJIT',
                    },
                }
            }
        })
        --tailwindcss
        vim.lsp.config('tailwindcss', {
            capabilities = capabilities,
            filetypes = {
                "html",
                "css",
                "scss",
                "javascript",
                "javascriptreact",
                "typescript",
                "typescriptreact",
                "vue",
                "svelte",
                "heex",
            },
        })
        --pywright
        vim.lsp.config('pyright', {
            capabilities = capabilities,
            settings = {
                pyright = {
                    disableOrganizeImports = true,
                },
                python = {
                    analysis = {
                        typeCheckingMode = "standard",
                        autoSearchPaths = true,
                        useLibraryCodeForTypes = true,
                        diagnosticMode = "openFilesOnly",
                    },

                },
            },
        })
        -- ruff
        vim.lsp.config('ruff', {
            capabilities = capabilities,
            root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
            on_attach = function(client)
                -- disable hover
                client.server_capabilities.hoverProvider = false
                client.server_capabilities.documentFormattingProvider = false
            end,
        })
        --es lint
        vim.lsp.config('eslint', {
            capabilities = capabilities,
            filetypes = {
                "javascript",
                "typescript",
                "javascriptreact",
                "typescriptreact",
            },
            on_attach = function(client)
                -- Kill formatting capability so it never touches your code layout
                client.server_capabilities.documentFormattingProvider = false
                client.server_capabilities.documentRangeFormattingProvider = false
            end,
        })
        vim.lsp.config('vtsls', {
            capabilities = capabilities,
            filetypes = {
                "javascript",
                "typescript",
                "javascriptreact",
                "typescriptreact",
            },
        })

        --default configs for other servers
        for _, server in ipairs(default_server) do
            vim.lsp.config(server, {
                capabilities = capabilities,
            })
        end
        --mason setup
        require("mason").setup {
            ui = {
                icons = {
                    package_installed = "✓",
                    package_pending = "➜",
                    package_uninstalled = "✗"
                }
            }
        }
        --mason lsp setup
        require("mason-lspconfig").setup {
            ensure_installed = server_list
        }
        --load up the selection
        local cmp_select = { behavior = cmp.SelectBehavior.Select }
        --cmp setup
        cmp.setup({
            mapping = cmp.mapping.preset.insert({
                ['<C-p>'] = cmp.mapping.select_prev_item(cmp_select),
                ['<C-n>'] = cmp.mapping.select_next_item(cmp_select),
                ['<C-Space>'] = cmp.mapping.complete(),
                -- Accept currently selected item. Set `select` to `false` to only confirm explicitly
                -- selected items.
                ['<CR>'] = cmp.mapping.confirm({ select = true }),
            }),
            sources = cmp.config.sources({
                { name = 'nvim_lsp' },
            }, {
                { name = 'buffer' },
            }),
            snippet = {
                -- REQUIRED - you must specify a snippet engine
                expand = function(args)
                    require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
                end,
            },
        })
        --cmp setup for snacks
        cmp.setup.filetype({ "snacks_input" }, {
            sources = cmp.config.sources({
                { name = 'buffer' }, -- Allows autocompletion of words from your open files
            }),
        })
        --the vim diagnostic config for floating window
        vim.diagnostic.config({
            virtual_text = {
                spacing = 4,
                prefix = "■",
            },
            signs = true,
            underline = true,
            update_in_insert = false,
            float = {
                focusable = false,
                style = "minimal",
                border = "rounded",
                source = true,
                header = "",
                prefix = "",
            },
        })
    end
}
