return {
    {
        "L3MON4D3/LuaSnip",
        version = "v2.*", -- Replace <CurrentMajor> by the latest released major (first number of latest release)
        config = function()
            local ls = require("luasnip")
            vim.keymap.set({ "i", "s" }, "<C-j>", function() ls.jump(1) end,
                { desc = "move down in the docstring", silent = true })
            vim.keymap.set({ "i", "s" }, "<C-k>", function() ls.jump(-1) end,
                { desc = "move up in the docstring", silent = true })
        end,
    }
}
