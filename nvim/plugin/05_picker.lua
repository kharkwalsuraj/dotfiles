vim.pack.add({ "https://githubjcom/ibhagwan/fzf-lua", }, { confirm = false })

local fzf = require("fzf-lua")

fzf.setup({ "telescope", ui_select = {} })

local map = vim.keymap.set

-- Files and search
map("n", "<leader>ff", fzf.files, { desc = "Find files" })
map("n", "<leader>fg", fzf.live_grep, { desc = "Live grep" })
map("n", "<leader>fo", fzf.oldfiles, { desc = "Recent files" })
map("n", "<leader>fh", fzf.helptags, { desc = "Help tags" })

-- Buffers
map("n", "<leader>fb", fzf.buffers, { desc = "Switch buffer" })
