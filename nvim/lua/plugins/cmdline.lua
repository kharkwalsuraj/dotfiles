vim.pack.add({ "https://github.com/rachartier/tiny-cmdline.nvim" }, { confirm = false })

-- An empty native_types floats / and ? too
require("tiny-cmdline").setup({ position = { y = "20%" }, native_types = {} })
