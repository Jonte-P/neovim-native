local map = vim.keymap.set
local opts = { noremap = true, silent = true }
vim.keymap.set('n', '<leader>t', function()
  require('config.oil_sidebar').toggle()
end, { desc = 'Toggle left Oil sidebar' })
vim.keymap.set('n', '<leader>o', '<Cmd>Oil<CR>', { desc = 'Open Oil in current window' })
vim.keymap.set('n', '<leader>r', ':OverseerRun<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<leader>rf', ':OverseerToggle<CR>', { noremap = true, silent = false })

-- Clear search highlight and register
map('n', '<Space>/', function()
  vim.cmd('nohlsearch')
  vim.fn.setreg('/', '')
end, { noremap = true, silent = true, desc = 'Clear search highlight and register' })

-- Buffers are native Neovim buffers; fzf-lua provides fuzzy navigation.
-- Keep the familiar Alt+, / Alt+. / Alt+c shortcuts.
map('n', '<A-,>', '<Cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<A-.>', '<Cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<A-c>', '<Cmd>bdelete<CR>', { desc = 'Close current buffer' })
map('n', '<C-p>', function()
  require('fzf-lua').buffers()
end, { desc = 'Find buffers' })

-- Native tabpages are layouts (not a separate buffer for every file).
map('n', '<leader>tn', '<Cmd>tabnew<CR>', { desc = 'New workspace tab' })
map('n', '<leader>tc', '<Cmd>tabclose<CR>', { desc = 'Close workspace tab' })
map('n', '<leader>t]', '<Cmd>tabnext<CR>', { desc = 'Next workspace tab' })
map('n', '<leader>t[', '<Cmd>tabprevious<CR>', { desc = 'Previous workspace tab' })
