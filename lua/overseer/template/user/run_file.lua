-- Automatically discovered by Overseer as a user task template.
-- Standalone scripts only; builds and project tasks remain handled separately.
local commands = {
  python = function(file)
    return { vim.fn.exepath('python') ~= '' and 'python' or 'python3', file }
  end,
  javascript = function(file)
    return { 'node', file }
  end,
  typescript = function(file)
    -- Prefer a globally available tsx when present; otherwise use native
    -- Node type stripping for standalone TS with erasable syntax.
    if vim.fn.executable('tsx') == 1 then
      return { 'tsx', file }
    end
    if vim.fn.executable('node') ~= 1 then
      error('Install Node.js 22.6+ or tsx to run TypeScript')
    end
    local version = vim.fn.system({ 'node', '--version' })
    local major, minor = version:match('v(%d+)%.(%d+)')
    major, minor = tonumber(major), tonumber(minor)
    if not major or major < 22 or (major == 22 and minor < 6) then
      error('TypeScript needs tsx on PATH or Node.js 22.6+ for type stripping')
    end
    return { 'node', '--experimental-strip-types', file }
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
    -- Ensure the task runs the latest saved version of the source file.
    vim.cmd('update')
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
