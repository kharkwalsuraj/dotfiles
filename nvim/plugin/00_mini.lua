vim.pack.add({
    "https://github.com/nvim-mini/mini.icons",
    "https://github.com/nvim-mini/mini.pairs",
    'https://github.com/nvim-mini/mini.statusline'
}, { confirm = false })

local icons = require("mini.icons")
icons.setup()
icons.mock_nvim_web_devicons() --  Hahhahhahha
-- require("mini.statusline").setup()
require("mini.pairs").setup({ modes = { insert = true, command = true, terminal = false } })
