local function gh(repo, name, version)
  return { src = 'https://github.com/' .. repo, name = name, version = version }
end
vim.pack.add({
  gh('nvim-tree/nvim-web-devicons'),
  gh('catppuccin/nvim', 'catppuccin'),
  gh('nvim-tree/nvim-tree.lua'),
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
  gh('folke/which-key.nvim'),
  gh('chomosuke/typst-preview.nvim', nil, vim.version.range('1.*')),
})
if vim.env.NVIM_USE_MASON == '1' then
  vim.pack.add({ gh('mason-org/mason.nvim') })
  require('mason').setup()
end
vim.api.nvim_create_user_command('PackUpdate', function() vim.pack.update() end, {})
