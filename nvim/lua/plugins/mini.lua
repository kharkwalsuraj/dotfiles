vim.pack.add({
    "https://github.com/nvim-mini/mini.icons",
    "https://github.com/nvim-mini/mini.pairs",
    "https://github.com/nvim-mini/mini.surround",
}, { confirm = false })

local icons = require("mini.icons")
icons.setup()
icons.mock_nvim_web_devicons()

require("mini.pairs").setup({ modes = { insert = true, command = true, terminal = false } })
require("mini.surround").setup({
    mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        update_n_lines = "gsn",
    },
})
