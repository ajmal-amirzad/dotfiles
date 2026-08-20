-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- Python language server
vim.g.lazyvim_python_lsp = "basedpyright"

-- left/right arrow keys result in error when in insert mode in sql files
vim.g.omni_sql_no_default_maps = true
