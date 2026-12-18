return {
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "jb" },
  },
  {
    "nickkadutskyi/jb.nvim",
    lazy = true,
    priority = 1000,
    opts = {
      snacks = { explorer = { enabled = false } },
      telescope = { enabled = false },
    },
  },
  {
    "Aejkatappaja/cendre",
    lazy = true,
    opts = {
      background = "hard", -- "hard" | "medium" | "soft"
      italic_virtual_text = true,
    },
  },
  {
    "Mofiqul/vscode.nvim",
    lazy = true,
    opts = {},
  },
  {
    "EdenEast/nightfox.nvim",
    lazy = true,
  },
  {
    "savq/melange-nvim",
    lazy = true,
  },
}
