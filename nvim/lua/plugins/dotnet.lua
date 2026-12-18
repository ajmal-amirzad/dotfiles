-- .NET (C#/F#) — everything .NET-specific lives in this file:
-- easy-dotnet (build/run/debug/test/nuget/EF), formatter, Mason tools,
-- treesitter parser, neotest adapter and which-key groups.
-- LazyVim merges these specs with the ones in the shared plugin files.
return {
  {
    "GustavEikaas/easy-dotnet.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "folke/snacks.nvim",
      "mfussenegger/nvim-dap",
    },
    -- Lazy-load: only load when opening a .NET source/solution file or running :Dotnet.
    -- "xml" is deliberately NOT in this list: Neovim gives .csproj/.props files the "xml"
    -- filetype, but so does pom.xml, so adding it would load this plugin in Java projects.
    -- To use it from a .csproj alone, run :Dotnet (or open any .cs file) first.
    ft = { "cs", "fsharp", "vb", "razor", "solution" },
    cmd = "Dotnet",
    config = function()
      local dotnet = require("easy-dotnet")

      dotnet.setup({
        -- Terminal used for dotnet build/run commands
        managed_terminal = {
          auto_hide = false,
          auto_hide_delay = 1000,
        },
        -- Roslyn C# language server
        lsp = {
          restart_roslyn_on_branch_change = true,
        },
        -- Debugger
        debugger = {
          engine = "dncdbg",
        },
        -- Test runner
        test_runner = {
          neotest_integration = true,
          viewmode = "float",
          mappings = {
            run_test_from_buffer = { lhs = "<localleader>.ar", desc = "run test from buffer" },
            run_all_tests_from_buffer = { lhs = "<localleader>.at", desc = "Run all tests in file" },
            get_build_errors = { lhs = "<localleader>.ae", desc = "get build errors" },
            peek_stack_trace_from_buffer = { lhs = "<localleader>.ap", desc = "peek stack trace from buffer" },
            debug_test_from_buffer = { lhs = "<localleader>.ad", desc = "debug test from buffer" },
            debug_test = { lhs = "<localleader>.ad", desc = "debug test" },
            go_to_file = { lhs = "<localleader>.ag", desc = "go to file" },
            run_all = { lhs = "<localleader>.aR", desc = "run all tests" },
            run = { lhs = "<localleader>.ar", desc = "run test" },
            peek_stacktrace = { lhs = "<localleader>.ap", desc = "peek stacktrace of failed test" },
            refresh_testrunner = { lhs = "<localleader>.ay", desc = "refresh testrunner" },
            cancel = { lhs = "<localleader>.ax", desc = "cancel in-flight operation" },
            next_failure = { lhs = "<localleader>.an", desc = "jump to next failing test" },
            prev_failure = { lhs = "<localleader>.aN", desc = "jump to previous failing test" },
          },
        },
      })

      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "cs" },
        callback = function(ev)
          -- keymap helpers
          local prefix = "<localleader>."

          local function map(key, action, desc)
            vim.keymap.set("n", prefix .. key, action, {
              buffer = ev.buf, -- only in .NET buffers, not every buffer
              desc = desc,
              silent = true,
            })
          end

          local function command(key, cmd, desc)
            map(key, function()
              vim.cmd("Dotnet " .. cmd)
            end, desc)
          end

          local function prompt(key, title, callback, desc)
            map(key, function()
              vim.ui.input({ prompt = title }, function(value)
                if value and value ~= "" then
                  callback(value)
                end
              end)
            end, desc)
          end

          map("x", dotnet.stop, "Stop running process")

          -- project / solution
          map("su", dotnet.secrets, "Manage user secrets")
          map("sn", dotnet.new, "New project")
          map("sa", dotnet.solution_add, "Add project to solution")
          map("sr", dotnet.reset, "Reset (delete cache)")
          map("sR", dotnet.solution_remove, "Remove project from solution")
          map("sc", dotnet.clean, "Clean project")

          prompt("sf", "New file path: ", function(path)
            dotnet.createfile(path)
          end, "Create file from template")

          prompt("ss", "Solution path: ", function(path)
            dotnet.solution_select(path)
          end, "Select solution")

          -- build
          map("bb", dotnet.build, "Build project")
          map("bB", dotnet.build_quickfix, "Build with quickfix")
          map("bs", dotnet.build_solution, "Build solution")
          map("bS", dotnet.build_solution_quickfix, "Build solution with quickfix")
          map("bd", dotnet.build_default, "Build default project")
          map("bD", dotnet.build_default_quickfix, "Build default with quickfix")

          -- run / watch
          map("rr", dotnet.run, "Run project")
          map("rR", dotnet.run_profile, "Run with launch profile")
          map("rd", dotnet.run_default, "Run default project")
          map("rD", dotnet.run_profile_default, "Run default with profile")
          map("rw", dotnet.watch, "Watch project")
          map("rW", dotnet.watch_default, "Watch default project")

          -- debug
          map("dd", dotnet.debug, "Debug project")
          map("dD", dotnet.debug_default, "Debug default project")
          map("dp", dotnet.debug_profile, "Debug with launch profile")
          map("dP", dotnet.debug_profile_default, "Debug default with profile")
          map("da", dotnet.debug_attach, "Attach debugger")

          -- test
          map("tt", dotnet.test, "Run tests")
          map("ts", dotnet.test_solution, "Run solution tests")
          map("td", dotnet.test_default, "Run default project tests")
          map("tr", dotnet.testrunner, "Toggle test runner")
          command("tc", "test run-settings set", "Configure test runsettings")

          -- nuget / packages
          map("pa", dotnet.add_package, "Add NuGet package")
          map("px", dotnet.remove_package, "Remove NuGet package")
          map("pu", dotnet.outdated, "Check outdated packages")
          map("pk", dotnet.pack, "Pack project")
          map("pp", dotnet.push, "Push package")
          map("pg", dotnet.restore, "Restore packages")
          command("pr", "add package prerelease", "Add prerelease package")

          -- entity framework
          map("ex", dotnet.ef_migrations_remove, "Remove last migration")
          map("el", dotnet.ef_migrations_list, "List migrations")
          map("eu", dotnet.ef_database_update, "Update database")
          map("eU", dotnet.ef_database_update_pick, "Update to selected migration")
          map("ed", dotnet.ef_database_drop, "Drop database")

          prompt("ea", "Migration name: ", function(name)
            dotnet.ef_migrations_add(name)
          end, "Add migration")

          -- diagnostics
          map("wd", dotnet.diagnostic, "Workspace diagnostics")
          command("we", "diagnostic errors", "Show workspace errors")
          command("ww", "diagnostic warnings", "Show workspace warnings")

          -- lsp
          command("lf", "lsp fixusings", "Fix C# usings")
          command("lr", "lsp restart", "Restart C# LSP")
          command("ls", "lsp stop", "Stop C# LSP")
          command("lS", "lsp start", "Start C# LSP")

          -- terminal
          command("vt", "terminal toggle", "Toggle .NET terminal")
          command("vs", "terminal show", "Show .NET terminal")
          command("vh", "terminal hide", "Hide .NET terminal")

          -- server management
          command("Sx", "_server reset", "Reset server")
          command("Ss", "_server stop", "Stop server")
          command("Su", "_server update", "Update server")
          command("Sr", "_server restart", "Restart server")
          command("SR", "_server start", "Start server")
          command("Sl", "_server logdump", "Dump logdump")
          command("SL", "_server logdump stdout", "Dump logdump stdout")
          command("Sb", "_server logdump buildserver", "Dump logdump buildserver")

          vim.keymap.set("n", "<localleader>.Sg", function()
            local items = {
              { text = "off" },
              { text = "error" },
              { text = "warning" },
              { text = "information" },
              { text = "verbose" },
            }

            Snacks.picker.pick({
              title = "Set log level",
              items = items,
              format = "text",
              layout = {
                hidden = {
                  "preview",
                },
                layout = {
                  width = 0.45,
                  min_width = 45,
                  max_width = 45,
                  height = 0.15,
                  min_height = 15,
                  max_height = 20,
                  position = "float",
                },
              },
              confirm = function(picker, item)
                picker:close()

                if not item then
                  return
                end

                vim.cmd("Dotnet _server loglevel " .. item.text)
              end,
            })
          end, { buffer = ev.buf, desc = "Set loglevel" })
        end,
      })
    end,
  },

  -- Treesitter parser
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "c_sharp" } },
  },

  -- Formatter
  {
    "mason-org/mason.nvim",
    optional = true,
    opts = { ensure_installed = { "csharpier" } },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = { formatters_by_ft = { cs = { "csharpier" } } },
  },

  -- Tests: easy-dotnet's neotest adapter (requiring it lazy-loads easy-dotnet)
  {
    "nvim-neotest/neotest",
    optional = true,
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      table.insert(opts.adapters, require("easy-dotnet.neotest"))
    end,
  },

  -- which-key groups for the <localleader>. keymaps defined above
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        {
          mode = { "n", "x" },
          { "<localleader>.", group = ".NET", icon = { icon = "", color = "azure" } },
          { "<localleader>.a", group = "Testrunner" },
          { "<localleader>.b", group = "Build" },
          { "<localleader>.d", group = "Debug" },
          { "<localleader>.e", group = "Entity framework" },
          { "<localleader>.l", group = "LSP" },
          { "<localleader>.p", group = "Nuget/package" },
          { "<localleader>.r", group = "Run/watch" },
          { "<localleader>.s", group = "Solution/project" },
          { "<localleader>.S", group = "Server" },
          { "<localleader>.t", group = "Test" },
          { "<localleader>.v", group = "Terminal" },
          { "<localleader>.w", group = "Diagnostics" },
        },
      },
    },
  },
}
