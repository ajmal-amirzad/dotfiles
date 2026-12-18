-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local wk = require("which-key")
local utils = require("config.custom.utils")
local diffview_branches = require("config.custom.diffview-branches")
local diffview_commits = require("config.custom.diffview-commits")

wk.add({
  { "ga", group = "Calls", icon = { icon = "󰙅", color = "azure" } },
  { "<leader>gw", group = "Worktree", icon = { icon = "󰙅", color = "azure" } },
  { "m", group = "Move line", icon = { icon = "", color = "green" }, mode = { "n", "x" } },
  { "<leader>gv", group = "Diffview", icon = { icon = "󱞊", color = "green" } },
  { "<leader>wy", group = "Resize Window", icon = { icon = "󰩨", color = "green" } },
  { "<C-w>y", group = "Resize Window", icon = { icon = "󰩨", color = "green" } },
  { "<leader>m", group = "bookmark", icon = { icon = "", color = "azure" }, mode = { "n", "x" } },
  { "<leader>wb", group = "Resize vertical window", icon = { icon = "󰓡", color = "red" } },
  { "<leader>wc", group = "Resize horizontal window", icon = { icon = "󰓢", color = "red" } },
  { "<C-w>b", group = "Resize vertical window", icon = { icon = "󰓡", color = "red" } },
  { "<C-w>c", group = "Resize horizontal window", icon = { icon = "󰓢", color = "red" } },
  { "<localleader>c", group = "Conflict", icon = { icon = "󰽜", color = "azure" }, mode = { "n", "x" } },
  { "<localleader>d", group = "Diff Hunk", icon = { icon = "", color = "orange" }, mode = { "n", "x" } },
  { "<localleader>n", group = "Next", icon = { icon = "󰒭", color = "yellow" }, mode = { "n", "x" } },
  { "<localleader>p", group = "Previous", icon = { icon = "󰒮", color = "yellow" }, mode = { "n", "x" } },
  { "<localleader>x", group = "Restore Left Side", icon = { icon = "󰙰", color = "green" }, mode = { "n", "x" } },
})

diffview_branches.apply("<leader>gvb")
diffview_commits.apply("<leader>gvc")

-- Remap multicursor next/previous to z
vim.keymap.set("n", "]z", "]C", { desc = "Next Multicursor" })
vim.keymap.set("n", "[z", "[C", { desc = "Previous Multicursor" })

-- Remap <Esc> to clear multicursors and search highlights before performing the normal <Esc> action
vim.keymap.set({ "i", "n", "s" }, "<Esc>", function()
  local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
  if #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, {}) > 0 then
    vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  end
  vim.cmd("noh")
  return "<Esc>"
end, { expr = true, silent = true, desc = "Clear Multicursors, Clear hlsearch, and Escape" })

-- Remap awkward motions
vim.keymap.set({ "n", "x", "o" }, "gh", "^", { desc = "Go to start of line (^)" })
vim.keymap.set({ "n", "x", "o" }, "gl", "$", { desc = "Go to end of line ($)" })

vim.keymap.set("n", "<leader>bh", "<cmd>BufferLineCloseRight<CR>", { desc = "Delete buffers to the right" })

vim.keymap.set("n", "<leader>ghP", "<cmd>Gitsigns preview_hunk<CR>", { desc = "Preview" })

vim.keymap.set("n", "<leader>ba", "<cmd>%bd<CR>", { desc = "Close All Buffers" })

vim.keymap.set("n", "[p", '<Cmd>exe "put! " . v:register<CR>', { desc = "Paste Above" })
vim.keymap.set("n", "]p", '<Cmd>exe "put " . v:register<CR>', { desc = "Paste Below" })

vim.keymap.set("n", "<leader>cz", function()
  vim.cmd("lsp restart")
  vim.notify("LSP restarted", vim.log.levels.INFO)
end, { desc = "Restart LSP" })

vim.keymap.set("n", "<leader>ghe", function()
  require("gitsigns").diff()
end, { desc = "Diff All Files" })

vim.keymap.set("n", "<leader>ghq", function()
  require("gitsigns").setloclist()
end, { desc = "Hunks List This" })

vim.keymap.set("n", "<leader>ghQ", function()
  require("gitsigns").setloclist(0, "all")
end, { desc = "Hunks List This ~" })

local sizes = {
  { size = 0.20, key = "2", desc = "Set size to 20%" },
  { size = 0.30, key = "3", desc = "Set size to 30%" },
  { size = 0.40, key = "4", desc = "Set size to 40%" },
  { size = 0.50, key = "5", desc = "Set size to 50%" },
  { size = 0.60, key = "6", desc = "Set size to 60%" },
  { size = 0.70, key = "7", desc = "Set size to 70%" },
  { size = 0.80, key = "8", desc = "Set size to 80%" },
  { size = 0.90, key = "9", desc = "Set size to 90%" },
}

for _, size in ipairs(sizes) do
  vim.keymap.set("n", "<leader>wb" .. size.key, function()
    utils.resize_window(size.size, "vertical")
  end, { desc = size.desc })

  vim.keymap.set("n", "<C-w>b" .. size.key, function()
    utils.resize_window(size.size, "vertical")
  end, { desc = size.desc })

  vim.keymap.set("n", "<leader>wc" .. size.key, function()
    utils.resize_window(size.size, "horizontal")
  end, { desc = size.desc })

  vim.keymap.set("n", "<C-w>c" .. size.key, function()
    utils.resize_window(size.size, "horizontal")
  end, { desc = size.desc })
end

-- Original LazyVim Eval: move to <leader>dE
vim.keymap.set({ "n", "x" }, "<leader>dE", function()
  require("dapui").eval()
end, { desc = "Eval" })

-- Eval and focus: use <leader>de
vim.keymap.set({ "n", "x" }, "<leader>de", function()
  require("dapui").eval()

  vim.schedule(function()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win).relative ~= "" then
        vim.api.nvim_set_current_win(win)
        break
      end
    end
  end)
end, { desc = "Eval and Focus" })
