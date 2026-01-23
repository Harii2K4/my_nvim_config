return{
    "mason-org/mason-lspconfig.nvim",
    opts = {},
    dependencies = {
        { "mason-org/mason.nvim",
            opts = {
                ui = {
                    icons = {
                        package_installed = "✓",
                        package_pending = "➜",
                        package_uninstalled = "✗"
                            }
                    }
                   }
        },
        "neovim/nvim-lspconfig",
    },
    config = function()
        require("mason-lspconfig").setup {
            ensure_installed = {
                -- The new ones you requested:
                "pylsp",      -- Python (python-lsp-server)
                "jsonls",     -- JSON
                "lua_ls",     -- Lua
                "rust_analyzer",--Rust
                "vtsls",       -- TypeScript/JS
                "tailwindcss",--Tailwind for frontend ai slop 
            }
      }
    end 
}
