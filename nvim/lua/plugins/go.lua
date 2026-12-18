return {
  -- gopls: code actions, codelenses, analyses, hints, formatting support
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        gopls = {
          init_options = {
            semanticTokens = true,
          },
          settings = {
            gopls = {
              gofumpt = false,
              usePlaceholders = true,
              completeUnimported = true,
              staticcheck = true,

              analyses = {
                nilness = true,
                unusedparams = true,
                unusedvariable = true,
                unusedwrite = true,
                useany = true,
                shadow = true,
              },

              codelenses = {
                gc_details = false,
                generate = true,
                regenerate_cgo = true,
                run_govulncheck = true,
                test = true,
                tidy = true,
                upgrade_dependency = true,
                vendor = true,
              },

              hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
              },

              directoryFilters = {
                "-.git",
                "-.vscode",
                "-.idea",
                "-.vscode-test",
                "-node_modules",
              },
            },
          },
        },
      },
    },
  },
  {
    "ray-x/go.nvim",
    dependencies = {
      "ray-x/guihua.lua",
      "neovim/nvim-lspconfig",
    },
    ft = { "go", "gomod", "gowork", "gotmpl", "gosum" },
    build = ':lua require("go.install").update_all_sync()',
    opts = {
      gofmt = "gofmt",
      goimports = "goimports",
      max_line_len = 120,

      -- Let LazyVim/lspconfig own gopls (settings + keymaps) to avoid conflicting config.
      lsp_cfg = false,
      lsp_keymaps = false,
      lsp_codelens = true,

      -- Disable gopls daemon mode
      gopls_remote_auto = false,

      icons = false,

      dap_debug = true,
      dap_debug_gui = true,
      dap_debug_vt = {
        enabled = true,
        enabled_commands = true,
        all_frames = true,
      },
      dap_port = -1,
      dap_timeout = 15,
      dap_retries = 20,
    },
    config = function(_, opts)
      require("go").setup(opts)

      -- go.nvim commands on <localleader>g (buffer-local, Go buffers only)
      local function prompt(title, cmd)
        return function()
          vim.ui.input({ prompt = title }, function(value)
            if value and value ~= "" then
              vim.cmd(cmd .. " " .. value)
            end
          end)
        end
      end

      local keymaps = {
        -- run
        { "r", "GoRun", "Run" },
        { "x", "GoStop", "Stop" },
        { "c", "GoCreateLaunch", "Create launch.json" },
        { "j", "GoAlt", "Switch test/impl" },
        { "J", "GoAltV", "Switch test/impl (vsplit)" },
        -- build / check
        { "bb", "GoBuild", "Build" },
        { "bg", "GoGenerate", "Go Generate" },
        { "bv", "GoVet", "Go Vet" },
        { "bl", "GoLint", "Lint (golangci-lint)" },
        { "bs", "GoVulnCheck", "Vulnerability Check" },
        -- test
        { "tt", "GoTest", "Test package" },
        { "tn", "GoTestFunc", "Test nearest function" },
        { "tf", "GoTestFile", "Test file" },
        { "tp", "GoTestPkg", "Test package (with deps)" },
        { "ts", "GoTestSubCase", "Test nearest sub-case" },
        { "tc", "GoCoverage -t", "Toggle coverage display" },
        { "tC", "GoCoverage", "Run coverage" },
        -- edit / generate
        { "ei", "GoIfErr", "Add if err != nil" },
        { "es", "GoFillStruct", "Fill struct" },
        { "ew", "GoFillSwitch", "Fill switch" },
        { "er", "GoGenReturn", "Generate return values" },
        { "ec", "GoCmt", "Add doc comment" },
        { "em", "GoImpl", "Implement interface" },
        { "et", "GoAddTag", "Add struct tags" },
        { "eT", "GoRmTag", "Remove struct tags" },
        { "ex", "GoClearTag", "Clear struct tags" },
        { "ep", "GoFixPlurals", "Fix plural params" },
        { "ea", "GoAddTest", "Generate test for function" },
        { "eA", "GoAddAllTest", "Generate tests for all functions" },
        { "eb", "GoAddExpTest", "Generate tests for exported functions" },
        -- debug
        { "dd", "GoDebug", "Debug" },
        { "dt", "GoDebug -t", "Debug tests" },
        { "dn", "GoDebug -n", "Debug nearest test" },
        { "dR", "GoDebug -R", "Restart debug" },
        { "ds", "GoDbgStop", "Stop debug" },
        -- module
        { "mt", "GoModTidy", "go mod tidy" },
        { "mv", "GoModVendor", "go mod vendor" },
        { "md", "GoModDnld", "go mod download" },
        { "mg", prompt("go get: ", "GoGet"), "go get package" },
        { "mi", prompt("Module path: ", "GoModInit"), "go mod init" },
        -- tools / settings
        { "si", "GoInstallBinaries", "Install Go tools" },
        { "su", "GoUpdateBinaries", "Update Go tools" },
        { "sh", "GoToggleInlay", "Toggle inlay hints" },
        { "sg", "GoGCDetails", "Toggle GC details" },
        { "so", "GoPkgOutline", "Package outline" },
        { "se", "GoEnv", "Load .env" },
      }

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_go_keymaps", { clear = true }),
        pattern = { "go", "gomod", "gowork" },
        callback = function(event)
          for _, item in ipairs(keymaps) do
            local rhs = type(item[2]) == "string" and "<cmd>" .. item[2] .. "<CR>" or item[2]
            vim.keymap.set("n", "<localleader>g" .. item[1], rhs, { buffer = event.buf, desc = item[3] })
          end
        end,
      })

      local dap = require("dap")

      dap.adapters.go = {
        type = "server",
        port = "${port}",
        executable = {
          command = "dlv",
          args = { "dap", "-l", "127.0.0.1:${port}" },
        },
      }

      -- gopls codelenses (run test, tidy, govulncheck, ...); auto-refreshed by Neovim
      Snacks.util.lsp.on({ name = "gopls" }, function(bufnr)
        vim.lsp.codelens.enable(true, { bufnr = bufnr })
      end)

      -- list_extend appends; tbl_extend would overwrite configurations.go[1]
      dap.configurations.go = vim.list_extend(dap.configurations.go or {}, {
        {
          type = "go",
          name = "Debug Main Package",
          request = "launch",
          program = "${workspaceFolder}",
          cwd = "${workspaceFolder}",
          dlvToolPath = vim.fn.exepath("dlv"),
          outputMode = "remote",
          dlvFlags = {
            "--log",
          },
        },
      })
    end,
  },

  -- which-key groups for the <localleader>g keymaps defined above
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        {
          mode = { "n" },
          { "<localleader>g", group = "Go", icon = { icon = "", color = "azure" } },
          { "<localleader>gb", group = "Build/check" },
          { "<localleader>gt", group = "Test" },
          { "<localleader>ge", group = "Edit/generate" },
          { "<localleader>gd", group = "Debug" },
          { "<localleader>gm", group = "Module" },
          { "<localleader>gs", group = "Tools/settings" },
        },
      },
    },
  },

  -- Treesitter parsers
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "go", "goctl", "gomod", "gosum", "gotmpl", "gowork" } },
  },

  -- Mason tools
  {
    "mason-org/mason.nvim",
    optional = true,
    opts = {
      ensure_installed = {
        "gopls", -- language server
        "goimports", -- formatter (conform)
        "gofumpt", -- formatter (conform)
        "delve", -- debugger
        "golangci-lint", -- linter (nvim-lint)
      },
    },
  },

  -- Formatters
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = { formatters_by_ft = { go = { "goimports", "gofumpt" } } },
  },

  -- Linter
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = { linters_by_ft = { go = { "golangcilint" } } },
  },

  -- Tests
  {
    "nvim-neotest/neotest",
    optional = true,
    dependencies = {
      "leoluz/nvim-dap-go", -- required by neotest-golang when dap_go_enabled = true
      {
        "fredrikaverpil/neotest-golang",
        version = "*", -- track releases
        build = function()
          vim.system({ "go", "install", "gotest.tools/gotestsum@latest" }):wait()
        end,
      },
    },
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      table.insert(
        opts.adapters,
        require("neotest-golang")({
          runner = "gotestsum",
          go_test_args = { "-v", "-race", "-count=1" },
          dap_go_enabled = true,
        })
      )
    end,
  },
}
