vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("kharkwalsuraj/quit_with_q", { clear = true }),
    desc = "Quit utility buffers with q",
    pattern = { "git", "help", "man", "qf", "scratch" },
    callback = function(args)
        if args.match ~= "help" or not vim.bo[args.buf].modifiable then
            vim.keymap.set("n", "q", "<cmd>quit<cr>", { buffer = args.buf, desc = "Quit buffer" })
        end
    end,
})

vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
    group = vim.api.nvim_create_augroup("kharkwalsuraj/highlight_ops", { clear = true }),
    desc = "Highlight yanked and pasted text",
    callback = function()
        vim.hl.hl_op({ higroup = "IncSearch", timeout = 150 })
    end,
})
