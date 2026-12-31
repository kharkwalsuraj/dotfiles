vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" }, { confirm = false })

local gitsigns = require("gitsigns")

gitsigns.setup({
    on_attach = function(bufnr)
        vim.keymap.set("n", "]g", function()
            gitsigns.nav_hunk("next")
        end, { buffer = bufnr, desc = "Next hunk" })
        vim.keymap.set("n", "[g", function()
            gitsigns.nav_hunk("prev")
        end, { buffer = bufnr, desc = "Previous hunk" })

        vim.keymap.set("n", "<leader>gs", gitsigns.stage_hunk, { buffer = bufnr, desc = "Stage/unstage hunk" })
        vim.keymap.set("n", "<leader>gr", gitsigns.reset_hunk, { buffer = bufnr, desc = "Reset hunk" })
        vim.keymap.set("n", "<leader>gp", gitsigns.preview_hunk, { buffer = bufnr, desc = "Preview hunk" })
        vim.keymap.set("n", "<leader>gb", gitsigns.blame_line, { buffer = bufnr, desc = "Blame line" })
        vim.keymap.set(
            "n",
            "<leader>gB",
            gitsigns.toggle_current_line_blame,
            { buffer = bufnr, desc = "Toggle inline blame" }
        )
        vim.keymap.set("n", "<leader>gd", gitsigns.diffthis, { buffer = bufnr, desc = "Diff this file" })
    end,
})
