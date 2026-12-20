local map = vim.keymap.set
local opts = {silent = true}


-- nvim-tree.lua keymap
map('n', '<C-n>', ':NvimTreeToggle<CR>')
map('n', '<leader>e', ':NvimTreeFocus<CR>')

-- nvim-telescope keymaps
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })

-- Go to
map("n", "gl", "$", { desc = "Go to end of line" })
map("n", "gh", "^", { desc = "Go to start of line" })

-- autopair jump (jump over the closing pair) - <esc>la
