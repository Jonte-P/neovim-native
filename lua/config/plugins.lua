vim.cmd.colorscheme('catppuccin')
require('oil').setup({
  default_file_explorer = true,
  columns = { 'icon' },
  view_options = { show_hidden = true },
  keymaps = {
    ['<CR>'] = { callback = function() require('config.oil_sidebar').select() end, desc = 'Open entry (in editor pane when using sidebar)' },
  },
})
require('lualine').setup({ options = { theme = 'auto' } })
require('gitsigns').setup({})
require('barbar').setup({ animation = true, clickable = true, auto_hide = false })
require('which-key').setup({})
require('overseer').setup({})
require('config.formatting')
require('config.diagnostics')
require('config.surround')
require('config.terminal')
require('config.dap')
require('typst-preview').setup({})
require('tree-sitter-manager').setup({
  ensure_installed = {},
  border = 'rounded',
  auto_install = false,
  highlight = true,
})
require('blink.cmp').setup({
  keymap = {
    preset = 'none',
    ['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation' },
    ['<C-d>'] = { 'scroll_documentation_up', 'fallback' },
    ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
    ['<CR>'] = { 'accept', 'fallback' },
    ['<Tab>'] = { 'select_next', 'snippet_forward', 'fallback' },
    ['<S-Tab>'] = { 'select_prev', 'snippet_backward', 'fallback' },
  },
  snippets = { preset = 'default' }, -- native vim.snippet
  sources = {
    default = { 'lsp', 'snippets' },
    providers = {
      snippets = {
        opts = {
          friendly_snippets = true,
          search_paths = { vim.fn.stdpath('config') .. '/snippets' },
        },
      },
    },
  },
  fuzzy = { implementation = 'lua' },
  completion = {
    list = { selection = { preselect = true, auto_insert = false } },
    documentation = { auto_show = true, auto_show_delay_ms = 350 },
  },
})
local fzf = require('fzf-lua')
fzf.setup({})
require('neogit').setup({ integrations = { fzf_lua = true, diffview = true } })
for key, action in pairs({ ff = 'files', fg = 'live_grep', fb = 'buffers', fh = 'helptags' }) do
  vim.keymap.set('n', '<leader>' .. key, fzf[action], { desc = action })
end
