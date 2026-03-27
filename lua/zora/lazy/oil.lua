return {
    'stevearc/oil.nvim',
    opts = {
        float = { border = "rounded" },
        confirmation = { border = "rounded" },
        progress = { border = "rounded" },
        view_options = {
            show_hidden = true,  -- Ensures dotfiles like .gitignore are visible
            show_ignored = true, -- Specifically enables display of .gitignore files
        },
    },
    -- Optional dependencies
    dependencies = { { "nvim-mini/mini.icons", opts = {} } },
    -- dependencies = { "nvim-tree/nvim-web-devicons" }, -- use if you prefer nvim-web-devicons
    -- Lazy loading is not recommended because it is very tricky to make it work correctly in all situations.
    lazy = false,
}
