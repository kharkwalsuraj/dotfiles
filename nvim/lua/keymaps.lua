vim.keymap.set("i", "jk", "<Esc>", { desc = "Exit insert mode" })
vim.keymap.set("c", "<S-CR>", "<CR>:", { desc = "Execute command and stay in command-line mode" })

vim.keymap.set("n", "<Esc>", function()
    vim.cmd.nohlsearch()
    local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
    vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end, { desc = "Clear search and multicursors" })

vim.keymap.set("n", "j", function()
    if vim.v.count == 0 then
        return "gj"
    end
    return (vim.v.count > 1 and ("m'" .. vim.v.count) or "") .. "j"
end, { expr = true, desc = "Move down (wrapped)" })

vim.keymap.set("n", "k", function()
    if vim.v.count == 0 then
        return "gk"
    end
    return (vim.v.count > 1 and ("m'" .. vim.v.count) or "") .. "k"
end, { expr = true, desc = "Move up (wrapped)" })

vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Half page down" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Half page up" })
vim.keymap.set("n", "n", "'Nn'[v:searchforward] . 'zzzv'", { expr = true, desc = "Next match" })
vim.keymap.set("n", "N", "'nN'[v:searchforward] . 'zzzv'", { expr = true, desc = "Previous match" })

vim.keymap.set("x", "<", "<gv", { desc = "Indent left" })
vim.keymap.set("x", ">", ">gv", { desc = "Indent right" })
vim.keymap.set("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
vim.keymap.set("x", "<A-j>", ":m '>+1<cr>gv=gv", { silent = true, desc = "Move selection down" })
vim.keymap.set("x", "<A-k>", ":m '<-2<cr>gv=gv", { silent = true, desc = "Move selection up" })

vim.keymap.set("n", "U", "<C-r>", { desc = "Redo" })

vim.keymap.set("n", "<leader>e", "<cmd>edit .<cr>", { desc = "Open dir.lua" })
vim.keymap.set("n", "<leader>d", function()
    vim.diagnostic.setqflist()
    vim.cmd("copen")
end, { silent = true, desc = "Diagnostics to quickfix" })
