-- Set <space> as the leader key.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Use an indentation of 4 spaces.
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.expandtab = true
vim.opt.softtabstop = 4
vim.opt.shiftround = true
vim.opt.breakindent = true

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.cursorlineopt = "number"

-- Case insensitive searching UNLESS /C or the search has capitals.
vim.o.ignorecase = true
vim.o.smartcase = true

-- Folding (treesitter)
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldtext = ""
vim.opt.foldlevel = 99

-- Use ripgrep
vim.opt.grepprg = "rg --vimgrep --smart-case"
vim.opt.grepformat = "%f:%l:%c:%m"

-- Window and UI
vim.opt.termguicolors = true
vim.opt.wrap = false
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.smoothscroll = true
vim.opt.cmdheight = 0
vim.opt.laststatus = 3

-- Clipboard
vim.o.clipboard = "unnamedplus"
vim.g.clipboard = {
    name = "dms",
    copy = { ["+"] = "dms clipboard copy", ["*"] = "dms clipboard copy" },
    paste = { ["+"] = "dms clipboard paste", ["*"] = "dms clipboard paste" },
    cache_enabled = true,
}

-- Message routing through ui2 (experimental, 0.12+)
require("vim._core.ui2").enable({
    msg = {
        targets = {
            default = "msg",
            confirm = "cmd",
            -- Send long command outputs directly to the scrollable pager
            list_cmd = "pager",
            shell_cmd = "pager",
            shell_out = "pager",
            shell_err = "pager",
            verbose = "pager",
            -- Keep interactive feedback in the cmdline
            search_cmd = "cmd",
            search_count = "cmd",
            wildlist = "cmd",
        },
        msg = { height = 0.20 },
        pager = { height = 0.33 },
    },
})

vim.lsp.enable({ "lua_ls", "bashls" })

-- Interactive textual undotree:
vim.cmd.packadd("nvim.undotree")
