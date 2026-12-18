-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Absolute line numbers while inserting, relative otherwise (current window only)
local numbertoggle = vim.api.nvim_create_augroup("user_numbertoggle", { clear = true })

vim.api.nvim_create_autocmd({ "InsertEnter", "InsertLeave" }, {
  group = numbertoggle,
  callback = function(ev)
    if vim.bo.filetype == "snacks_dashboard" or not vim.wo.number then
      return
    end
    vim.wo.relativenumber = ev.event == "InsertLeave"
  end,
})
