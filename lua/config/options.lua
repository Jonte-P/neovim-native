-- Sensible native editing defaults for both Windows and Linux.
-- Undo history persists after Neovim exits (stored in Neovim's state directory).
vim.opt.undofile = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.signcolumn = 'yes'
vim.opt.scrolloff = 4

-- Show native tabpages only when multiple workspace layouts exist.
vim.opt.showtabline = 1
