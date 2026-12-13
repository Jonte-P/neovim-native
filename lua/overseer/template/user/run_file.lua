-- Automatically discovered by Overseer as a user task template.
-- Standalone scripts only; builds and project tasks remain handled separately.
local commands = {
  python = function(file)
    return { vim.fn.exepath('python') ~= '' and 'python' or 'python3', file }
  end,
  javascript = function(file)
    return { 'node', file }
  end,
  lua = function(file)
    return { 'lua', file }
  end,
  go = function(file)
    return { 'go', 'run', file }
  end,
  sh = function(file)
    return { 'sh', file }
  end,
  powershell = function(file)
    return { 'pwsh', '-NoProfile', '-File', file }
  end,
}

return {
  name = 'Run current file',
  desc = 'Run a standalone source file with its interpreter',
  condition = {
    filetype = vim.tbl_keys(commands),
  },
  builder = function()
    local file = vim.api.nvim_buf_get_name(0)
    if file == '' then
      error('Save this file before running it')
    end
    local build = commands[vim.bo.filetype]
    local cmd = build(file)
    if vim.fn.executable(cmd[1]) ~= 1 then
      error('Executable not found on PATH: ' .. cmd[1])
    end
    return {
      name = 'Run ' .. vim.fn.fnamemodify(file, ':t'),
      cmd = cmd,
      cwd = vim.fn.fnamemodify(file, ':h'),
      components = { 'default' },
    }
  end,
}
