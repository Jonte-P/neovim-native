-- Conform integrates external formatters and optionally falls back to native LSP.
-- Formatting is manual by default; nothing changes on save unexpectedly.
local conform = require('conform')
conform.setup({
  formatters_by_ft = {
    javascript = { 'prettier' },
    javascriptreact = { 'prettier' },
    typescript = { 'prettier' },
    typescriptreact = { 'prettier' },
    json = { 'prettier' },
    jsonc = { 'prettier' },
    css = { 'prettier' },
    scss = { 'prettier' },
    html = { 'prettier' },
    markdown = { 'prettier' },
    yaml = { 'prettier' },
    lua = { 'stylua' },
  },
})
vim.keymap.set({ 'n', 'v' }, '<leader>F', function()
  conform.format({ async = true, lsp_format = 'fallback' })
end, { desc = 'Format file or selection (Conform)' })
