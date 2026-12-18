return {
  {
    "rmagatti/auto-session",
    lazy = false,
    opts = {
      suppressed_dirs = { "~/", "~/Desktop/", "~/Documents/" },
      bypass_save_filetypes = { "alpha", "dashboard", "snacks_dashboard" },
    },
    keys = {
      -- Will use Telescope if installed or a vim.ui.select picker otherwise
      { "<leader>qs", "<cmd>AutoSession search<CR>", desc = "Search session" },
      { "<leader>qS", "<cmd>AutoSession save<CR>", desc = "Save session" },
      { "<leader>qt", "<cmd>AutoSession toggle<CR>", desc = "Toggle autosave" },
      { "<leader>qd", "<cmd>AutoSession deletePicker<CR>", desc = "Delete session" },
    },
  },
  {
    "folke/persistence.nvim",
    enabled = false,
  },
}
