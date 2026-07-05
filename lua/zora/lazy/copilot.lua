-- return {
--     "Exafunction/windsurf.nvim",
--     dependencies = {
--         "nvim-lua/plenary.nvim",
--         "hrsh7th/nvim-cmp",
--     },
--     config = function()
--         require("codeium").setup({
--             -- Optionally disable cmp source if using virtual text only
--             enable_cmp_source = false,
--             enable_chat = false,
--             virtual_text = {
--                 enabled = true,
--                 -- A mapping of filetype to true or false, to enable virtual text.
--                 filetypes = {
--                     dotenv = false,
--                     env = false,
--                     sh = false,
--                 },
--                 -- Whether to enable virtual text of not for filetypes not specifically listed above.
--                 default_filetype_enabled = true,
--                 -- How long to wait (in ms) before requesting completions after typing stops.
--                 idle_delay = 75,
--                 -- Priority of the virtual text. This usually ensures that the completions appear on top of
--                 -- other plugins that also add virtual text, such as LSP inlay hints, but can be modified if
--                 -- desired.
--                 virtual_text_priority = 65535,
--                 -- Set to false to disable all key bindings for managing completions.
--                 map_keys = true,
--                 -- The key to press when hitting the accept keybinding but no completion is showing.
--                 -- Defaults to \t normally or <c-n> when a popup is showing.
--                 accept_fallback = nil,
--                 -- Key bindings for managing completions in virtual text mode.
--                 key_bindings = {
--                     -- Accept the current completion.
--                     accept = "<Tab>",
--                     -- Accept the next word.
--                     accept_word = "<M-w>",
--                     -- Accept the next line.
--                     accept_line = "<M-s>",
--                     -- Clear the virtual text.
--                     clear = false,
--                     -- Cycle to the next completion.
--                     next = "<M-]>",
--                     -- Cycle to the previous completion.
--                     prev = "<M-[>",
--                 }
--             },
--             vim.cmd([[cab ct Codeium Toggle]]),
--
--         })
--     end
-- }
return {
    "supermaven-inc/supermaven-nvim",
    config = function()
        require("supermaven-nvim").setup({

            keymaps = {
                accept_suggestion = "<Tab>",
                -- clear_suggestion = "<C-]>",
                accept_word = "<C-j>",
            },
            ignore_filetypes = {
                dotenv = true,
                env = true,
            },
            color = {
                suggestion_color = "#545c7e",
                cterm = 244,
            },
            log_level = "info",                -- set to "off" to disable logging completely
            disable_inline_completion = false, -- disables inline completion for use with cmp
            disable_keymaps = false,           -- disables built in keymaps for more manual control
            condition = function()
                local filename = vim.fn.expand("%:t")
                local filepath = vim.fn.expand("%:p")
                if filename == "" or filepath == "" then
                    return false
                end
                --check git ignore
                vim.fn.system("git check-ignore -q " .. vim.fn.shellescape(filepath))
                -- block supermaven on secret-like files
                if filename:match("%.env") ~= nil or filename:match("credentials") ~= nil
                    or filename:match("dev%.vars") ~= nil
                    or filepath:match("secrets") ~= nil or
                    vim.v.shell_error == 0 then
                    vim.notify("Supermaven is disabled on this file")
                    return true
                else
                    return false
                end
            end -- condition to check for stopping supermaven, `true` means to stop supermaven when the condition is true.
        })
        vim.cmd([[cab ct SupermavenToggle]])
    end,
}
