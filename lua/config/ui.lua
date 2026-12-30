-- Quiet, two-level status display inspired by the screenshot.
-- A slim winbar shows editing context; the bottom statusline shows file details.
local function lsp_status()
  if #vim.lsp.get_clients({ bufnr = 0 }) > 0 then
    return 'LSP'
  end
  return ''
end

require('lualine').setup({
  options = {
    theme = 'auto',
    globalstatus = true,
    icons_enabled = true,
    component_separators = '',
    section_separators = '',
    disabled_filetypes = {
      winbar = { 'oil' },
    },
  },
  sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = {
      { 'filename', path = 1, symbols = { modified = ' ●', readonly = ' ', unnamed = '[No Name]' } },
    },
    lualine_x = {
      { 'diagnostics', sources = { 'nvim_diagnostic' }, sections = { 'error', 'warn' } },
      { lsp_status, color = { fg = '#89b4fa' } },
      { 'filetype', colored = false },
    },
    lualine_y = { 'location' },
    lualine_z = {},
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = { { 'filename', path = 0 } },
    lualine_x = {},
    lualine_y = {},
    lualine_z = {},
  },
  winbar = {
    lualine_a = { { 'mode', fmt = function(value) return value end } },
    lualine_b = { 'branch' },
    lualine_c = {},
    lualine_x = { 'diff' },
    lualine_y = {},
    lualine_z = {},
  },
  inactive_winbar = {},
})

require('barbar').setup({
  animation = false,
  clickable = true,
  auto_hide = 1,
  maximum_padding = 2,
  icons = {
    button = false,
    filetype = { enabled = true },
    modified = { button = '●' },
    diagnostics = {
      [vim.diagnostic.severity.ERROR] = { enabled = true },
      [vim.diagnostic.severity.WARN] = { enabled = true },
    },
    current = { separator = { left = '▎', right = ' ' } },
    inactive = { separator = { left = ' ', right = ' ' } },
    visible = { separator = { left = ' ', right = ' ' } },
  },
})
