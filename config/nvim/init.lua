--------------------- MY PERSONAL NEOVIM CONFIGURATION -------------------------
vim.g.mapleader = ' '
vim.g.maplocalleader = ','

vim.loader.enable()

require('config.util')
require('config.options')
require('config.autocmds')
require('config.keymaps')
require('config.statusline')
require('plugins.ui')
require('plugins.mini')
require('plugins.lsp')
require('plugins.treesitter')
require('plugins.coding')
require('plugins.editor')
require('plugins.misc')

vim.cmd('packadd nvim.difftool')
vim.cmd('packadd nvim.undotree')
