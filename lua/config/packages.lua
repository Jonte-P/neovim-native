local function gh(repo, name, version)
  return { src = 'https://github.com/' .. repo, name = name, version = version }
end
vim.pack.add({
  gh('nvim-tree/nvim-web-devicons'),
  gh('catppuccin/nvim', 'catppuccin'),
  gh('stevearc/oil.nvim'),
  gh('nvim-lualine/lualine.nvim'),
  gh('neovim/nvim-lspconfig'),
  gh('romus204/tree-sitter-manager.nvim'),
  gh('rafamadriz/friendly-snippets'),
  gh('saghen/blink.cmp', nil, vim.version.range('1.*')),
  gh('nvim-lua/plenary.nvim'),
  gh('sindrets/diffview.nvim'),
  gh('ibhagwan/fzf-lua'),
  gh('NeogitOrg/neogit'),
  gh('lewis6991/gitsigns.nvim'),
  gh('romgrk/barbar.nvim'),
  gh('stevearc/overseer.nvim'),
  gh('stevearc/conform.nvim'),
  gh('folke/trouble.nvim'),
  gh('nvim-mini/mini.surround'),
  gh('folke/which-key.nvim'),
  gh('mason-org/mason.nvim'),
  gh('mfussenegger/nvim-dap'),
  gh('nvim-neotest/nvim-nio'),
  gh('rcarriga/nvim-dap-ui'),
  gh('chomosuke/typst-preview.nvim', nil, vim.version.range('1.*')),
})
require('mason').setup()

-- Optional convenience command for cleaning unused native vim.pack plugins.
-- "Inactive" means not registered by vim.pack.add() in this session.
vim.api.nvim_create_user_command('PackClean', function()
  local unused = {}
  for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
    if not plugin.active and plugin.spec and plugin.spec.name then
      table.insert(unused, plugin.spec.name)
    end
  end

  table.sort(unused)
  if #unused == 0 then
    vim.notify('No unused vim.pack plugins found.', vim.log.levels.INFO)
    return
  end

  local message = 'Delete these inactive plugins?\n\n  ' .. table.concat(unused, '\n  ')
  vim.ui.select({ 'Cancel', 'Delete ' .. #unused .. ' plugins' }, {
    prompt = message,
  }, function(choice)
    if choice ~= 'Delete ' .. #unused .. ' plugins' then
      return
    end
    local ok, err = pcall(vim.pack.del, unused)
    if ok then
      vim.notify('Removed ' .. #unused .. ' unused vim.pack plugins.', vim.log.levels.INFO)
    else
      vim.notify('PackClean: ' .. tostring(err), vim.log.levels.ERROR)
    end
  end)
end, { desc = 'Remove unused native vim.pack plugins (with confirmation)' })
