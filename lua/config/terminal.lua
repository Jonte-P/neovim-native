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

local function check_typescript_node()
  -- Native type stripping was introduced in Node.js 22.6.
  local version = vim.fn.system({ 'node', '--version' })
  local major, minor = version:match('v(%d+)%.(%d+)')
  major, minor = tonumber(major), tonumber(minor)
  if not major or major < 22 or (major == 22 and minor < 6) then
    vim.notify('Native TypeScript execution requires Node.js 22.6+; for older versions use an Overseer project task with tsx.', vim.log.levels.ERROR)
    return false
  end
  return true
end

local function run_in_terminal(cmd, file)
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

local function save_source_buffer(buf)
  local ok, err = pcall(vim.api.nvim_buf_call, buf, function()
    vim.cmd('update')
  end)
  if not ok then
    vim.notify('Could not save source file: ' .. tostring(err), vim.log.levels.ERROR)
  end
  return ok
end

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

  if vim.bo[original].filetype == 'typescript' and not check_typescript_node() then
    return
  end
  if not save_source_buffer(original) then
    return
  end
  run_in_terminal(cmd, file)
end


-- Execute a JS/TS test file using Node's built-in node:test runner.
-- Tests are placed in a native terminal, so output and any stdin stay visible.
function M.run_test_file()
  local buf = vim.api.nvim_get_current_buf()
  local file = vim.api.nvim_buf_get_name(buf)
  if file == '' or vim.bo[buf].buftype ~= '' then
    vim.notify('Save a JavaScript or TypeScript test file first.', vim.log.levels.WARN)
    return
  end
  local ft = vim.bo[buf].filetype
  if ft ~= 'javascript' and ft ~= 'typescript' then
    vim.notify('Node test runner expects a JavaScript or TypeScript file.', vim.log.levels.WARN)
    return
  end
  if vim.fn.executable('node') ~= 1 then
    vim.notify('Node.js is not available on PATH.', vim.log.levels.ERROR)
    return
  end
  if ft == 'typescript' and not check_typescript_node() then
    return
  end
  if not save_source_buffer(buf) then
    return
  end
  local cmd = { 'node', '--test' }
  if ft == 'typescript' then
    table.insert(cmd, '--experimental-strip-types')
  end
  table.insert(cmd, file)
  run_in_terminal(cmd, file)
end

vim.api.nvim_create_user_command('RunCurrentTest', M.run_test_file, {
  desc = 'Run the current JS/TS file with node --test',
})
vim.keymap.set('n', '<leader>rt', M.run_test_file, {
  desc = 'Run current JS/TS test file',
})

vim.api.nvim_create_user_command('RunFileInteractive', M.run_file, {
  desc = 'Run the current file in an interactive native terminal',
})
vim.keymap.set('n', '<leader>ri', M.run_file, {
  desc = 'Run current file interactively',
})

return M
