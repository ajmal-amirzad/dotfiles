return {
  {
    "Weissle/persistent-breakpoints.nvim",
    dependencies = {
      "mfussenegger/nvim-dap",
    },
    event = "BufReadPost",
    config = function()
      require("persistent-breakpoints").setup({
        load_breakpoints_event = { "BufReadPost" },
      })
    end,
    keys = {
      {
        "<leader>db",
        function()
          require("persistent-breakpoints.api").toggle_breakpoint()
        end,
        desc = "Toggle Breakpoint",
      },
      {
        "<leader>dB",
        function()
          require("persistent-breakpoints.api").set_conditional_breakpoint()
        end,
        desc = "Conditional Breakpoint",
      },
      {
        "<leader>dx",
        function()
          require("persistent-breakpoints.api").clear_all_breakpoints()
        end,
        desc = "Clear All Breakpoints",
      },
      {
        "<leader>dd",
        function()
          require("persistent-breakpoints.api").set_log_point()
        end,
        desc = "Log Point",
      },
    },
  },
}
