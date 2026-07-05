--Used for staging,commiting and pushing to a git repo
--Also used to sort out 3 way merge commits
--
return {
    "tpope/vim-fugitive",
    config = function()
        vim.keymap.set("n", "<leader>gs", vim.cmd.Git)
        local Zora_Fugitive = vim.api.nvim_create_augroup("Zora_Fugitive", {})
        --remaps only work in fugutive
        local autocmd = vim.api.nvim_create_autocmd
        autocmd("BufWinEnter", {
            group = Zora_Fugitive,
            pattern = "*",
            callback = function()
                if vim.bo.ft ~= "fugitive" then
                    return
                end

                local bufnr = vim.api.nvim_get_current_buf()
                local opts = { buffer = bufnr, remap = false }
                --for push
                vim.keymap.set("n", "<leader>p", function()
                    vim.cmd.Git('push')
                end, opts)

                vim.keymap.set("n", "<leader>t", ":Git push -u origin ",
                    vim.tbl_extend("force", opts, {
                        desc = "Push and set upstream",
                    })
                )
            end,
        })
        vim.cmd([[cab gl Git log --all --graph --decorate]])
        -- --for diffs global
        vim.keymap.set("n", "<leader>co", "<cmd>diffget //2<CR>")
        vim.keymap.set("n", "<leader>ct", "<cmd>diffget //3<CR>")
    end
}
