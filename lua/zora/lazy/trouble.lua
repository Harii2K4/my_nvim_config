return {
    "folke/trouble.nvim",
    opts = {}, -- for default options, refer to the configuration section for custom setup.

    cmd = "Trouble",
    keys = {
        {
            "<leader>tt",
            "<cmd>Trouble diagnostics toggle<cr>",
            desc = "Diagnostics (Trouble)",
        },
        {
            "<leader>t",
            "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
            desc = "Current buffer Diagnostics (Trouble)",
        },
        {
            "<leader>ts",
            "<cmd>Trouble symbols toggle focus=false<cr>",
            desc = "Symbols (Trouble)",
        },
        {
            "<leader>te",
            "<cmd>Trouble diagnostics toggle  filter.buf=0 filter.severity = vim.diagnostic.severity.ERROR <cr>",
            desc = "for providing only errors for current file",
        },
        {
            "<leader>tte",
            "<cmd>Trouble diagnostics toggle filter.severity = vim.diagnostic.severity.ERROR <cr>",
            desc = "for providing only errors for workspace",
        },
        {
            "<leader>tl",
            "<cmd>Trouble loclist toggle<cr>",
            desc = "Location List (Trouble)",
        },
        {
            "<leader>tq",
            "<cmd>Trouble qflist toggle<cr>",
            desc = "Quickfix List (Trouble)",
        },
    },
}
