-- Goal: Use Kitty's tabline as a single unified bar showing both Kitty info and Neovim info.
-- Approach: Store Neovim stats in Kitty user variables, then render them in Kitty's tabbar.
-- Note: This might not be the best way to do it, just what I came up with—let me know if you know a better approach.
if not vim.env.KITTY_WINDOW_ID then
    return
end

local augroup = vim.api.nvim_create_augroup("kharkwalsuraj/kitty", {})
local sent_user_vars = {} -- what kitty currently holds

--- @param value string|number|boolean|nil nil removes the variable
local function set_kitty_user_var(name, value)
    if sent_user_vars[name] == value then
        return
    end

    sent_user_vars[name] = value

    local encoded_value = value ~= nil and "=" .. vim.base64.encode(tostring(value)) or ""
    vim.api.nvim_ui_send("\27]1337;SetUserVar=" .. name .. encoded_value .. "\7")
end

local function get_buffer_option(name)
    return vim.api.nvim_get_option_value(name, { buf = 0 })
end

local function send_mode()
    set_kitty_user_var("nvim_mode", vim.api.nvim_get_mode().mode)
end

local function send_cursor_position()
    set_kitty_user_var("nvim_line", vim.fn.line("."))
    set_kitty_user_var("nvim_column", vim.fn.virtcol(".") --[[@as integer]])
    set_kitty_user_var("nvim_visual_line", vim.fn.line("v"))
    set_kitty_user_var("nvim_line_count", vim.fn.line("$"))
end

local function send_search_count()
    local current_match, total_matches

    if vim.api.nvim_get_vvar("hlsearch") == 1 then
        -- searchcount() errors on an invalid pattern
        local success, search_count = pcall(vim.fn.searchcount)

        if success then
            current_match, total_matches = search_count.current, search_count.total
        end
    end

    set_kitty_user_var("nvim_search_current", current_match)
    set_kitty_user_var("nvim_search_total", total_matches)
end

local function send_file_name()
    local path = vim.api.nvim_buf_get_name(0)
    local category, modifier = "file", ":~:."

    if get_buffer_option("filetype") == "directory" then
        path = vim.fs.normalize(path) -- drops the trailing slash
        category, modifier = "directory", ":~"
    end

    local icon = require("mini.icons").get(category, path)

    set_kitty_user_var("nvim_file_name", vim.fn.fnamemodify(path, modifier))
    set_kitty_user_var("nvim_file_icon", icon)
end

local function send_file_options()
    set_kitty_user_var("nvim_file_modified", get_buffer_option("modified"))
    set_kitty_user_var("nvim_readonly", get_buffer_option("readonly"))
    set_kitty_user_var("nvim_encoding", get_buffer_option("fileencoding"))
    set_kitty_user_var("nvim_format", get_buffer_option("fileformat"))
end

local function send_git_status()
    local git_status = vim.b.gitsigns_status_dict or {}

    set_kitty_user_var("nvim_git_branch", git_status.head)
    set_kitty_user_var("nvim_git_added", git_status.added)
    set_kitty_user_var("nvim_git_changed", git_status.changed)
    set_kitty_user_var("nvim_git_removed", git_status.removed)
end

local function send_diagnostic_counts()
    local diagnostic_count = vim.diagnostic.count(0)
    local severity = vim.diagnostic.severity

    set_kitty_user_var("nvim_errors", diagnostic_count[severity.ERROR] or 0)
    set_kitty_user_var("nvim_warnings", diagnostic_count[severity.WARN] or 0)
    set_kitty_user_var("nvim_infos", diagnostic_count[severity.INFO] or 0)
    set_kitty_user_var("nvim_hints", diagnostic_count[severity.HINT] or 0)
end

local function send_lsp_names()
    local client_names = vim.tbl_map(function(client)
        return client.name
    end, vim.lsp.get_clients({ bufnr = 0 }))

    set_kitty_user_var("nvim_lsp_name", table.concat(client_names, ","))
end

local function send_lsp_progress(event)
    local progress = event.data.params.value

    if progress.kind == "end" then
        set_kitty_user_var("nvim_lsp_loading", nil)
    else
        set_kitty_user_var("nvim_lsp_loading", (progress.percentage or 0) / 100)
    end
end

local function send_recording_register()
    set_kitty_user_var("nvim_recording", vim.fn.reg_recording())
end

local function send_everything()
    send_mode()
    send_cursor_position()
    send_search_count()
    send_file_name()
    send_file_options()
    send_git_status()
    send_diagnostic_counts()
    send_lsp_names()
    send_recording_register()
end

local function clear_kitty_user_vars()
    for name in pairs(sent_user_vars) do
        set_kitty_user_var(name, nil)
    end
end

local function set_split_line_highlights()
    for _, highlight_group in ipairs({ "StatusLine", "StatusLineNC", "WinSeparator" }) do
        vim.api.nvim_set_hl(0, highlight_group, { link = "LineNr" })
    end
end

local function create_autocmd(events, callback, pattern)
    vim.api.nvim_create_autocmd(events, {
        group = augroup,
        pattern = pattern,
        callback = callback,
    })
end

-- Runs the callback after the event has taken effect
local function create_scheduled_autocmd(events, callback, pattern)
    create_autocmd(events, vim.schedule_wrap(callback), pattern)
end

create_scheduled_autocmd({ "UIEnter", "VimResume", "BufEnter" }, send_everything)
create_scheduled_autocmd("ModeChanged", send_mode)
create_scheduled_autocmd({ "ModeChanged", "CursorMoved", "CursorMovedI", "TextChanged" }, send_cursor_position)
create_scheduled_autocmd({ "CursorMoved", "CmdlineLeave" }, send_search_count)
create_scheduled_autocmd({ "BufFilePost", "DirChanged" }, send_file_name)
create_scheduled_autocmd("BufWritePost", send_file_options)
create_scheduled_autocmd("OptionSet", send_file_options, { "modified", "readonly", "fileencoding", "fileformat" })
create_scheduled_autocmd("User", send_git_status, "GitSignsUpdate")
create_scheduled_autocmd("DiagnosticChanged", send_diagnostic_counts)
create_scheduled_autocmd({ "LspAttach", "LspDetach" }, send_lsp_names)
create_scheduled_autocmd({ "RecordingEnter", "RecordingLeave" }, send_recording_register)
create_scheduled_autocmd("FileType", send_file_name, "directory")

create_autocmd("LspProgress", send_lsp_progress)
create_autocmd({ "VimLeavePre", "VimSuspend" }, clear_kitty_user_vars) -- immediate, Neovim may exit first
create_autocmd("ColorScheme", set_split_line_highlights)

set_split_line_highlights()

vim.api.nvim_set_option_value("showtabline", 0, {})
vim.api.nvim_set_option_value("laststatus", 0, {})
vim.api.nvim_set_option_value("splitkeep", "screen", {})
-- Horizontal splits still draw a statusline, so make it a plain divider
vim.api.nvim_set_option_value("statusline", "%{repeat('─', winwidth(0))}", {})
