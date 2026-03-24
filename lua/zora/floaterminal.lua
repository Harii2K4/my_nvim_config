vim.keymap.set("t", "<esc><esc>", "<c-\\><c-n>")
local state = {
    floating = {
        buf = -1,
        win = -1
    }
}
--creating a floating terminal
local function create_float(opts)
    opts = opts or {}
    --state full buffer
    local buf = nil
    if vim.api.nvim_buf_is_valid(opts.buf) then
        buf = opts.buf
    else
        buf = vim.api.nvim_create_buf(false, true) -- scratch buffer
    end
    --ui stuff
    local ui = vim.api.nvim_list_uis()[1]
    local screen_width = ui.width
    local screen_height = ui.height

    -- Default size = 80% of screen
    local width = opts.width
    local height = opts.height

    -- If content is provided, infer size from it
    if opts.content then
        local max_width = 0
        for _, line in ipairs(opts.content) do
            max_width = math.max(max_width, #line)
        end

        width = width or max_width + 4
        height = height or #opts.content + 2
    end

    -- fallback to 80% if still nil
    width = width or math.floor(screen_width * 0.8)
    height = height or math.floor(screen_height * 0.8)

    -- Centering
    local row = math.floor((screen_height - height) / 2)
    local col = math.floor((screen_width - width) / 2)

    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
    })

    -- Optional content
    if opts.content then
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, opts.content)
    end

    return { buf = buf, win = win }
end

--function to toggle and create the terminal
local function toggleterminal()
    if not vim.api.nvim_win_is_valid(state.floating.win) then
        state.floating = create_float(state.floating)
        if vim.bo[state.floating.buf].buftype ~= "terminal" then
            vim.cmd.terminal()
        end
    else
        vim.api.nvim_win_hide(state.floating.win)
    end
end
--creating a command
vim.api.nvim_create_user_command('Floaterminal',
    toggleterminal,
    {})
-- --the keymap
vim.keymap.set({ "n", "t" }, "<M-t>", toggleterminal)
