return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      opts.consumers = opts.consumers or {}
      opts.overseer = opts.overseer or {}

      opts.consumers.overseer = require("neotest.consumers.overseer")

      opts.overseer.enabled = true
      opts.overseer.force_default = true
    end,
  },
}
