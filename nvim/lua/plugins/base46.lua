vim.pack.add({ "https://github.com/duxlabs-dev/base46" })

require("base46").setup({})

local api = vim.api

-- first color found among the groups (links resolved)
local function color(groups, attr)
    for _, name in ipairs(groups) do
        local hl = api.nvim_get_hl(0, { name = name, link = false })
        if hl[attr] then return hl[attr] end
    end
end

local function apply_highlights()
    local ok, b30 = pcall(function()
        return require("base46").get_theme_tb("base_30")
    end)

    if not ok or type(b30) ~= "table" then
        b30 = {}
    end

    local function pick(key, groups, attr)
        return b30[key] or color(groups, attr or "fg")
    end

    local status = api.nvim_get_hl(0, {
        name = "StatusLine",
        link = false,
    })

    local buffer = api.nvim_get_hl(0, {
        name = "BufferLineFill",
        link = false,
    })

    local bg = buffer.bg
        or b30.darker_black
        or b30.one_bg
        or b30.black
        or status.bg

    local fg = status.fg or color({ "Normal" }, "fg")
    local dark = b30.black or color({ "Normal" }, "bg") or bg

    local function set(name, opts)
        api.nvim_set_hl(0, name, opts)
    end

    local function group(name, groups, key, attr)
        set(name, {
            fg = pick(key, groups, attr),
            bg = bg,
        })
    end

    -- statusline background
    set("StatusLine", { fg = fg, bg = bg })

    -- base
    set("StlText", { fg = fg, bg = bg })
    group("StlMuted", { "Comment" }, "grey_fg")
    group("StlModified", { "DiagnosticWarn", "WarningMsg" }, "yellow")

    -- mode pills + rounded caps
    local modes = {
        Normal = { "nord_blue", { "Function", "Directory" } },
        Visual = { "dark_purple", { "Keyword", "Statement" } },
        Insert = { "green", { "String", "DiagnosticOk" } },
        Replace = { "red", { "DiagnosticError", "Error" } },
        Command = { "orange", { "Constant", "WarningMsg" } },
        Terminal = { "teal", { "Special", "Type" } },
    }

    for mode, data in pairs(modes) do
        local c = pick(data[1], data[2]) or fg

        set("StlMode" .. mode, {
            fg = dark,
            bg = c,
            bold = true,
        })

        set("StlMode" .. mode .. "Sep", {
            fg = c,
            bg = bg,
        })
    end

    -- git
    group("StlGit", { "Title", "Special" }, "purple")
    group("StlAdd", { "Added", "GitSignsAdd", "DiagnosticOk" }, "green")
    group("StlChange", { "Changed", "GitSignsChange", "DiagnosticWarn" }, "yellow")
    group("StlDelete", { "Removed", "GitSignsDelete", "DiagnosticError" }, "red")

    -- diagnostics
    group("StlError", { "DiagnosticError" }, "red")
    group("StlWarn", { "DiagnosticWarn" }, "yellow")
    group("StlInfo", { "DiagnosticInfo" }, "blue")
    group("StlHint", { "DiagnosticHint" }, "teal")

    -- right side
    group("StlLsp", { "String" }, "green")

    set("StlRecord", {
        fg = pick("red", { "DiagnosticError" }),
        bg = bg,
        bold = true,
    })

    local cwd = pick("dark_purple", { "Keyword", "Statement" }) or fg
    set("StlCwd", { fg = dark, bg = cwd })
    set("StlCwdSep", { fg = cwd, bg = bg })

    local pos = pick("nord_blue", { "Constant", "Number" }) or fg
    set("StlPos", { fg = dark, bg = pos })
    set("StlPosSep", { fg = pos, bg = bg })
end

api.nvim_create_autocmd("ColorScheme", { callback = apply_highlights })
vim.cmd.colorscheme("dms")
