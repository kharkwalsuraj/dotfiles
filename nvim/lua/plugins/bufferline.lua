vim.pack.add(
    { { src = "https://github.com/akinsho/bufferline.nvim", version = vim.version.range("*") } },
    { confirm = false }
)

local function from(group)
    local fg = { attribute = "fg", highlight = group }
    local bg = { attribute = "bg", highlight = group }
    return { fg = fg, bg = bg }
end

-- File icon backgrounds are built from these, so point them at the colors the theme gives the tabs
require("bufferline").setup({
    options = {
        name_formatter = function(buf)
            if vim.startswith(buf.path, "oil://") then
                return "oil/" .. vim.fs.basename(vim.fs.dirname(buf.path))
            end
        end,
    },
    highlights = {
        background = from("BufferLineBackground"),
        buffer_visible = from("BufferLineBufferVisible"),
        buffer_selected = from("BufferLineBufferSelected"),
    },
})
