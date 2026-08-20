return {
  "stevearc/conform.nvim",
  dependencies = {
    "mason-org/mason.nvim",
  },
  opts = function(_, opts)
    opts.formatters_by_ft = opts.formatters_by_ft or {}
    opts.formatters = opts.formatters or {}

    opts.formatters.sqlfluff = {
      options = {
        dialect = "ansi",
      },
    }

    opts.formatters_by_ft.sql = { "sqlfluff" }
    opts.formatters_by_ft.go = { "goimports", "gofumpt" }
    opts.formatters_by_ft.javascript = { "prettier" }
    opts.formatters_by_ft.javascriptreact = { "prettier" }
    opts.formatters_by_ft.typescript = { "prettier" }
    opts.formatters_by_ft.typescriptreact = { "prettier" }
    opts.formatters_by_ft.json = { "prettier" }
    opts.formatters_by_ft.jsonc = { "prettier" }
    opts.formatters_by_ft.yaml = { "prettier" }
    opts.formatters_by_ft.markdown = { "prettier" }
    opts.formatters_by_ft.python = {
      "ruff_fix",
      "ruff_organize_imports",
      "ruff_format",
    }
    opts.formatters_by_ft.cs = { "csharpier" }

    return opts
  end,
}
