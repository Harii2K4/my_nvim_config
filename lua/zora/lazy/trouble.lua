return {
    "folke/trouble.nvim",
    opts = {
        keys = {
            -- same keys as jumping diagnostics in the buffer, moves through the list with preview
            ["<c-j>"] = "next",
            ["<c-k>"] = "prev",
        },
    },

    cmd = "Trouble",
    keys = {
        {
            "<leader>td",
            "<cmd>Trouble diagnostics toggle<cr>",
            desc = "Diagnostics (Trouble)",
        },
        {
            "<leader>ts",
            "<cmd>Trouble symbols toggle focus=false<cr>",
            desc = "Symbols (Trouble)",
        },
        {
            "<leader>te",
            function()
                require("trouble").toggle({
                    mode = "diagnostics",
                    filter = { severity = vim.diagnostic.severity.ERROR },
                })
            end,
            desc = "Errors in open files (Trouble)",
        },
        {
            "<leader>tp",
            function() require("zora.project_check").run() end,
            desc = "Check whole project into quickfix (Trouble)",
        },
    },
}
