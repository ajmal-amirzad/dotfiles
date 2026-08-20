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

      local map_cmd = function(lhs, command, description)
        vim.keymap.set("n", lhs, command, {
          buffer = true,
          desc = description,
          silent = true,
        })
      end

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "kotlin",
        callback = function()
          local prefix = "<localleader>k"

          map_cmd(prefix .. "t", "<cmd>KotlinNewFromTemplate<cr>", "New from template")
          map_cmd(prefix .. "r", "<cmd>KotlinReloadWorkspace<cr>", "Reload workspace")
          map_cmd(prefix .. "x", "<cmd>KotlinCleanWorkspace<cr>", "Clean workspace")
          map_cmd(prefix .. "z", "<cmd>KotlinRestart<cr>", "Restart Kotlin LSP")
          map_cmd(prefix .. "m", "<cmd>KotlinRunMain<cr>", "Run main")
          map_cmd(prefix .. "k", "<cmd>KotlinDebug<cr>", "Debug")
          map_cmd(prefix .. "K", "<cmd>KotlinDebugMain<cr>", "Debug main")

          -- Custom Gradle debugger
          local gradle_debug = require("config.kotlin-gradle-debug")
          gradle_debug.setup()

          map_cmd(prefix .. "d", gradle_debug.start, "Debug with Grade")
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
}
