-- Global keymaps only; plugin, LSP and feature keymaps live next to their code
local map = vim.keymap.set

map("i", "jk", "<Esc>", { desc = "Exit insert mode" })
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>write<cr><Esc>", { desc = "Save" })
local cursors = "call nvim_buf_clear_namespace(0, nvim_create_namespace('nvim.multicursor'), 0, -1)"
map("n", "<Esc>", "<cmd>nohlsearch<bar>" .. cursors .. "<cr>", { desc = "Clear all" })

-- Buffers
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })

-- Editing
map("x", "<", "<gv", { desc = "Indent left" })
map("x", ">", ">gv", { desc = "Indent right" })
map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("x", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("x", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- Centered scrolling and search (n/N always go forward/backward, even after ?)
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up" })
map("n", "n", "'Nn'[v:searchforward] . 'zzzv'", { expr = true, desc = "Next match" })
map("n", "N", "'nN'[v:searchforward] . 'zzzv'", { expr = true, desc = "Previous match" })

-- Errors and warnings; ]d and [d (builtin) cover all diagnostics
local jump = vim.diagnostic.jump
local severity = vim.diagnostic.severity
map("n", "]e", function()
    jump({ count = 1, severity = severity.ERROR })
end, { desc = "Next error" })
map("n", "[e", function()
    jump({ count = -1, severity = severity.ERROR })
end, { desc = "Previous error" })
map("n", "]w", function()
    jump({ count = 1, severity = severity.WARN })
end, { desc = "Next warning" })
map("n", "[w", function()
    jump({ count = -1, severity = severity.WARN })
end, { desc = "Previous warning" })
