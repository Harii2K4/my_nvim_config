--for git commands and remaps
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

                -- rebase always
                vim.keymap.set("n", "<leader>P", function()
                    vim.cmd.Git({ 'pull', '--rebase' })
                end, opts)
                --for intial commits
                vim.keymap.set("n", "<leader>t", ":Git push -u origin ", opts);
            end,
        })
        vim.cmd([[cab gl Git log --all --graph --decorate]])
        -- --for diffs global
        -- vim.keymap.set("n", "<leader>gu", "<cmd>diffget //2<CR>")
        -- vim.keymap.set("n", "<leader>gh", "<cmd>diffget //3<CR>")
    end
}
