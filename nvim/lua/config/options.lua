local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.cursorline = true -- highlight current line
opt.wrap = false -- no soft-wrap
opt.scrolloff = 10 -- keep 10 row above/below cursor
opt.sidescrolloff = 8 -- keep 8 column left/right of cursor

-- Indentation
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.smartindent = false -- use nvim-treesitter smartindent hence disable it.
opt.autoindent = true
opt.breakindent = false -- because softwrap (opt.wrap set to false, hence it's would be set to false.
opt.shiftround = true

-- Search settings
opt.ignorecase = true
opt.smartcase = true
 -- opt.hlsearch = fasle
opt.incsearch = true

-- Visual settings
opt.termguicolors = true
opt.showmatch = true
opt.cmdheight = 1
opt.confirm = true -- confirm to save changes before existing modified buffer
opt.ruler = false
opt.signcolumn = "yes"

-- File handling
opt.autoread = true
opt.autowrite = true
opt.autochdir = false
opt.encoding = "UTF-8"
opt.backup = false
opt.writebackup = true
opt.swapfile = false
opt.undofile = true

-- Regex/Search perf handling (default for now)
opt.redrawtime = 2000
opt.maxmempattern = 1000

-- Fold settings
opt.smoothscroll = true
opt.foldlevel = 99
opt.grepprg = "rg --vimgrep"
opt.grepformat = "%f:%l:%c:%m"

-- Split behavior
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "cursor" -- default as cursor, check is need chagne to screen

opt.laststatus = 3

-- nvim clipboard
opt.clipboard = 'unnamedplus'

-- disable legacy plugins
vim.g.loaded_python3_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- disable netrw replace by nvim-tree.lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- autosave
vim.g.autoformat = true

-- disable arrow keys in nvim
local modes = { "n", "i", "v" }
local arrows = { "<Up>", "<Down>", "<Left>", "<Right>" }

for _, mode in ipairs(modes) do
  for _, key in ipairs(arrows) do
    vim.keymap.set(mode, key, "<nop>", { silent = true, desc = "Disable arrow keys" })
  end
end
