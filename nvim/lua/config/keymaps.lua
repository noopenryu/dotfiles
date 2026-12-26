local map = vim.keymap.set

-- Go to
map("n", "gl", "$", { desc = "Go to end of line" })
map("n", "gh", "^", { desc = "Go to start of line" })

-- autopair jump (jump over the closing pair) - <esc>la
