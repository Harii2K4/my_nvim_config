--for git commands and remaps
return{         
    "tpope/vim-fugitive",
    config = function()
        vim.keymap.set("n","<leader>gs",vim.cmd.Git)
    end
    }
