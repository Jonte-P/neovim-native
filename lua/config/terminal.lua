-- Native, interactive PTY terminal for input-driven scripts.
-- Overseer remains responsible for regular project build/test tasks.
local M = {}

local runners = {
  javascript = function(file) return { 'node', file } end,
  typescript = function(file) return { 'node', '--experimental-strip-types', file } end,
  python = function(file)
    local python = vim.fn.executable('python') == 1 and 'python' or 'python3'
    return { python, file }
  end,
  lua = function(file) return { 'lua', file } end,
  go = function(file) return { 'go', 'run', file } end,
  sh = function(file) return { 'sh', file } end,
  powershell = function(file) return { 'pwsh', '-NoProfile', '-File', file } end,
}

function M.run_file()
  local original = vim.api.nvim_get_current_buf()
  local file = vim.api.nvim_buf_get_name(original)
  if file == '' or vim.bo[original].buftype ~= '' then
    vim.notify('Save a source file before running it.', vim.log.levels.WARN)
    return
  end
  local runner = runners[vim.bo[original].filetype]
  if not runner then
    vim.notify('No interactive runner configured for: ' .. vim.bo[original].filetype, vim.log.levels.WARN)
    return
  end
  local cmd = runner(file)
  if vim.fn.executable(cmd[1]) ~= 1 then
    vim.notify('Executable not found on PATH: ' .. cmd[1], vim.log.levels.ERROR)
    return
  end

  -- Save the source file first, but do not continue if a write fails.
  local saved, err = pcall(vim.api.nvim_buf_call, original, function()
    vim.cmd('update')
  end)
  if not saved then
    vim.notify('Could not save source file: ' .. tostring(err), vim.log.levels.ERROR)
    return
  end

  vim.cmd('botright 12new')
  local term_buf = vim.api.nvim_get_current_buf()
  vim.bo[term_buf].bufhidden = 'hide'
  local job = vim.fn.termopen(cmd, {
    cwd = vim.fn.fnamemodify(file, ':h'),
  })
  if job <= 0 then
    vim.notify('Failed to launch interactive terminal.', vim.log.levels.ERROR)
    return
  end
  vim.cmd('startinsert')
end

vim.api.nvim_create_user_command('RunFileInteractive', M.run_file, {
  desc = 'Run the current file in an interactive native terminal',
})
vim.keymap.set('n', '<leader>ri', M.run_file, {
  desc = 'Run current file interactively',
})

return M
