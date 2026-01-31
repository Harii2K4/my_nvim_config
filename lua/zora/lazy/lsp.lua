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
    },
    config = function()
        local cmp = require("cmp")
        local server_list = { "pyright", "jsonls", "lua_ls", "rust_analyzer", "vtsls", "tailwindcss" }
        local default_server = { "pyright", "jsonls", "rust_analyzer", "vtsls" }
        --conform setup
        require("conform").setup({
            formatters_by_ft = {
                javascript = { "prettier", lsp_format = "fallback" },
                typescript = { "prettier", lsp_format = "fallback" },
                json = { "prettier", lsp_format = "fallback" }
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
        --default configs for other servers
        for _, server in ipairs(default_server) do
            vim.lsp.config(server, {
                capabilities = capabilities,
            })
        end
        --mason setup
        require("mason").setup {
            opts = {
                ui = {
                    icons = {
                        package_installed = "✓",
                        package_pending = "➜",
                        package_uninstalled = "✗"
                    }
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
                -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
                ['<CR>'] = cmp.mapping.confirm({ select = true }),
            }),
            sources = cmp.config.sources({
                { name = 'nvim_lsp' },
            }, {
                { name = 'buffer' },
            }),
        })
        --cmp setup for snacks
        cmp.setup.filetype({ "snacks_input" }, {
            sources = cmp.config.sources({
                { name = 'buffer' }, -- Allows autocompletion of words from your open files
            }),
        })
        --enable the servers
        for _, server in ipairs(server_list) do
            vim.lsp.enable(server)
        end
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
                source = "always",
                header = "",
                prefix = "",
            },
        })
    end
}
