vim.g.mapleader = " "
--to get back into the file tree
vim.keymap.set("n", "<leader>pv", "<cmd>Oil<CR>")
--paste after selection in visual mode without ruining the buffer
vim.keymap.set("x", "<leader>p", [["_dP]])
--copy into clipboard using motions
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
--copy line to clipboard
vim.keymap.set("n", "<leader>Y", [["+Y]])
--search and replace word
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])

--search and replace inside the last visual selection
vim.keymap.set("x", "<leader>s", function()
    local first_line = vim.fn.line("'<")
    local last_line = vim.fn.line("'>")

    vim.ui.input({ prompt = "Replace: " }, function(search)
        if not search or search == "" then
            return
        end

        vim.ui.input({ prompt = "Replace with: " }, function(replacement)
            if replacement == nil then
                return
            end

            local pattern = "\\V" .. vim.fn.escape(search, "\\/")
            local escaped_replacement = vim.fn.escape(replacement, "\\/&")
            vim.cmd(("%d,%ds/\\%%V%s/%s/gI"):format(
                first_line,
                last_line,
                pattern,
                escaped_replacement
            ))
        end)
    end)
end, { desc = "Replace text in visual selection" })
--deletes without replacing the buffer
vim.keymap.set({ "n", "v" }, "<leader>d", "\"_d")
vim.keymap.set("n", "<leader>dd", "\"_dd")
--deletes the whole buffer and enters insert mode
vim.keymap.set("n", "<leader>da", "ggVGc")

--for moving from vertical to horizontal while keeping the cursor
vim.keymap.set("n", "J", "mzJ`z")
--for line movement in visual mode(Vs code alt + shift )
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")
--indent paragraph witout moving cursor
vim.keymap.set("n", "=ap", "ma=ap'a")

-- Remap Alt+w to behave like Ctrl+w
vim.keymap.set("n", "<M-w>", "<C-w>", { noremap = true, silent = true })
--jump to a tab with Alt+1 through Alt+9
for tab = 1, 9 do
    vim.keymap.set("n", "<M-" .. tab .. ">", tab .. "gt", { silent = true })
end
--centre the line you jump to using page down and up
vim.keymap.set("n", "<M-d>", "<C-d>zz")
vim.keymap.set("n", "<M-u>", "<C-u>zz")
--creates new open new tmux session
vim.keymap.set("n", "<M-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")
--for indenting because i cant type gv
vim.keymap.set("v", ">", ">gv")
vim.keymap.set("v", "<", "<gv")
--remapping ctrl + o and ctrl + i
vim.keymap.set("n", "<M-o>", "<C-o>")
vim.keymap.set("n", "<M-i>", "<C-i>")
--using for moving along the quicfix list
vim.keymap.set("n", "<M-p>", "<cmd>cprev<CR>")
vim.keymap.set("n", "<M-n>", "<cmd>cnext<CR>")


--resizing the split windows
vim.keymap.set("n", "<S-left>", "<C-w><")
vim.keymap.set("n", "<S-right>", "<C-w>>")
vim.keymap.set("n", "<S-up>", "<C-w>+")
vim.keymap.set("n", "<S-down>", "<C-w>-")

vim.keymap.set("n", "<leader>cd", ":cd %:p:h<cr>:pwd<cr>")

vim.keymap.set("c", "<C-a>", "<HOME>", { noremap = true })
vim.keymap.set("c", "<C-k>", function()
    local line = vim.fn.getcmdline();
    local pos = vim.fn.getcmdpos();

    vim.fn.setcmdline(line:sub(1, pos - 1))
end, { noremap = true })
