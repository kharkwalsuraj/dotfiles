local group = vim.api.nvim_create_augroup("treesitter", { clear = true })

-- Must come before vim.pack.add so the hook catches updates
vim.api.nvim_create_autocmd("PackChanged", {
    group = group,
    callback = function(ev)
        if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
            if not ev.data.active then
                vim.cmd.packadd("nvim-treesitter")
            end
            vim.cmd("TSUpdate")
        end
    end,
})

vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" }, { confirm = false })

vim.api.nvim_create_autocmd("FileType", {
    group = group,
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not lang or not vim.treesitter.language.add(lang) then
            return
        end

        pcall(vim.treesitter.start, ev.buf, lang)

        -- Already mentioned in settings.lua
        -- vim.wo[0][0].foldmethod = "expr"
        -- vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        -- vim.wo[0][0].foldlevel = 99

        if vim.treesitter.query.get(lang, "indents") then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})
