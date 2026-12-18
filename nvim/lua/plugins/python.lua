local function task(name)
  return function()
    require("overseer").run_task({ name = "Python: " .. name })
  end
end

-- $PYTHON, else the nearest .venv/venv above `file`, else `python`, else `python3`.
-- Returns the interpreter and the venv's project root (nil when no venv was found).
local function resolve_python(file)
  if vim.env.PYTHON then
    return vim.env.PYTHON
  end
  local root = vim.fs.root(file, { ".venv", "venv" })
  if root then
    for _, dir in ipairs({ ".venv", "venv" }) do
      local exe = root .. "/" .. dir .. "/bin/python"
      if vim.fn.executable(exe) == 1 then
        return exe, root
      end
    end
  end
  return vim.fn.executable("python") == 1 and "python" or "python3"
end

-- run the current file, optionally under a module (e.g. pdb, cProfile)
local function run_file(module_args)
  return function()
    local file = vim.api.nvim_buf_get_name(0)
    local args = vim.list_extend(vim.deepcopy(module_args or {}), { file })
    local exe, root = resolve_python(file)
    require("overseer")
      .new_task({
        name = "python " .. table.concat(args, " "):gsub(vim.pesc(file), vim.fn.fnamemodify(file, ":t")),
        cmd = { exe },
        args = args,
        cwd = root, -- project root when a venv was found, else Neovim's cwd as before
        components = { "default", "open_output" },
      })
      :start()
  end
end

local function dap_python(fn)
  return function()
    require("dap-python")[fn]()
  end
end

local keymaps = {
  -- run
  { "r", run_file(), "Run current file" },
  { "R", task("run module"), "Run module (-m)" },
  { "i", task("interactive"), "Interactive interpreter" },
  -- virtual env
  { "vs", "<cmd>VenvSelect<CR>", "Select venv" },
  { "vc", task("venv create"), "Create .venv" },
  { "vu", task("uv venv"), "Create venv (uv)" },
  { "vx", task("venv clear"), "Recreate .venv (clear)" },
  -- test
  { "tt", task("pytest"), "pytest" },
  { "tv", task("pytest verbose"), "pytest verbose" },
  { "tc", task("pytest coverage"), "pytest coverage" },
  { "tu", task("unittest"), "unittest discover" },
  -- debug
  { "dm", dap_python("test_method"), "Debug test method" },
  { "dc", dap_python("test_class"), "Debug test class" },
  { "dp", run_file({ "-m", "pdb" }), "Run current file with pdb" },
  -- lint / format
  { "lc", task("ruff check"), "ruff check" },
  { "lf", task("ruff fix"), "ruff fix" },
  { "lF", task("ruff format"), "ruff format" },
  { "lm", task("mypy"), "mypy" },
  -- uv
  { "us", task("uv sync"), "uv sync" },
  { "ul", task("uv lock"), "uv lock" },
  { "ua", task("uv add"), "uv add" },
  { "uA", task("uv add dev"), "uv add --dev" },
  { "ux", task("uv remove"), "uv remove" },
  { "ur", task("uv run"), "uv run" },
  { "ut", task("uv tree"), "uv tree" },
  { "ui", task("uv init"), "uv init" },
  -- pip
  { "pi", task("pip install"), "pip install" },
  { "px", task("pip uninstall"), "pip uninstall" },
  { "pl", task("pip list"), "pip list" },
  { "pf", task("pip freeze"), "pip freeze" },
  { "ps", task("pip show"), "pip show" },
  { "pc", task("pip check"), "pip check" },
  -- build
  { "bb", task("build"), "Build package" },
  { "be", task("install editable"), "Install editable (-e .)" },
  { "bc", task("compile"), "Byte-compile" },
  -- tools
  { "sv", task("version"), "Python version" },
  { "sp", task("sys.path"), "Show sys.path" },
  { "sP", run_file({ "-m", "cProfile", "-s", "cumulative" }), "Profile current file (cProfile)" },
  { "sh", task("http server"), "HTTP server :8000" },
}

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_python_keymaps", { clear = true }),
  pattern = "python",
  callback = function(event)
    for _, item in ipairs(keymaps) do
      vim.keymap.set("n", "<localleader>y" .. item[1], item[2], { buffer = event.buf, desc = item[3] })
    end
  end,
})

return {
  -- basedpyright settings; Ruff LSP off because nvim-lint runs Ruff
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers = opts.servers or {}

      opts.servers.basedpyright = {
        settings = {
          basedpyright = {
            analysis = {
              typeCheckingMode = "standard",
              autoImportCompletions = true,
              diagnosticMode = "workspace",
            },
          },
        },
      }
      -- nvim-lint owns Ruff diagnostics
      opts.servers.ruff = opts.servers.ruff or {}
      opts.servers.ruff.enabled = false
    end,
  },

  -- Treesitter parsers
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "python", "requirements" } },
  },

  -- Mason tools
  {
    "mason-org/mason.nvim",
    optional = true,
    opts = {
      ensure_installed = {
        "basedpyright", -- language server
        "ruff", -- linter + formatter
        "debugpy", -- debugger
      },
    },
  },

  -- Formatters
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        python = {
          "ruff_fix",
          "ruff_organize_imports",
          "ruff_format",
        },
      },
    },
  },

  -- Linter
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = { linters_by_ft = { python = { "ruff" } } },
  },

  -- Tests
  {
    "nvim-neotest/neotest",
    optional = true,
    dependencies = { "nvim-neotest/neotest-python" },
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      table.insert(
        opts.adapters,
        require("neotest-python")({
          runner = "pytest",
          args = {
            "-ra",
            "--tb=short",
          },
          dap = {
            justMyCode = false,
          },
        })
      )
    end,
  },

  -- which-key groups for the <localleader>y keymaps above
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        {
          mode = { "n" },
          { "<localleader>y", group = "Python", icon = { icon = "", color = "yellow" } },
          { "<localleader>yv", group = "Venv" },
          { "<localleader>yt", group = "Test" },
          { "<localleader>yd", group = "Debug" },
          { "<localleader>yl", group = "Lint/format" },
          { "<localleader>yu", group = "uv" },
          { "<localleader>yp", group = "pip" },
          { "<localleader>yb", group = "Build" },
          { "<localleader>ys", group = "Tools" },
        },
      },
    },
  },
}
