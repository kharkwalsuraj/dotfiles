if not vim.env.KITTY_WINDOW_ID then
    return
end

local lsp_progress = -1 -- -1 means nothing is loading

--- @type string?
local last_payload

--- @param payload string? nil removes the variable
local function send(payload)
    if payload == last_payload then
        return
    end

    last_payload = payload

    local data = payload and "=" .. vim.base64.encode(payload) or ""
    vim.api.nvim_ui_send("\27]1337;SetUserVar=nvim_state" .. data .. "\7")
end

local function collect()
    local path = vim.api.nvim_buf_get_name(0)
    -- searchcount() errors on an invalid pattern
    local ok, search = pcall(vim.fn.searchcount)

    return {
        mode = vim.api.nvim_get_mode().mode,
        path = vim.fn.fnamemodify(path, ":~:."),
        icon = require("mini.icons").get("file", path),
        modified = vim.bo.modified,
        readonly = vim.bo.readonly,
        encoding = vim.bo.fileencoding,
        format = vim.bo.fileformat,
        git = vim.b.gitsigns_status_dict,
        diagnostics = vim.tbl_map(function(level)
            return #vim.diagnostic.get(0, { severity = level })
        end, { 1, 2, 3, 4 }),
        lsp = vim.tbl_map(function(client)
            return client.name
        end, vim.lsp.get_clients({ bufnr = 0 })),
        lsp_progress = lsp_progress,
        recording = vim.fn.reg_recording(),
        search = ok and vim.v.hlsearch == 1 and search or nil,
        line = vim.fn.line("."),
        column = vim.fn.virtcol("."),
        visual_line = vim.fn.line("v"),
        line_count = vim.fn.line("$"),
    }
end

-- Scheduled so values are read after the event has taken effect
local refresh = vim.schedule_wrap(function()
    send(vim.json.encode(collect()))
end)

local group = vim.api.nvim_create_augroup("kharkwalsuraj/kitty", {})

vim.api.nvim_create_autocmd({
    "UIEnter", "BufEnter", "BufWritePost", "DirChanged", "ModeChanged",
    "CursorMoved", "CursorMovedI", "TextChanged", "CmdlineLeave",
    "DiagnosticChanged", "LspAttach", "LspDetach", "RecordingEnter", "RecordingLeave",
}, { group = group, callback = refresh })

vim.api.nvim_create_autocmd("User", { group = group, pattern = "GitSignsUpdate", callback = refresh })

vim.api.nvim_create_autocmd("OptionSet", {
    group = group,
    pattern = { "modified", "readonly", "filetype", "fileencoding", "fileformat" },
    callback = refresh,
})

vim.api.nvim_create_autocmd("LspProgress", {
    group = group,
    callback = function(args)
        local value = args.data.params.value

        lsp_progress = value.kind == "end" and -1 or value.percentage or 0
        refresh()
    end,
})

vim.api.nvim_create_autocmd("VimResume", {
    group = group,
    callback = function()
        last_payload = nil
        refresh()
    end,
})

-- Not scheduled: Neovim may exit before a scheduled callback runs
vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
    group = group,
    callback = function()
        send(nil)
    end,
})

vim.o.showtabline = 0
vim.o.laststatus = 0
-- Horizontal splits still draw a statusline, so make it a plain divider
-- vim.o.statusline = "%{repeat('─', winwidth(0))}"
