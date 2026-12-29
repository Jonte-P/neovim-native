-- Native terminal for the current JavaScript/TypeScript test file.
-- General interactive script execution is handled by Overseer.
local M = {}

local function check_typescript_node()
  local version = vim.fn.system({ 'node', '--version' })
  local major, minor = version:match('v(%d+)%.(%d+)')
  major, minor = tonumber(major), tonumber(minor)
  if not major or major < 22 or (major == 22 and minor < 6) then
    vim.notify('Native TypeScript execution requires Node.js 22.6+.', vim.log.levels.ERROR)
    return false
  end
  return true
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

local function run_in_terminal(cmd, file)
  vim.cmd('botright 12new')
  local term_buf = vim.api.nvim_get_current_buf()
  vim.bo[term_buf].bufhidden = 'hide'
  local job = vim.fn.termopen(cmd, {
    cwd = vim.fn.fnamemodify(file, ':h'),
  })
  if job <= 0 then
    vim.notify('Failed to launch test terminal.', vim.log.levels.ERROR)
    return
  end
  vim.cmd('startinsert')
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

return M
