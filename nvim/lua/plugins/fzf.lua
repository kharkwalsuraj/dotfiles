vim.pack.add({ "https://github.com/ibhagwan/fzf-lua" }, { confirm = false })

local fzf = require("fzf-lua")
local map = vim.keymap.set

local function toggle_smart_case(selected, opts)
    return fzf.actions.toggle_flag(
        selected,
        vim.tbl_extend("force", opts, { toggle_flag = "--smart-case" })
    )
end

local function smart_case_header(opts)
    local flag = opts.toggle_smart_case_flag or "--smart-case"
    return opts.cmd and opts.cmd:match(fzf.utils.lua_regex_escape(flag)) and "Disable smart case"
        or "Enable smart case"
end

---@module "fzf-lua"
---@type fzf-lua.Config
local opts = {
    -- Selection, prompt, pointer etc. follow the Neovim highlight groups (editor/theme.lua), so
    -- they update with the theme
    fzf_colors = {
        ["fg"] = { "fg", "FzfLuaNormal" },
        ["bg"] = { "bg", "FzfLuaNormal" },
        ["hl"] = { "fg", "Function" },
        ["fg+"] = { "fg", "Normal" },
        ["bg+"] = { "bg", "Visual" },
        ["hl+"] = { "fg", "Function" },
        ["info"] = { "fg", "Special" },
        ["prompt"] = { "fg", "Function" },
        ["pointer"] = { "fg", "Function" },
        ["marker"] = { "fg", "String" },
        ["spinner"] = { "fg", "Special" },
        ["header"] = { "fg", "Comment" },
        ["border"] = { "fg", "FzfLuaBorder" },
        ["gutter"] = { "bg", "FzfLuaNormal" },
    },
    keymap = { builtin = { ["<C-f>"] = "preview-page-down", ["<C-b>"] = "preview-page-up" } },
    grep = {
        rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 --hidden --glob=!.git -e",
        actions = {
            ["ctrl-a"] = {
                fn = toggle_smart_case,
                desc = "toggle-flags",
                header = smart_case_header,
            },
        },
    },
}

fzf.setup(opts)

map("n", "<leader><leader>", fzf.buffers, { desc = "Buffers" })
map("n", "<leader>/", fzf.blines, { desc = "Search in buffer" })
map("n", "<leader>ff", fzf.files, { desc = "Find files" })
map("n", "<leader>fg", fzf.live_grep, { desc = "Live grep" })
map("n", "<leader>fw", fzf.grep_cword, { desc = "Grep word under cursor" })
map("x", "<leader>fw", fzf.grep_visual, { desc = "Grep selection" })
map("n", "<leader>fb", fzf.buffers, { desc = "Buffers" })
map("n", "<leader>fr", fzf.oldfiles, { desc = "Recent files" })
map("n", "<leader>fR", fzf.resume, { desc = "Resume last picker" })
map("n", "<leader>fh", fzf.helptags, { desc = "Help tags" })
map("n", "<leader>fk", fzf.keymaps, { desc = "Keymaps" })
map("n", "<leader>f:", fzf.command_history, { desc = "Command history" })
map("n", "<leader>fj", fzf.jumps, { desc = "Jumplist" })
map("n", "<leader>ft", fzf.tabs, { desc = "Tabs" })
map("n", "<leader>fc", fzf.colorschemes, { desc = "Colorschemes" })
map("n", "<leader>fa", fzf.builtin, { desc = "All pickers" })
map("n", "<leader>gc", fzf.git_commits, { desc = "Git commits" })
map("n", "<leader>gs", fzf.git_status, { desc = "Git status" })

map("n", "<leader>fp", function()
    local dirs = {}
    for dir in vim.fs.parents(vim.uv.cwd() or vim.api.nvim_buf_get_name(0)) do
        dirs[#dirs + 1] = dir
    end
    fzf.fzf_exec(dirs, {
        prompt = "Parent Directories> ",
        actions = {
            default = function(selected)
                fzf.files({ cwd = selected[1] })
            end,
        },
    })
end, { desc = "Find in parent directory" })

map("n", "<leader>fd", function()
    vim.ui.input({ prompt = "Enter a directory: ", completion = "dir" }, function(input)
        if not input then
            return
        end
        local dir = vim.fs.normalize(input)
        local stat = vim.uv.fs_stat(dir)
        if stat and stat.type == "directory" then
            fzf.files({ cwd = dir })
        else
            vim.notify("Invalid directory!", vim.log.levels.WARN)
        end
    end)
end, { desc = "Find in typed directory" })

map("n", "<leader>cd", function()
    fzf.fzf_exec("fd --hidden --type d --exclude .git", {
        prompt = "Directories> ",
        actions = {
            default = function(selected)
                if selected[1] then
                    vim.api.nvim_set_current_dir(selected[1])
                end
            end,
        },
    })
end, { desc = "Change working directory" })

fzf.register_ui_select()
