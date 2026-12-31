vim.pack.add({
    "https://github.com/nvim-mini/mini.icons",
    "https://github.com/nvim-mini/mini.pairs",
}, { confirm = false })

local icons = require("mini.icons")
icons.setup()
icons.mock_nvim_web_devicons() --  Hahhahhahha

require("mini.pairs").setup({
    modes = {
        insert = true,
        command = true,
        terminal = false,
    },
})
