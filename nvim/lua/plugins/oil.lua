-- oil replaces the builtin directory browser
vim.g.loaded_nvim_dir_plugin = 1

vim.pack.add({ "https://github.com/stevearc/oil.nvim" }, { confirm = false })

local oil = require("oil")

---@module "oil"
---@type oil.SetupOpts
local opts = {
    default_file_explorer = true,
    delete_to_trash = true,
    skip_confirm_for_simple_edits = true,
    view_options = { show_hidden = true },
    keymaps = {
        ["q"] = "actions.close",
        ["<C-p>"] = "actions.preview",
        ["<A-v>"] = { "actions.select", opts = { vertical = true } },
        ["<C-x>"] = { "actions.select", opts = { horizontal = true } },
        ["<C-s>"] = false,
        ["<C-h>"] = false,
        ["<C-l>"] = false,
        ["<C-c>"] = false,
    },
}

oil.setup(opts)

-- The native preview split has no size option, so the explorer is resized after it opens
local explorer_width = 0.35

local function resize_explorer(win)
    vim.api.nvim_win_resize(win, math.floor(vim.o.columns * explorer_width), -1)
end

vim.keymap.set("n", "<leader>e", function()
    if vim.bo.filetype == "oil" then
        oil.close()
    else
        oil.open(nil, { preview = { vertical = true, split = "belowright" } }, function()
            resize_explorer(0)
        end)
    end
end, { desc = "Toggle file explorer" })

local group = vim.api.nvim_create_augroup("UserOil", { clear = true })

-- List only the focused directory, so visited and previewed ones don't pile up in the bufferline
vim.api.nvim_create_autocmd({ "BufEnter", "BufLeave" }, {
    group = group,
    pattern = "oil://*",
    callback = function(ev)
        vim.bo[ev.buf].buflisted = ev.event == "BufEnter"
    end,
})

-- A first load finishes after BufEnter and unlists the buffer again
vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "OilEnter",
    callback = function(ev)
        if ev.data.buf == vim.api.nvim_get_current_buf() then
            vim.bo[ev.data.buf].buflisted = true
        end
    end,
})

vim.api.nvim_create_autocmd("VimResized", {
    group = group,
    callback = function()
        for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "oil" then
                resize_explorer(win)
            end
        end
    end,
})
