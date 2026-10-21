return {
    "neovim/nvim-lspconfig",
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
        --load up the selection
        local cmp_select = { behavior = cmp.SelectBehavior.Select }
        --cmp setup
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
                { name = 'path' },
            }, {
                { name = 'buffer' },
            }),
            snippet = {
                -- REQUIRED - you must specify a snippet engine
                expand = function(args)
                    require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
                end,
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
        --cmp setup for snacks
        cmp.setup.filetype({ "snacks_input" }, {
            sources = cmp.config.sources({
                { name = 'buffer' }, -- Allows autocompletion of words from your open files
            }),
        })

        local server_list = { "basedpyright", "jsonls", "lua_ls", "rust_analyzer", "vtsls",
            "tailwindcss", "ruff", "eslint", "html", "cssls", "bashls", "clangd" }
        --conform setup
        require("conform").setup({
            formatters_by_ft = {
                python = { "ruff_organize_imports", "ruff_format" },
                javascript = { "prettier" },
                typescript = { "prettier" },
                json = { "prettier" },
                javascriptreact = { "prettier" },
                typescriptreact = { "prettier" },
            },
            formatters = {
                prettier = {
                    -- indent with nvim's shiftwidth (4) instead of prettier's 2,
                    -- a project's own .prettierrc still wins over these flags
                    prepend_args = function(_, ctx)
                        return { "--tab-width", tostring(ctx.shiftwidth), "--config-precedence", "prefer-file" }
                    end,
                },
            },
            format_on_save = {
                -- These options will be passed to conform.format()
                timeout_ms = 500,
                lsp_format = "fallback",
            }
        })
        --cmp capabilities for every server, nvim merges in the client defaults itself
        vim.lsp.config('*', {
            capabilities = require("cmp_nvim_lsp").default_capabilities(),
        })

        --lsp config  setups
        --lua
        vim.lsp.config('lua_ls', {
            --lua server config
            settings = {
                Lua = {
                    format = {
                        enable = true,
                        defaultConfig = {
                            indent_style = "space",
                            indent_size = "4",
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
        -- basedpyright's import quick fix sends [replace name, insert import] at the same position,
        -- the spec wants inserts first and nvim applies ties in reverse, so the import line got mangled
        local function inserts_first(edits)
            local order = {}
            for i, e in ipairs(edits) do order[e] = i end
            table.sort(edits, function(a, b)
                local sa, sb = a.range.start, b.range.start
                if sa.line ~= sb.line then return sa.line < sb.line end
                if sa.character ~= sb.character then return sa.character < sb.character end
                local ia = vim.deep_equal(a.range.start, a.range["end"])
                local ib = vim.deep_equal(b.range.start, b.range["end"])
                if ia ~= ib then return ia end
                return order[a] < order[b]
            end)
        end
        local function fix_edit_order(edit)
            if not edit then return end
            for _, edits in pairs(edit.changes or {}) do inserts_first(edits) end
            for _, change in ipairs(edit.documentChanges or {}) do
                if change.edits then inserts_first(change.edits) end
            end
        end

        --basedpyright, pyright fork that auto imports from unopened local modules
        --keep lspconfig's on_attach, it creates the :LspPyright* commands
        local basedpyright_on_attach = vim.lsp.config.basedpyright.on_attach
        vim.lsp.config('basedpyright', {
            on_attach = function(client, bufnr)
                if basedpyright_on_attach then basedpyright_on_attach(client, bufnr) end
                local request = client.request
                client.request = function(self, method, params, handler, ...)
                    if method == "textDocument/codeAction" and handler then
                        local orig = handler
                        handler = function(err, result, ...)
                            for _, action in ipairs(result or {}) do fix_edit_order(action.edit) end
                            return orig(err, result, ...)
                        end
                    end
                    return request(self, method, params, handler, ...)
                end
            end,
            -- nvim doesnt watch files on linux by default, turn it on (only with inotifywait, the
            -- fallback watcher is too weak) so new modules show up without :LspRestart
            capabilities = {
                workspace = {
                    didChangeWatchedFiles = { dynamicRegistration = vim.fn.executable("inotifywait") == 1 },
                },
            },
            -- without a project marker it runs single file and cant see sibling modules,
            -- so fall back to the file's folder (except ~ so it doesnt scan the whole home)
            root_dir = function(bufnr, on_dir)
                local root = vim.fs.root(bufnr, { "pyrightconfig.json", "pyproject.toml", "setup.py",
                    "setup.cfg", "requirements.txt", "Pipfile", ".git" })
                if not root then
                    local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
                    if dir ~= vim.uv.os_homedir() then
                        root = dir
                    end
                end
                on_dir(root)
            end,
            settings = {
                basedpyright = {
                    disableOrganizeImports = true,
                    analysis = {
                        -- default is "recommended" which is way stricter
                        typeCheckingMode = "standard",
                        autoSearchPaths = true,
                        useLibraryCodeForTypes = true,
                        diagnosticMode = "openFilesOnly",
                        -- ruff owns these, it has fix actions for them
                        diagnosticSeverityOverrides = {
                            reportUnusedImport = "none",
                            reportUnusedVariable = "none",
                            reportRedeclaration = "none",
                        },
                    },
                },
            },
        })
        -- ruff
        vim.lsp.config('ruff', {
            root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
            init_options = {
                settings = {
                    -- basedpyright reports undefined names, its version carries the auto import quick fix
                    lint = { ignore = { "F821" } },
                },
            },
            handlers = {
                -- ruff sends F811 (second definition) as a warning, bump it to an error
                ["textDocument/diagnostic"] = function(err, result, ctx)
                    for _, d in ipairs(result and result.items or {}) do
                        if d.code == "F811" then
                            d.severity = vim.lsp.protocol.DiagnosticSeverity.Error
                        end
                    end
                    return vim.lsp.diagnostic.on_diagnostic(err, result, ctx)
                end,
            },
            on_attach = function(client)
                -- disable hover
                client.server_capabilities.hoverProvider = false
                client.server_capabilities.documentFormattingProvider = false
            end,
        })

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
        --the vim diagnostic config for floating window
        vim.diagnostic.config({
            virtual_text = {
                spacing = 4,
                prefix = "■",
            },
            signs = true,
            underline = true,
            update_in_insert = false,
            severity_sort = true,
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
