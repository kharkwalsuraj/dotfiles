vim.pack.add({
    { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("^1") },
}, { confirm = false })

local blink = require("blink.cmp")

blink.setup({
    completion = {
        menu = { border = "none", draw = { treesitter = { "lsp" } } },
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
    },

    cmdline = {
        completion = {
            list = { selection = { preselect = false } },
            menu = {
                auto_show = function()
                    return vim.fn.getcmdtype() == ":"
                end,
            },
            ghost_text = { enabled = true },
        },
    },
})

vim.lsp.config("*", {
    capabilities = blink.get_lsp_capabilities({
        workspace = { fileOperations = { didRename = true, willRename = true } },
    }),
})
