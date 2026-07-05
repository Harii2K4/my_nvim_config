return {
    "danymat/neogen",
    version = "*",

    dependencies = {
        "nvim-treesitter/nvim-treesitter",
    },

    opts = {
        input_after_comment = true,

        -- Important for Neogen's own jump system
        snippet_engine = "luasnip",
        enable_placeholders = true,

        languages = {
            python = {
                template = {
                    annotation_convention = "google_docstrings",
                },
            },
        },
    },

    keys = {
        {
            "<leader>nf",
            function()
                require("neogen").generate({ type = "func" })
            end,
            desc = "Generate function documentation",
        },
        {
            "<leader>nc",
            function()
                require("neogen").generate({ type = "class" })
            end,
            desc = "Generate class documentation",
        },
        -- {
        --     "<C-l>",
        --     function()
        --         require("neogen").jump_next()
        --     end,
        --     mode = "i",
        --     desc = "Next Neogen field",
        -- },
        -- {
        --     "<C-h>",
        --     function()
        --         require("neogen").jump_prev()
        --     end,
        --     mode = "i",
        --     desc = "Previous Neogen field",
        -- },
    },
}
