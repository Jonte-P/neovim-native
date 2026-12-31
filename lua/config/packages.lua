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
  gh('stevearc/overseer.nvim'),
  gh('stevearc/conform.nvim'),
  gh('folke/trouble.nvim'),
  gh('folke/which-key.nvim'),
  gh('mason-org/mason.nvim'),
  gh('mfussenegger/nvim-dap'),
  gh('nvim-neotest/nvim-nio'),
  gh('rcarriga/nvim-dap-ui'),
  gh('chomosuke/typst-preview.nvim', nil, vim.version.range('1.*')),
})
require('mason').setup()

