vim.pack.add({
    "https://github.com/rachartier/tiny-inline-diagnostic.nvim",
}, { confirm = false })

require("tiny-inline-diagnostic").setup({
    options = {
        multilines = { enabled = true }, -- handle multiline diagnostics
        show_source = { enabled = true }, -- show which LSP reported it
    },
})

local circle = "\u{f111}" -- Nerd Font nf-fa-circle

vim.diagnostic.config({
    -- Turn off the built-in display to avoid duplicates
    virtual_text = false,
    virtual_lines = false,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = circle,
            [vim.diagnostic.severity.WARN] = circle,
            [vim.diagnostic.severity.INFO] = circle,
            [vim.diagnostic.severity.HINT] = circle,
        },
    },
})
