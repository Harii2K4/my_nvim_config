--the cursor bar settings
vim.opt.guicursor = "n-v-c:block,i:ver25"
--relative and absolute line number 
vim.opt.nu = true
vim.opt.relativenumber = true
--tab stops and indentation 
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.smartindent = true

vim.opt.wrap = false
--remove swap and backfile creation 
vim.opt.swapfile = false
vim.opt.backup = false
--undo dir and persists beyond sessions 	
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.undofile = true
--to disable highlights after the search is done 
vim.opt.hlsearch = false
-- to highlight while typing 
vim.opt.incsearch = true
-- set 24bit colors 
vim.opt.termguicolors = true
-- keeps 8 lines above and below cursor 
vim.opt.scrolloff = 8
-- always keep the left gutter 
vim.opt.signcolumn = "yes"
-- add @ to isfname all chars that can be a file name 
vim.opt.isfname:append("@-@")
-- helps to show pops for plugins quicker
vim.opt.updatetime = 50
-- a coln line at 88 to show when line wrap is begun 
vim.opt.colorcolumn = "88"
