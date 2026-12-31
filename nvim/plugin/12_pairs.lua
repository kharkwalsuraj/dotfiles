vim.pack.add({ "https://github.com/nvim-mini/mini.pairs" }, { confirm = false })

require("mini.pairs").setup({
    modes = {
        insert = true,
        command = true,
        terminal = false,
    },
})
