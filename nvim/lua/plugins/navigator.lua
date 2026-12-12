-- Ctrl-w h/j/k/l carry on into Kitty splits from the edge of Neovim
-- Outside Kitty the builtin window keys stay as they are
if not vim.env.KITTY_WINDOW_ID then
    return
end

vim.g.kitty_navigator_no_mappings = 1

vim.pack.add({ "https://github.com/knubie/vim-kitty-navigator" }, { confirm = false })

local map = vim.keymap.set

map("n", "<C-w>h", "<cmd>KittyNavigateLeft<cr>", { desc = "Window left" })
map("n", "<C-w>j", "<cmd>KittyNavigateDown<cr>", { desc = "Window down" })
map("n", "<C-w>k", "<cmd>KittyNavigateUp<cr>", { desc = "Window up" })
map("n", "<C-w>l", "<cmd>KittyNavigateRight<cr>", { desc = "Window right" })
