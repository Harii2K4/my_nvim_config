return {
    "nvim-telescope/telescope.nvim",
    version = "*",
    dependencies = {
        "nvim-lua/plenary.nvim",
        { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },
    config = function()
        -- Use this to add more results without clearing the trouble list
        local add_to_trouble = require("trouble.sources.telescope").add
        local telescope = require("telescope")
        telescope.load_extension("fzf")
        telescope.setup({
            defaults = {
                mappings = {
                    i = { ["<C-t>"] = add_to_trouble },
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
                extensions = {
                    fzf = {}
                }
            },
        })
        local builtin = require('telescope.builtin')
        local finders = require('telescope.finders')
        local pickers = require('telescope.pickers')
        local make_entry = require('telescope.make_entry')
        local conf = require('telescope.config').values
        --Multi grep function
        local live_multigrep = function(opts)
            opts = opts or {}
            opts.cwd = opts.cwd or vim.uv.cwd()
            local finder = finders.new_async_job {
                command_generator = function(prompt)
                    if not prompt or prompt == "" then
                        return nil
                    end
                    -- split the incoming prompt where "  "
                    local split = vim.split(prompt, "  ")
                    local args = { "rg" }
                    --first index of split which is the text to seach for
                    if split[1] then
                        table.insert(args, "-e")
                        table.insert(args, split[1])
                    end
                    if split[2] then
                        table.insert(args, "-g")
                        table.insert(args, split[2])
                    end
                    return vim.iter({
                        args,
                        { "--color=never", "--no-heading", "--with-filename", "--line-number", "--column", "--smart-case" },
                    }):flatten():totable()
                end,
                entry_maker = make_entry.gen_from_vimgrep(opts),
                cwd = opts.cwd
            }
            pickers.new(opts, {
                debounce = 100,
                prompt_title = "Multi Grep",
                finder = finder,
                previewer = conf.grep_previewer(opts),
                sorter = require("telescope.sorters").empty(),
            }):find()
        end
        ---keymaps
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
        vim.keymap.set('n', '<leader>pls', function()
            local word = vim.fn.expand("<cWORD>")
            builtin.grep_string({ search = word })
        end)
        --grep search for a word in a file
        vim.keymap.set('n', '<leader>ps', live_multigrep, { desc = 'Telescope live multigrep' })
        --to search in the --help
        vim.keymap.set('n', '<leader>vh', builtin.help_tags, {})
        --for all gitignored files in the project
        vim.keymap.set("n", "<leader>ff", function()
            builtin.find_files({ no_ignore = true })
        end, { desc = "Find files (including ignored)" })
    end
}
