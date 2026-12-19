-- Node.js debugging with nvim-dap and the Mason js-debug-adapter.
-- Install the external adapter separately with :MasonInstall js-debug-adapter.
-- No additional DAP wrapper/plugin manager is required.
local dap = require('dap')
local dapui = require('dapui')

dapui.setup({})

local adapter_script = vim.fn.stdpath('data')
  .. '/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js'

dap.adapters['pwa-node'] = {
  type = 'server',
  host = '127.0.0.1',
  port = '${port}',
  executable = {
    command = 'node',
    args = { adapter_script, '${port}', '127.0.0.1' },
  },
}

local function launch_config(name, runtime_args)
  return {
    type = 'pwa-node',
    request = 'launch',
    name = name,
    program = '${file}',
    cwd = '${workspaceFolder}',
    runtimeExecutable = 'node',
    runtimeArgs = runtime_args,
    console = 'integratedTerminal',
    sourceMaps = true,
    skipFiles = { '<node_internals>/**' },
  }
end

local function attach_config()
  return {
    type = 'pwa-node',
    request = 'attach',
    name = 'Attach to Node.js process',
    processId = require('dap.utils').pick_process,
    cwd = '${workspaceFolder}',
    sourceMaps = true,
    skipFiles = { '<node_internals>/**' },
  }
end

dap.configurations.javascript = {
  launch_config('Launch current JavaScript file', {}),
  attach_config(),
}
dap.configurations.javascriptreact = dap.configurations.javascript

-- Native Node.js type stripping handles erasable TypeScript syntax.
-- For tsx/ts-node/compiled projects, use an appropriate project launch.json.
dap.configurations.typescript = {
  launch_config('Launch current TypeScript file (Node type stripping)', { '--experimental-strip-types' }),
  attach_config(),
}
dap.configurations.typescriptreact = dap.configurations.typescript

-- Support conventional VS Code project-specific launch configurations.
-- The adapter name in launch.json should be "pwa-node".
vim.api.nvim_create_user_command('DapLoadLaunchJson', function()
  local file = vim.fn.getcwd() .. '/.vscode/launch.json'
  if vim.fn.filereadable(file) == 0 then
    vim.notify('No .vscode/launch.json found in the working directory', vim.log.levels.WARN)
    return
  end
  require('dap.ext.vscode').load_launchjs(file, {
    ['pwa-node'] = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
  })
  vim.notify('Loaded debug configurations from ' .. file)
end, { desc = 'Load workspace .vscode/launch.json for Node.js debugging' })

vim.api.nvim_create_user_command('DapCheck', function()
  local missing = {}
  if vim.fn.executable('node') ~= 1 then
    table.insert(missing, 'Node.js (node on PATH)')
  end
  if vim.fn.filereadable(adapter_script) == 0 then
    table.insert(missing, 'Mason js-debug-adapter (:MasonInstall js-debug-adapter)')
  end
  if #missing == 0 then
    vim.notify('Node.js DAP prerequisites found.', vim.log.levels.INFO)
  else
    vim.notify('Missing debug prerequisites: ' .. table.concat(missing, '; '), vim.log.levels.WARN)
  end
end, { desc = 'Check Node.js debugging prerequisites' })

-- Keep the debugger UI in sync with actual sessions.
dap.listeners.after.event_initialized['neovim_native_dapui'] = function()
  dapui.open()
end
dap.listeners.before.event_terminated['neovim_native_dapui'] = function()
  dapui.close()
end
dap.listeners.before.event_exited['neovim_native_dapui'] = function()
  dapui.close()
end

local map = vim.keymap.set
map('n', '<leader>db', dap.toggle_breakpoint, { desc = 'DAP: toggle breakpoint' })
map('n', '<leader>dc', dap.continue, { desc = 'DAP: start / continue' })
map('n', '<leader>dn', dap.step_over, { desc = 'DAP: step over' })
map('n', '<leader>di', dap.step_into, { desc = 'DAP: step into' })
map('n', '<leader>do', dap.step_out, { desc = 'DAP: step out' })
map('n', '<leader>du', dapui.toggle, { desc = 'DAP: toggle debug UI' })
map('n', '<leader>dq', dap.terminate, { desc = 'DAP: terminate' })
map({ 'n', 'v' }, '<leader>de', dapui.eval, { desc = 'DAP: evaluate expression' })
