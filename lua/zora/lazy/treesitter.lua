return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false, -- REQUIRED (no lazy loading)
    build = ":TSUpdate",
    --needs the tree-sitter-cli install using rust gang
    config = function()
        local ts = require("nvim-treesitter")

        -- Minimal setup (defaults are enough)
        ts.setup({
            -- install_dir can be omitted unless you want custom path
            -- install_dir = vim.fn.stdpath("data") .. "/site",
        })

        -- Install required parsers
        ts.install({
            -- web
            "html", "css", "scss", "javascript", "typescript", "tsx", "jsdoc",
            "json", "json5", "vue", "svelte", "graphql",
            -- python
            "python", "requirements",
            -- lua / nvim
            "lua", "luadoc", "luap", "vim", "vimdoc", "query",
            -- systems
            "rust", "c", "cpp", "make", "cmake",
            -- shell (also used for .env files, they are set to sh)
            "bash", "nu",
            -- docs
            "markdown", "markdown_inline", "latex", "typst",
            -- config / data
            "yaml", "toml", "ini", "xml", "csv", "dockerfile", "sql", "ssh_config",
            -- git
            "diff", "gitcommit", "git_config", "git_rebase", "gitignore", "gitattributes",
            -- injected inside other languages (regex literals, printf format strings)
            "regex", "printf",
        })
        -- Highlighting (Neovim-native)
        vim.api.nvim_create_autocmd("FileType", {
            callback = function(args)
                -- 1. Resolve language from buffer filetype
                local ft = vim.bo[args.buf].filetype
                local lang = vim.treesitter.language.get_lang(ft)
                if not lang then
                    return
                end

                -- 2. Skip if no parser exists
                if not vim.treesitter.language.add(lang) then
                    return
                end

                -- 3. Disable for large files BEFORE starting treesitter
                local max_filesize = 100 * 1024 -- 100 KB
                local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(args.buf))
                if ok and stats and stats.size > max_filesize then
                    vim.notify(
                        "Treesitter disabled for large file",
                        vim.log.levels.WARN,
                        { title = "Treesitter" }
                    )
                    return
                end

                -- 4. Start treesitter highlighting (safe)
                pcall(vim.treesitter.start, args.buf, lang)

                -- 5. Treesitter indentation, only for languages that have indent queries
                --    (the rest like vim, make, dockerfile keep nvim's own indent files)
                if vim.treesitter.query.get(lang, "indents") then
                    vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })
    end,
}
