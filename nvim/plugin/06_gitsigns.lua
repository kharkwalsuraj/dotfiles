vim.pack.add({ 'https://github.com/lewis6991/gitsigns.nvim' }, { confirm = false })

local gs = require('gitsigns')

gs.setup({
  on_attach = function(bufnr)
    vim.keymap.set('n', ']g', function() gs.nav_hunk('next') end, { buffer = bufnr, desc = 'Next hunk' })
    vim.keymap.set('n', '[g', function() gs.nav_hunk('prev') end, { buffer = bufnr, desc = 'Previous hunk' })

    vim.keymap.set('n', '<leader>gs', gs.stage_hunk, { buffer = bufnr, desc = 'Stage/unstage hunk' })
    vim.keymap.set('n', '<leader>gr', gs.reset_hunk, { buffer = bufnr, desc = 'Reset hunk' })
    vim.keymap.set('n', '<leader>gp', gs.preview_hunk, { buffer = bufnr, desc = 'Preview hunk' })
    vim.keymap.set('n', '<leader>gb', gs.blame_line, { buffer = bufnr, desc = 'Blame line' })
    vim.keymap.set('n', '<leader>gB', gs.toggle_current_line_blame, { buffer = bufnr, desc = 'Toggle inline blame' })
    vim.keymap.set('n', '<leader>gd', gs.diffthis, { buffer = bufnr, desc = 'Diff this file' })
  end,
})
