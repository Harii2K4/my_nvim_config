require("zora.set")
require("zora.remap")
require("zora.lazy_init")
require("zora.floaterminal")
--create an autocmd group to make life easy
local augroup = vim.api.nvim_create_augroup
local ZoraGroup = augroup('ZoraGroup ', {})
local autocmd = vim.api.nvim_create_autocmd
local yank_group = augroup('HighlightYank', {})
--hot reload configs
function R(name)
    require("plenary.reload").reload_module(name)
end

--quality of life for copying
autocmd('TextYankPost', {
    group = yank_group,
    pattern = '*',
    callback = function()
        vim.hl.on_yank({
            higroup = 'IncSearch',
            timeout = 40,
        })
    end,
})
--removes trailing spaces in files
autocmd({ "BufWritePre" }, {
    group = ZoraGroup,
    pattern = "*",
    command = [[%s/\s\+$//e]],
})
--walk trouble's list when a diagnostics/quickfix view is open, otherwise the buffer's diagnostics
--(stops at the last item, trouble's next doesnt wrap)
local function diagnostic_jump(count)
    local trouble = package.loaded["trouble"]
    if trouble then
        for _, mode in ipairs({ "qflist", "diagnostics" }) do
            if trouble.is_open(mode) then
                trouble[count > 0 and "next" or "prev"]({ mode = mode, skip_groups = true, jump = true })
                return
            end
        end
    end
    vim.diagnostic.jump({ count = count, float = true })
end

autocmd('LspAttach', {
    group = ZoraGroup,
    callback = function(e)
        local opts = { buffer = e.buf }
        vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)
        vim.keymap.set("n", "K", function() vim.lsp.buf.hover({ border = "rounded" }) end, opts) --doc hover for functions
        vim.keymap.set("n", "<leader>vs", function() vim.lsp.buf.workspace_symbol() end, opts)   --query for symbols in workspace
        vim.keymap.set("n", "<leader>vd", function() vim.diagnostic.open_float() end, opts)
        vim.keymap.set("n", "<leader>vf", function() vim.lsp.buf.code_action() end, opts)
        vim.keymap.set("n", "<leader>vrr", function() vim.lsp.buf.references() end, opts)
        vim.keymap.set("n", "<leader>vi", function() vim.lsp.buf.implementation() end, opts)  --classes implementing/overriding it
        vim.keymap.set("n", "<leader>vy", function() vim.lsp.buf.type_definition() end, opts) --the class/type of the thing under cursor
        vim.keymap.set("n", "<leader>vrn", function() vim.lsp.buf.rename() end, opts)
        vim.keymap.set("i", "<M-Space>", function() vim.lsp.buf.signature_help({ border = "rounded" }) end, opts)
        vim.keymap.set("n", "<C-j>", function() diagnostic_jump(1) end, opts)
        vim.keymap.set("n", "<C-k>", function() diagnostic_jump(-1) end, opts)
    end
})
--netrw configs
vim.g.netrw_browse_split = 0
vim.g.netrw_banner = 0
vim.g.netrw_winsize = 25
--so adding filetypes to files to secrets
vim.filetype.add({
    extension = {
        key = "sh",  -- Treat .key files as shell scripts
        vars = "sh", -- Treat .vars (cloudflare) as shell scripts
        conf = "sh", -- Treat .conf as shell scripts
    },
    filename = {
        [".env.local"] = "sh",
        [".env.production"] = "sh",
        [".env.development"] = "sh",
        ["dev.vars"] = "sh",         -- Specific Cloudflare file
        ["credentials.json"] = "sh", -- Specific Cloudflare file
    },
    pattern = {
        ["%.env%.[%w_.-]+"] = "sh", -- Fallback: ANY file starting with .env. gets 'sh'
    },
})
-- --for respecting git ignore files
-- --check if get ignored
-- local function is_git_ignored(filepath)
--     -- Use 'git check-ignore' command
--     vim.fn.system("git check-ignore -q " .. vim.fn.shellescape(filepath))
--     -- check the exit code
--     return vim.v.shell_error == 0
-- end
--
-- -- 2. Autocommand to run the check on file open
-- vim.api.nvim_create_autocmd({ "BufEnter" }, {
--     group = vim.api.nvim_create_augroup("WindsurfSecretsBlocker", { clear = true }),
--     callback = function()
--         local filepath = vim.fn.expand("%:p")
--
--         -- Only check if it's a real file and not empty
--         if filepath ~= "" and is_git_ignored(filepath) then
--             vim.cmd("ct")
--             vim.notify("File is in .gitignore")
--         end
--     end,
-- })
--
--final solves the stupid indentation issues i keep having in js and ts
--(not needed anymore, the issue was prettier using 2 spaces, now prettier uses 4 and treesitter indents)
-- vim.api.nvim_create_autocmd("FileType", {
--     pattern = {
--         "javascript",
--         "javascriptreact",
--         "typescript",
--         "typescriptreact",
--         "html",
--         "c"
--     },
--     callback = function()
--         vim.opt_local.autoindent = true
--         vim.opt_local.smartindent = true
--         vim.opt_local.cindent = true
--         vim.opt_local.indentexpr = ""
--     end,
-- })

--4 spaces everywhere, nvim's own ftplugins set these to 2 (go and make keep real tabs)
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "scss", "yaml", "graphql", "typst", "nu" },
    callback = function()
        vim.opt_local.shiftwidth = 4
        vim.opt_local.softtabstop = 4
    end,
})

-- Run current file in the REPL for its filetype
-- runner: which JS runtime to use ("node" or "bun")
local function repl_cmd(runner)
    local ft = vim.bo.filetype
    if ft == "python" then
        return "python -i "
    elseif ft == "javascript" or ft == "javascriptreact" or ft == "typescript" or ft == "typescriptreact" then
        if runner == "bun" then
            return "bun "
        end
        return "node "
    else
        return nil
    end
end

-- open a terminal running the file, `full` = take the whole window height
local function run_in_repl(runner, full)
    local cmd = repl_cmd(runner)
    if not cmd then
        vim.notify("No REPL configured for filetype: " .. vim.bo.filetype, vim.log.levels.WARN)
        return
    end
    vim.cmd("belowright split")
    vim.cmd("terminal " .. cmd .. vim.fn.shellescape(vim.fn.expand("%:p")))
    if full then
        vim.cmd("resize " .. vim.o.lines)
    end
end

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "python", "javascript", "javascriptreact", "typescript", "typescriptreact" },
    callback = function(args)
        vim.keymap.set("n", "<leader>or", function() run_in_repl("node", false) end, {
            buffer = args.buf,
            desc = "Run current file in REPL with node (split)",
        })
        vim.keymap.set("n", "<leader>oR", function() run_in_repl("node", true) end, {
            buffer = args.buf,
            desc = "Run current file in REPL with node (full screen)",
        })
        -- same thing with bun
        vim.keymap.set("n", "<leader>ob", function() run_in_repl("bun", false) end, {
            buffer = args.buf,
            desc = "Run current file in REPL with bun (split)",
        })
        vim.keymap.set("n", "<leader>oB", function() run_in_repl("bun", true) end, {
            buffer = args.buf,
            desc = "Run current file in REPL with bun (full screen)",
        })
    end,
})
