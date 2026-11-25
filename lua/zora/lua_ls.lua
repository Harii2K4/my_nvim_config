local M = {}

function M.settings(root, defaults)
    if not root then return defaults end

    local config_dir = vim.fn.stdpath("config")
    local plugin_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy")
    local path = vim.uv.fs_realpath(root) or root
    local in_config = vim.fs.relpath(vim.uv.fs_realpath(config_dir) or config_dir, path) ~= nil
    local in_plugins = vim.fs.relpath(vim.uv.fs_realpath(plugin_dir) or plugin_dir, path) ~= nil
    if not in_config and not in_plugins then return defaults end

    local library = { vim.fn.expand("$VIMRUNTIME/lua") }
    if in_config then
        table.insert(library, vim.fs.joinpath(config_dir, "lua"))
    end

    return vim.tbl_deep_extend("force", defaults or {}, {
        diagnostics = { globals = { "vim" } },
        runtime = { version = "LuaJIT" },
        workspace = { library = library },
    })
end

return M
