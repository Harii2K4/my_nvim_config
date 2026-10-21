-- run the project's checkers on demand (basedpyright + ruff, tsc + eslint, cargo check),
-- put everything in the quickfix list and open it in trouble
local M = {}

local root_markers = { "pyproject.toml", "setup.py", "requirements.txt", "package.json", "Cargo.toml", ".git" }

local function exists(root, file)
    return vim.uv.fs_stat(vim.fs.joinpath(root, file)) ~= nil
end

local function abs(root, file)
    return file:sub(1, 1) == "/" and file or vim.fs.joinpath(root, file)
end

-- project local node binaries win over global ones
local function node_bin(root, name, allow_global)
    local local_bin = vim.fs.joinpath(root, "node_modules/.bin", name)
    if vim.fn.executable(local_bin) == 1 then return local_bin end
    if allow_global and vim.fn.exepath(name) ~= "" then return vim.fn.exepath(name) end
end

local function has_pyright_config(root)
    if exists(root, "pyrightconfig.json") then return true end
    if not exists(root, "pyproject.toml") then return false end
    local text = table.concat(vim.fn.readfile(vim.fs.joinpath(root, "pyproject.toml")), "\n")
    return text:find("%[tool%.basedpyright%]") ~= nil or text:find("%[tool%.pyright%]") ~= nil
end

-- the cli doesnt see the editor settings, so without a project config mirror the ones from lsp.lua
local function pyright_args(root)
    local args = { vim.fn.exepath("basedpyright"), "--outputjson" }
    if has_pyright_config(root) then return args end
    local analysis = vim.lsp.config.basedpyright.settings.basedpyright.analysis
    local config = vim.tbl_extend("force", {
        include = { root },
        executionEnvironments = { { root = root } },
        typeCheckingMode = analysis.typeCheckingMode,
    }, analysis.diagnosticSeverityOverrides or {})
    if exists(root, ".venv") then
        config.venvPath = root
        config.venv = ".venv"
    end
    local dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "project_check", vim.fn.sha256(root):sub(1, 12))
    vim.fn.mkdir(dir, "p")
    vim.fn.writefile({ vim.json.encode(config) }, vim.fs.joinpath(dir, "pyrightconfig.json"))
    vim.list_extend(args, { "-p", dir })
    return args
end

local function is_python(root, ft)
    return ft == "python" or exists(root, "pyproject.toml") or exists(root, "setup.py") or exists(root, "requirements.txt")
end

local checkers = {
    {
        name = "basedpyright",
        enabled = is_python,
        cmd = function(root)
            if vim.fn.exepath("basedpyright") ~= "" then return pyright_args(root) end
        end,
        parse = function(res, root)
            local items = {}
            for _, d in ipairs(vim.json.decode(res.stdout).generalDiagnostics) do
                table.insert(items, {
                    filename = abs(root, d.file),
                    lnum = d.range.start.line + 1,
                    col = d.range.start.character + 1,
                    type = ({ error = "E", warning = "W" })[d.severity] or "I",
                    text = ("[basedpyright%s] %s"):format(d.rule and " " .. d.rule or "", d.message),
                })
            end
            return items
        end,
    },
    {
        name = "ruff",
        enabled = is_python,
        cmd = function()
            if vim.fn.exepath("ruff") == "" then return end
            local cmd = { vim.fn.exepath("ruff"), "check", "--output-format=json" }
            -- same ignores as the editor (F821 is basedpyright's job)
            local ignore = vim.tbl_get(vim.lsp.config.ruff, "init_options", "settings", "lint", "ignore")
            if ignore and #ignore > 0 then vim.list_extend(cmd, { "--ignore", table.concat(ignore, ",") }) end
            table.insert(cmd, ".")
            return cmd
        end,
        parse = function(res, root)
            local items = {}
            for _, d in ipairs(vim.json.decode(res.stdout)) do
                table.insert(items, {
                    filename = abs(root, d.filename),
                    lnum = d.location.row,
                    col = d.location.column,
                    -- same as the editor: syntax errors and F811 are errors, the rest warnings
                    type = (d.code == nil or d.code == "F811") and "E" or "W",
                    text = ("[ruff %s] %s"):format(d.code or "syntax", d.message),
                })
            end
            return items
        end,
    },
    {
        name = "tsc",
        enabled = function(root) return exists(root, "tsconfig.json") end,
        cmd = function(root)
            local bin = node_bin(root, "tsc", true)
            if bin then return { bin, "--noEmit", "--pretty", "false" } end
        end,
        parse = function(res, root)
            local items = {}
            for line in vim.gsplit(res.stdout, "\n", { trimempty = true }) do
                local file, lnum, col, kind, code, msg = line:match("^(.-)%((%d+),(%d+)%): (%a+) (TS%d+): (.*)$")
                if file then
                    table.insert(items, {
                        filename = abs(root, file),
                        lnum = tonumber(lnum),
                        col = tonumber(col),
                        type = kind == "error" and "E" or "W",
                        text = ("[tsc %s] %s"):format(code, msg),
                    })
                elseif #items > 0 then
                    -- multi line messages continue on indented lines
                    items[#items].text = items[#items].text .. "\n" .. vim.trim(line)
                end
            end
            return items
        end,
    },
    {
        name = "eslint",
        -- only the project's own eslint, it needs the project's config and plugins anyway
        enabled = function(root) return node_bin(root, "eslint", false) ~= nil end,
        cmd = function(root) return { node_bin(root, "eslint", false), "--format", "json", "." } end,
        parse = function(res)
            local items = {}
            for _, file in ipairs(vim.json.decode(res.stdout)) do
                for _, m in ipairs(file.messages) do
                    table.insert(items, {
                        filename = file.filePath,
                        lnum = m.line or 1,
                        col = m.column or 1,
                        type = m.severity == 2 and "E" or "W",
                        text = ("[eslint %s] %s"):format(m.ruleId or "", m.message),
                    })
                end
            end
            return items
        end,
    },
    {
        name = "cargo",
        enabled = function(root) return exists(root, "Cargo.toml") end,
        cmd = function()
            if vim.fn.exepath("cargo") ~= "" then return { "cargo", "check", "--message-format=short" } end
        end,
        parse = function(res, root)
            local items = {}
            -- cargo writes diagnostics to stderr
            for line in vim.gsplit(res.stderr, "\n", { trimempty = true }) do
                local file, lnum, col, kind, msg = line:match("^(.-):(%d+):(%d+): (%a+)(.*)$")
                if file then
                    table.insert(items, {
                        filename = abs(root, file),
                        lnum = tonumber(lnum),
                        col = tonumber(col),
                        type = kind == "error" and "E" or "W",
                        text = "[cargo] " .. kind .. msg,
                    })
                end
            end
            return items
        end,
    },
}

function M.run()
    local root = vim.fs.root(0, root_markers) or vim.uv.cwd()
    local ft = vim.bo.filetype
    local jobs, skipped = {}, {}
    for _, checker in ipairs(checkers) do
        if checker.enabled(root, ft) then
            local cmd = checker.cmd(root)
            if cmd then
                table.insert(jobs, { checker = checker, cmd = cmd })
            else
                table.insert(skipped, checker.name)
            end
        end
    end
    if #skipped > 0 then
        vim.notify("project check: not found, skipped " .. table.concat(skipped, ", "), vim.log.levels.WARN)
    end
    if #jobs == 0 then
        vim.notify("project check: no checkers for " .. root, vim.log.levels.WARN)
        return
    end

    local items, failed, pending = {}, {}, #jobs
    vim.notify(("project check: running %s"):format(table.concat(vim.tbl_map(function(j)
        return j.checker.name
    end, jobs), ", ")))

    local function finish()
        vim.fn.setqflist({}, " ", { title = "Project check: " .. vim.fs.basename(root), items = items })
        if #failed > 0 then
            vim.notify("project check: failed " .. table.concat(failed, "\n"), vim.log.levels.ERROR)
        end
        if #items == 0 then
            vim.notify("project check: no problems found")
            return
        end
        require("trouble").open({ mode = "qflist" })
    end

    for _, job in ipairs(jobs) do
        vim.system(job.cmd, { cwd = root, text = true }, function(res)
            vim.schedule(function()
                local ok, found = pcall(job.checker.parse, res, root)
                if ok then
                    vim.list_extend(items, found)
                else
                    -- non json output usually means the tool itself crashed, show why
                    local why = vim.trim((res.stderr ~= "" and res.stderr or res.stdout):match("[^\n]*") or "")
                    table.insert(failed, job.checker.name .. ": " .. why)
                end
                pending = pending - 1
                if pending == 0 then finish() end
            end)
        end)
    end
end

return M
