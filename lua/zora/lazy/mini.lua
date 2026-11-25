return {
    "nvim-mini/mini.nvim",
    version = "*",
    config = function()
        require("mini.icons").setup()
        require("mini.surround").setup({ n_lines = 30 })
        require("mini.operators").setup({
            evaluate = { prefix = "" },
            multiply = { prefix = "" },
            sort = { prefix = "" },
            -- The replace operator takes over Neovim's default gr* LSP mappings.
            replace = { prefix = "gr" },
            exchange = { prefix = "gs" },
        })

        local diff = require("mini.diff")
        diff.setup()
        vim.keymap.set("n", "<leader>df", diff.toggle_overlay)
    end,
}
