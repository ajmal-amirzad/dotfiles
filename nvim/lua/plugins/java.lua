return {
  {
    "nvim-java/nvim-java",
    config = false,
    init = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "java",
        callback = function(event)
          local map = vim.keymap.set
          local opts = { buffer = event.buf }

          local keymaps = {
            -- run
            { "r", "JavaRunnerRunMain", "Run" },
            { "x", "JavaRunnerStopMain", "Stop" },
            -- build
            { "bb", "JavaBuildBuildWorkspace", "Build workspace" },
            { "bc", "JavaBuildCleanWorkspace", "Clean Build workspace" },
            -- test
            { "ta", "JavaTestRunAllTests", "Run all tests" },
            { "tc", "JavaTestRunCurrentClass", "Run current class" },
            { "tm", "JavaTestRunCurrentMethod", "Run current method" },
            { "tA", "JavaTestDebugAllTests", "Debug all tests" },
            { "tC", "JavaTestDebugCurrentClass", "Debug current class" },
            { "tM", "JavaTestDebugCurrentMethod", "Debug current method" },
            { "tr", "JavaTestViewLastReport", "View last report" },
            -- refactoring
            { "ev", "JavaRefactorExtractVariable", "Extract variable" },
            { "eV", "JavaRefactorExtractVariableAllOccurrence", "Extract variable (all occurrences)" },
            { "ec", "JavaRefactorExtractConstant", "Extract constant" },
            { "em", "JavaRefactorExtractMethod", "Extract method" },
            { "ef", "JavaRefactorExtractField", "Extract field" },
            -- settings
            { "sc", "JavaDapConfig", "Dap config" },
            { "sp", "JavaProfile", "Java profile" },
            { "ss", "JavaRunnerSwitchLogs", "Runner switch logs" },
            { "st", "JavaRunnerToggleLogs", "Runner toggle logs" },
            { "sr", "JavaSettingsChangeRuntime", "Change runtime" },
          }

          for _, item in ipairs(keymaps) do
            map(
              { "n", "x" },
              "<localleader>j" .. item[1],
              "<cmd>" .. item[2] .. "<CR>",
              vim.tbl_extend("force", opts, { desc = item[3] })
            )
          end
        end,
      })
    end,
    dependencies = {
      {
        "neovim/nvim-lspconfig",
        opts = {
          servers = {
            jdtls = {
              settings = {
                java = {
                  configuration = {
                    updateBuildConfiguration = "automatic", -- Automatically updates the Java project configuration when build files change.
                  },
                  contentProvider = {
                    preferred = "fernflower", -- Use fernflower to decompile library code
                  },
                  eclipse = {
                    downloadSources = true, -- Automatically download sources for Eclipse projects
                  },
                  format = {
                    enabled = true,
                    onType = {
                      enabled = false,
                    },
                    settings = {
                      url = vim.fn.stdpath("config") .. "/eclipse-java-sane-style.xml",
                      profile = "SaneJava",
                    },
                  },
                  maven = {
                    downloadSources = true, -- Automatically download sources for Maven projects
                  },
                  inlayHints = {
                    parameterNames = {
                      enabled = "none", -- Don't show inlay hints
                    },
                  },
                  -- referencesCodeLens = {
                  --   enabled = false,
                  -- },
                },
              },
            },
          },
          setup = {
            jdtls = function()
              require("java").setup({
                jdk = { auto_install = false },
                root_markers = {
                  "mvnw",
                  "pom.xml",
                  "gradlew",
                  "build.gradle",
                  "build.gradle.kts",
                  "settings.gradle",
                  "settings.gradle.kts",
                },
              })
            end,
          },
        },
      },
    },
  },
}
