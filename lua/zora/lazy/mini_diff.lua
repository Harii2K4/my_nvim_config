return {
    'nvim-mini/mini.diff',
    version = '*',
    opts = {

        -- Module mappings. Use `''` (empty string) to disable one.
        mappings = {
            -- Apply hunks inside a visual/operator region
            apply = 'gh',

            -- Reset hunks inside a visual/operator region
            reset = 'gH',

            -- Hunk range textobject to be used inside operator
            -- Works also in Visual mode if mapping differs from apply and reset
            textobject = 'gh',

            -- Go to hunk range in corresponding direction
            goto_first = '[H',
            goto_prev = '[h',
            goto_next = ']h',
            goto_last = ']H',
        },

    },
    config = function()
        require('mini.diff').setup()
        vim.keymap.set("n", "<leader>df", function()
            require("mini.diff").toggle_overlay()
        end)
    end
}
