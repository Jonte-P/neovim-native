-- Trouble presents diagnostics and quickfix/location lists without replacing
-- native vim.diagnostic navigation keys.
require('trouble').setup({})
vim.keymap.set('n', '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', {
  desc = 'Toggle workspace diagnostics',
})
vim.keymap.set('n', '<leader>xb', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', {
  desc = 'Toggle buffer diagnostics',
})
