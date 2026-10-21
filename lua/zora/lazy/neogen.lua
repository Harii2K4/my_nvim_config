-- with the cursor on `export` neogen only sees the export statement and generates nothing,
-- so step past `export` / `export default` onto the declaration first
local function generate(type)
    local line = vim.api.nvim_get_current_line()
    local _, stop = line:find("^%s*export%s+default%s+")
    if not stop then _, stop = line:find("^%s*export%s+") end
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    if stop and col < stop then
        vim.api.nvim_win_set_cursor(0, { row, stop })
    end
    require("neogen").generate({ type = type })
end

return {
    "danymat/neogen",
    -- main instead of the last release (dec 2024), ts/js type declaration support only exists on main
    branch = "main",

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
            function() generate("func") end,
            desc = "Generate function documentation",
        },
        {
            "<leader>nc",
            function() generate("class") end,
            desc = "Generate class documentation",
        },
        {
            "<leader>nt",
            function() generate("declaration") end,
            desc = "Generate type documentation (interface, type, enum)",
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
