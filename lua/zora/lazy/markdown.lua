-- For `plugins/markview.lua` users.
return {
    "OXY2DEV/markview.nvim",
    lazy = false,
    dependencies = { "folke/tokyonight.nvim" },
    opts = {
        preview = {
            icon_provider = "internal", -- "mini" or "devicons"
            filetypes = { "markdown" },
            ignore_buftypes = {},
        },
    },
    config = function(_, opts)
        require("markview").setup(opts)
        vim.keymap.set("n", "<leader>mt", "<cmd>Markview Toggle <CR>")
        vim.keymap.set("n", "<leader>ms", "<cmd>Markview splitToggle <CR>")
    end
}
