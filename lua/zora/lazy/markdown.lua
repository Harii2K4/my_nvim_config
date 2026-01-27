-- For `plugins/markview.lua` users.
return {
    "OXY2DEV/markview.nvim",
    lazy = false,
    dependecies = { "folke/tokyonight.nvim" },
    preview = {
        icon_provider = "internal", -- "mini" or "devicons"
        filetypes = { "markdown", "codecompanion" },
        ignore_buftypes = {},
    },
    config = function()
        vim.keymap.set("n", "<leader>mt", "<cmd>Markview Toggle <CR>")
        vim.keymap.set("n", "<leader>ms", "<cmd>Markview splitToggle <CR>")
    end
}
