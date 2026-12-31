-- A single, minimal bottom statusline inspired by the screenshot.
-- No editor winbar; native tabpages provide the optional top tabline.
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
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch' },
    lualine_c = {
      { 'filename', path = 1, symbols = { modified = ' ●', readonly = ' ', unnamed = '[No Name]' } },
    },
    lualine_x = {
      { 'diff' },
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
})

