return {
    "danymat/neogen",
    version = "*",
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
        "L3MON4D3/LuaSnip",
    },
    config = function()
        require('neogen').setup {
            enabled = true,
            languages = {
                python = {
                    template = {
                        annotation_convention = "google_docstrings"
                    }
                },
            },
            input_after_comment = true, -- (default: true) automatic jump (with insert mode) on inserted annotation
            { snippet_engine = "luasnip" }
        }
        local opts = { noremap = true, silent = false }
        --generate doc
        vim.api.nvim_set_keymap("n", "<Leader>nf", ":lua require('neogen').generate()<CR>", opts)
        --move between annotions in the doc
    end
}
