vim.o.clipboard = "unnamedplus"
vim.g.clipboard = {
    name = "dms",
    copy = { ["+"] = "dms clipboard copy", ["*"] = "dms clipboard copy" },
    paste = { ["+"] = "dms clipboard paste", ["*"] = "dms clipboard paste" },
    cache_enabled = true,
}
