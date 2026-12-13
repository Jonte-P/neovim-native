assert(vim.pack, 'Neovim 0.12+ with vim.pack is required')
vim.g.mapleader = '\\'
vim.g.maplocalleader = ' '
vim.g.barbar_auto_setup = false
vim.o.background = 'dark'
vim.o.termguicolors = true
vim.o.showmode = false
vim.o.timeoutlen = 300
require('config.options')
require('config.packages')
require('config.plugins')
require('config.keymaps')
require('config.lsp')
