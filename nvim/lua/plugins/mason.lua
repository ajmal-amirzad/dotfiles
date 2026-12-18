return {
  "mason-org/mason.nvim",
  optional = true,
  opts = function(_, opts)
    opts.ensure_installed = opts.ensure_installed or {}
    vim.list_extend(opts.ensure_installed, {
      "sqlfluff", -- required by conform
      "prettier", -- required by conform
      "eslint_d", -- required by nvim-lint
    })
  end,
}
