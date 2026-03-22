return {
    "nvim-telescope/telescope.nvim",
    -- tag = "v0.1.9",
    version = "*",

    dependencies = {
        "nvim-lua/plenary.nvim",
        { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },

    config = function()
        -- require('telescope').setup({})
        -- Use this to add more results without clearing the trouble list
        local add_to_trouble = require("trouble.sources.telescope").add
        local telescope = require("telescope")
        telescope.setup({
            defaults = {
                mappings = {
                    i = { ["<leader>ta"] = add_to_trouble },
                    n = { ["<<leader>ta"] = add_to_trouble },
                },
                file_ignore_patterns = {
                    "venv/",
                    "__pycache__/",
                    "env/",
                    ".venv/",
                    "*/venv/*",
                    "*/.venv/*",
                    -- Add other patterns as needed
                },
            },
        })
        local builtin = require('telescope.builtin')
        --project files space+pf for search files
        vim.keymap.set('n', '<leader>pf', builtin.find_files, {})
        --get into the nvim config directory
        vim.keymap.set('n', '<leader>en', function()
            builtin.find_files {
                cwd = vim.fn.stdpath("config")
            }
        end, {})
        --ctrl + p to search git files
        vim.keymap.set('n', '<C-p>', builtin.git_files, {})
        -- the word under the cursor
        vim.keymap.set('n', '<leader>pws', function()
            local word = vim.fn.expand("<cword>")
            builtin.grep_string({ search = word })
        end)
        --also to search word but takes the word up until space
        vim.keymap.set('n', '<leader>pWs', function()
            local word = vim.fn.expand("<cWORD>")
            builtin.grep_string({ search = word })
        end)
        --grep search for a word in a file
        vim.keymap.set('n', '<leader>ps', builtin.live_grep, { desc = 'Telescope live grep' })
        --to search in the --help
        vim.keymap.set('n', '<leader>vh', builtin.help_tags, {})
        vim.keymap.set("n", "<leader>ff", function()
            builtin.find_files({ no_ignore = true })
        end, { desc = "Find files (including ignored)" })
    end
}
