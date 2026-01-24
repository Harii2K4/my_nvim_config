vim.g.mapleader = " "
--to get back into the file tree
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)

--paste after selection in visual mode without ruining the buffer
vim.keymap.set("x", "<leader>p", [["_dP]])
--copy into clipboard using motions
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
--copy line to clipboard
vim.keymap.set("n", "<leader>Y", [["+Y]])
--deletes without replacing the buffer
vim.keymap.set({ "n", "v" }, "<leader>d", "\"_d")
vim.keymap.set("n", "<leader>dd", "\"_dd")
--for moving from vertical to horizontal while keeping the cursor
vim.keymap.set("n", "J", "mzJ`z")
--for line movement in visual mode(Vs code alt + shift )
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")
--fun one when bored
vim.keymap.set("n", "<leader>ca", function()
    require("cellular-automaton").start_animation("make_it_rain")
end)
-- Remap Alt+w to behave like Ctrl+w
vim.keymap.set("n", "<M-w>", "<C-w>", { noremap = true, silent = true })
--centre the line you jump to using page down and up
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
--indent paragraph witout moving cursor
vim.keymap.set("n", "=ap", "ma=ap'a")
--search and replace word
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
vim.keymap.set("n", "<M-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")
