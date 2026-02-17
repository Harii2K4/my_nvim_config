-- Helper function to apply colors + transparency
local function ColorMyPencils()
    vim.cmd.colorscheme("tokyonight")

    -- Transparent background
    vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
    vim.api.nvim_set_hl(0, "FloatBorder", { bg = "none" })
end

return {
    {
        "folke/tokyonight.nvim",
        lazy = false,    -- load immediately
        priority = 1000, -- load before all other plugins
        config = function()
            require("tokyonight").setup({
                style = "night", -- storm | night | moon | day

                transparent = true,
                terminal_colors = true,

                styles = {
                    comments = { italic = false },
                    keywords = { italic = false },
                    functions = {},
                    variables = {},
                    sidebars = "transparent",
                    floats = "transparent",
                },

                sidebars = {
                    "qf",
                    "help",
                    "terminal",
                    "lazy",
                },

                on_highlights = function(hl, c)
                    -- Example overrides (optional)
                    hl.LineNr = { fg = c.dark5 }
                    hl.CursorLineNr = { fg = c.orange, bold = true }
                    hl.Search = { bg = c.bg_visual }

                    --the 88 line
                    hl.ColorColumn = { bg = c.bg_visual }
                end,
            })

            ColorMyPencils()
        end,
    },
}
