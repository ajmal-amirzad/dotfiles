return {
  -- Main Kotlin Plugin (Official JetBrains LSP + extras)
  {
    "AlexandrosAlexiou/kotlin.nvim",
    ft = { "kotlin" },
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "stevearc/oil.nvim",
      "folke/trouble.nvim",
    },

    config = function()
      require("kotlin").setup({
        root_markers = {
          "gradlew",
          "build.gradle.kts",
          "build.gradle",
          "settings.gradle",
          "settings.gradle.kts",
          "mvnw",
          "pom.xml",
        },
        inlay_hints = {
          enabled = true,
        },
        folding = {
          enabled = true,
        },
      })

      require("dap").configurations.kotlin[1].mainClass = require("config.custom.utils").kotlin_qualified_class_name

      -- kotlin.nvim commands on <localleader>k (buffer-local, Kotlin buffers only)
      local keymaps = {
        -- run / debug
        { "r", "KotlinRunMain", "Run main" },
        { "d", "KotlinDebug", "Debug" },
        { "D", "KotlinDebugMain", "Debug main" },
        -- navigation
        { "g", "KotlinGoToTest", "Go to test/implementation" },
        -- create
        { "t", "KotlinNewFromTemplate", "New from template" },
        -- workspace / LSP
        { "w", "KotlinReloadWorkspace", "Reload workspace" },
        { "x", "KotlinCleanWorkspace", "Clean workspace" },
        { "z", "KotlinRestart", "Restart Kotlin LSP" },
      }

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_kotlin_keymaps", { clear = true }),
        pattern = "kotlin",
        callback = function(event)
          for _, item in ipairs(keymaps) do
            local rhs = type(item[2]) == "string" and "<cmd>" .. item[2] .. "<CR>" or item[2]
            vim.keymap.set("n", "<localleader>k" .. item[1], rhs, { buffer = event.buf, desc = item[3] })
          end
        end,
      })

      -- require("mason-lspconfig").setup({
      --   automatic_enable = {
      --     exclude = { "kotlin_lsp" },
      --   },
      -- })
    end,
  },
  -- IMPORTANT: Exclude kotlin_lsp from mason-lspconfig's automatic_enable
  -- so kotlin.nvim can start it with its custom handlers.
  {
    "mason-org/mason-lspconfig.nvim",
    opts = {
      automatic_enable = {
        exclude = { "kotlin_lsp" },
      },
    },
  },

  -- which-key group for the <localleader>k keymaps above
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        { "<localleader>k", group = "Kotlin", icon = { icon = "", color = "blue" }, mode = { "n", "x" } },
      },
    },
  },

  -- Treesitter parser
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "kotlin" } },
  },

  -- Mason tools
  {
    "mason-org/mason.nvim",
    optional = true,
    opts = {
      ensure_installed = {
        "kotlin-lsp", -- language server (started by kotlin.nvim)
        "detekt", -- linter (nvim-lint)
      },
    },
  },

  -- Linter
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = { linters_by_ft = { kotlin = { "detekt" } } },
  },

  -- Tests
  {
    "nvim-neotest/neotest",
    optional = true,
    dependencies = { "codymikol/neotest-kotlin" },
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      require("config.custom.neotest-patch.patch-kotlin").apply()
      table.insert(opts.adapters, require("neotest-kotlin"))
    end,
  },
}
