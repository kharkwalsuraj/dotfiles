-- Enable the experimental Lua module loader.
vim.loader.enable()

-- Order matters
require("settings")
require("keymaps")
require("autocmds")
require("kitty_statusline")
