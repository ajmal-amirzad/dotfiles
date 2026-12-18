return {
  "mfussenegger/nvim-lint",
  dependencies = {
    "mason-org/mason.nvim",
  },
  opts = {
    linters_by_ft = {
      javascript = {
        "eslint_d",
      },
      javascriptreact = {
        "eslint_d",
      },
      ["javascript.jsx"] = {
        "eslint_d",
      },
      typescript = {
        "eslint_d",
      },
      typescriptreact = {
        "eslint_d",
      },
      ["typescript.tsx"] = {
        "eslint_d",
      },
    },
  },
}
