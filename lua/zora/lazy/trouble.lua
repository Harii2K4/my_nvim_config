return {
    "folke/trouble.nvim",
    opts = {}, -- for default options, refer to the configuration section for custom setup.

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
        -- {
        --     "<leader>t",
        --     "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
        --     desc = "Current buffer Diagnostics (Trouble)",
        -- },
        -- {
        --     "<leader>te",
        --     "<cmd>Trouble diagnostics toggle  filter.buf=0 filter.severity = vim.diagnostic.severity.ERROR <cr>",
        --     desc = "for providing only errors for current file",
        -- },
        {
            "<leader>te",
            "<cmd>Trouble diagnostics toggle filter.severity = vim.diagnostic.severity.ERROR <cr>",
            desc = "for providing only errors for workspace",
        },
        vim.keymap.set("n", "]d", function()
            require("trouble").next({ skip_groups = true, jump = true });
        end),

        vim.keymap.set("n", "[d", function()
            require("trouble").prev({ skip_groups = true, jump = true });
        end),
    },
}
