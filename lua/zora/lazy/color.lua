DEFAULT_THEME = "tokyonight"
local function ColorMyPencils(theme)
    -- Transparent background
    if theme == "tokyonight(dark)" then
        vim.cmd.colorscheme("tokyonight")
        vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#7aa2f7' })
    elseif theme == "tokyonight-day(light)" then
        vim.cmd.colorscheme("tokyonight-day")
        vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#eb6f92' })
    elseif theme == "rose-pine-moon(dark)" then
        vim.cmd.colorscheme("rose-pine-moon")
        vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#eb6f92' })
    elseif theme == "rose-pine-dawn(light)" then
        vim.cmd.colorscheme("rose-pine-dawn")
        vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#eb6f92' })
    elseif theme == "forestbones" then
        vim.cmd.colorscheme("forestbones")
        vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#7FBBB3' })
    elseif theme == "zenwritten" then
        vim.cmd.colorscheme("zenwritten")
        vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#BBBBBB' })
    elseif theme == "nordbones" then
        vim.cmd.colorscheme("nordbones")
        vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#88C0D0' })
    elseif theme == "zenburned" then
        vim.cmd.colorscheme("zenburned")
        vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#E37170' })
    elseif theme == "gruber" then
        vim.cmd.colorscheme("gruber-darker")
        vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#96A6C8' })
    elseif theme == "gruvbox" then
        vim.cmd.colorscheme("gruvbox")
        vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#E37170' })
    end
    vim.api.nvim_set_hl(0, "Normal", { bg = "" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "" })
end
local function getCurrTheme()
    local file, err = io.open(vim.fn.stdpath("data") .. "/currTheme.txt", "r")
    local theme = ""
    if not file or file == nil then
        return DEFAULT_THEME
    end
    theme = file:read("*a")
    file:close()
    return theme
end

local function changeTheme()
    vim.ui.select({ 'tokyonight(dark)', 'tokyonight-day(light)', 'rose-pine-moon(dark)', 'rose-pine-dawn(light)'
    , 'forestbones', 'nordbones', 'zenburned', 'gruber', 'gruvbox', 'zenwritten' }, {
        prompt = 'Choose Your Theme Boy:(' .. getCurrTheme() .. ')',
        format_item = function(item)
            return ('%s'):format(item)
        end,
    }, function(choice)
        if choice == nil then
            return
        end
        local file, _ = io.open(vim.fn.stdpath("data") .. "/currTheme.txt", "w")
        if not file then
            print("currTheme.txt not present when setting the theme")
        else
            file:write(choice)
            file:close()
            ColorMyPencils(choice)
        end
    end)
end
vim.keymap.set("n", "<leader>cu", changeTheme)
local function setDefaultTheme()
    local file, err = io.open(vim.fn.stdpath("data") .. "/currTheme.txt", "r")
    local theme = ""
    if not file then
        local newfile, _ = io.open(vim.fn.stdpath("data") .. "/currTheme.txt", "w")
        if not newfile then
            print("Could not create a file " .. err)
        else
            -- write the default theme
            newfile:write(DEFAULT_THEME)
            newfile:close()
        end
        theme = DEFAULT_THEME
    else
        theme = file:read("*a")
        file:close()
    end

    ColorMyPencils(theme)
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
        end,
    },
    {
        "rose-pine/neovim",
        lazy = false,    -- load immediately
        priority = 1000, -- load before all other plugins
        config = function()
            require("rose-pine").setup({
                variant = "main",      -- auto, main, moon, or dawn
                dark_variant = "main", -- main, moon, or dawn
                dim_inactive_windows = false,
                extend_background_behind_borders = true,

                enable = {
                    terminal = true,
                    legacy_highlights = true, -- Improve compatibility for previous versions of Neovim
                    migrations = true,        -- Handle deprecated options automatically
                },

                styles = {
                    bold = true,
                    italic = true,
                    transparency = true,
                },
            })
        end

    },
    { "blazkowolf/gruber-darker.nvim" },
    {
        "zenbones-theme/zenbones.nvim",
        -- Optionally install Lush. Allows for more configuration or extending the colorscheme
        -- If you don't want to install lush, make sure to set g:zenbones_compat = 1
        -- In Vim, compat mode is turned on as Lush only works in Neovim.
        dependencies = "rktjmp/lush.nvim",
        lazy = false,
        priority = 1000,
        -- you can set set configuration options here
        config = function()
            vim.g.zenburned = { transparent_background = true }
            vim.g.nordbones = { transparent_background = true }
            vim.g.forestbones = { transparent_background = true }
            vim.g.zenwritten = { transparent_background = true }
        end
    },
    {
        "ellisonleao/gruvbox.nvim",
        priority = 1000,
        config = function()
            -- Default options:
            require("gruvbox").setup({
                terminal_colors = true, -- add neovim terminal colors
                undercurl = true,
                underline = true,
                bold = true,
                italic = {
                    strings = true,
                    emphasis = true,
                    comments = true,
                    operators = false,
                    folds = true,
                },
                strikethrough = true,
                invert_selection = false,
                invert_signs = false,
                invert_tabline = false,
                inverse = true, -- invert background for search, diffs, statuslines and errors
                contrast = "",  -- can be "hard", "soft" or empty string
                palette_overrides = {},
                overrides = {},
                dim_inactive = false,
                transparent_mode = true,
            })
            setDefaultTheme()
        end
    }
}
