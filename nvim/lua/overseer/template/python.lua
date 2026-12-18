local function find_root()
  return vim.fs.root(0, {
    "pyproject.toml",
    "requirements.txt",
    "requirements-dev.txt",
    "Pipfile",
    "Pipfile.lock",
    "poetry.lock",
    "uv.lock",
    "setup.py",
    "setup.cfg",
    "tox.ini",
    ".python-version",
    "pytest.ini",
    ".venv",
    "venv",
  })
end

local function parse_args(input)
  local args = {}
  local current = {}
  local quote = nil
  local escaped = false
  local started = false

  for i = 1, #input do
    local char = input:sub(i, i)

    if escaped then
      table.insert(current, char)
      escaped = false
      started = true
    elseif char == "\\" then
      escaped = true
      started = true
    elseif quote then
      if char == quote then
        quote = nil
      else
        table.insert(current, char)
      end
      started = true
    elseif char == '"' or char == "'" then
      quote = char
      started = true
    elseif char:match("%s") then
      if started then
        table.insert(args, table.concat(current))
        current = {}
        started = false
      end
    else
      table.insert(current, char)
      started = true
    end
  end

  if escaped then
    table.insert(current, "\\")
  end

  if quote then
    return nil, "Unclosed quote in additional arguments"
  end

  if started then
    table.insert(args, table.concat(current))
  end

  return args
end

-- Resolved when a task runs: $PYTHON, else the project's .venv/venv interpreter, else `python`
-- (e.g. an activated venv), else `python3` (macOS/Homebrew only ships `python3`).
-- Pass use_venv = false for commands that create or rebuild the venv itself.
local function python(root, use_venv)
  if vim.env.PYTHON then
    return vim.env.PYTHON
  end
  if use_venv ~= false and root then
    for _, dir in ipairs({ ".venv", "venv" }) do
      local exe = root .. "/" .. dir .. "/bin/python"
      if vim.fn.executable(exe) == 1 then
        return exe
      end
    end
  end
  return vim.fn.executable("python") == 1 and "python" or "python3"
end

local commands = {
  -- python execution
  {
    name = "run",
    desc = "Run a Python script",
    command = {},
  },
  {
    name = "run module",
    desc = "Run a Python module using the -m option",
    command = { "-m" },
  },
  {
    name = "interactive",
    desc = "Start an interactive Python interpreter",
    command = { "-i" },
  },
  {
    name = "version",
    desc = "Display the Python interpreter version",
    command = { "--version" },
  },

  -- virtual environments: Python venv
  {
    name = "venv create",
    desc = "Create a virtual environment in .venv",
    command = { "-m", "venv", ".venv" },
  },
  {
    name = "venv create custom",
    desc = "Create a virtual environment at a custom path",
    command = { "-m", "venv" },
  },
  {
    name = "venv system packages",
    desc = "Create a venv with access to system site packages",
    command = { "-m", "venv", "--system-site-packages", ".venv" },
  },
  {
    name = "venv without pip",
    desc = "Create a venv without bootstrapping pip",
    command = { "-m", "venv", "--without-pip", ".venv" },
  },
  {
    name = "venv upgrade",
    desc = "Upgrade an existing virtual environment to this Python",
    command = { "-m", "venv", "--upgrade", ".venv" },
  },
  {
    name = "venv upgrade dependencies",
    desc = "Upgrade pip and other core dependencies in a venv",
    command = { "-m", "venv", "--upgrade-deps", ".venv" },
  },
  {
    name = "venv clear",
    desc = "Clear an existing virtual environment before recreating it",
    command = { "-m", "venv", "--clear", ".venv" },
  },

  -- virtual environments: uv
  {
    name = "uv venv",
    desc = "Create a virtual environment using uv",
    executable = "uv",
    command = { "venv" },
  },
  {
    name = "uv venv create",
    desc = "Create a .venv environment using uv",
    executable = "uv",
    command = { "venv", ".venv" },
  },
  {
    name = "uv venv python",
    desc = "Create a venv using a specified Python version",
    executable = "uv",
    command = { "venv", "--python" },
  },
  {
    name = "uv venv system packages",
    desc = "Create a uv venv with system site packages",
    executable = "uv",
    command = { "venv", "--system-site-packages", ".venv" },
  },
  {
    name = "uv venv seed",
    desc = "Create a venv and install seed packages such as pip",
    executable = "uv",
    command = { "venv", "--seed", ".venv" },
  },
  {
    name = "uv python list",
    desc = "List Python installations discovered by uv",
    executable = "uv",
    command = { "python", "list" },
  },
  {
    name = "uv python install",
    desc = "Install a Python version managed by uv",
    executable = "uv",
    command = { "python", "install" },
  },
  {
    name = "uv python pin",
    desc = "Pin the project's Python version",
    executable = "uv",
    command = { "python", "pin" },
  },

  -- uv project management
  {
    name = "uv init",
    desc = "Initialize a new Python project",
    executable = "uv",
    command = { "init" },
  },
  {
    name = "uv init package",
    desc = "Initialize a packaged Python project",
    executable = "uv",
    command = { "init", "--package" },
  },
  {
    name = "uv init library",
    desc = "Initialize a Python library project",
    executable = "uv",
    command = { "init", "--lib" },
  },
  {
    name = "uv lock",
    desc = "Resolve dependencies and update uv.lock",
    executable = "uv",
    command = { "lock" },
  },
  {
    name = "uv lock check",
    desc = "Check whether the lockfile is up to date",
    executable = "uv",
    command = { "lock", "--check" },
  },
  {
    name = "uv sync",
    desc = "Synchronize the project environment with its lockfile",
    executable = "uv",
    command = { "sync" },
  },
  {
    name = "uv sync frozen",
    desc = "Synchronize without updating the lockfile",
    executable = "uv",
    command = { "sync", "--frozen" },
  },
  {
    name = "uv sync locked",
    desc = "Synchronize while requiring an up-to-date lockfile",
    executable = "uv",
    command = { "sync", "--locked" },
  },

  -- uv dependencies
  {
    name = "uv add",
    desc = "Add a dependency to the project",
    executable = "uv",
    command = { "add" },
  },
  {
    name = "uv add dev",
    desc = "Add a development dependency",
    executable = "uv",
    command = { "add", "--dev" },
  },
  {
    name = "uv add optional",
    desc = "Add an optional dependency",
    executable = "uv",
    command = { "add", "--optional" },
  },
  {
    name = "uv remove",
    desc = "Remove a project dependency",
    executable = "uv",
    command = { "remove" },
  },
  {
    name = "uv remove dev",
    desc = "Remove a development dependency",
    executable = "uv",
    command = { "remove", "--dev" },
  },
  {
    name = "uv export",
    desc = "Export the lockfile to another dependency format",
    executable = "uv",
    command = { "export" },
  },
  {
    name = "uv tree",
    desc = "Display the project's dependency tree",
    executable = "uv",
    command = { "tree" },
  },
  {
    name = "uv tree invert",
    desc = "Display dependencies that depend on a package",
    executable = "uv",
    command = { "tree", "--invert" },
  },

  -- uv execution
  {
    name = "uv run",
    desc = "Run a command inside the project environment",
    executable = "uv",
    command = { "run" },
  },
  {
    name = "uv run script",
    desc = "Run a Python script inside the project environment",
    executable = "uv",
    command = { "run", "python", "script.py" },
  },
  {
    name = "uv run module",
    desc = "Run a Python module inside the project environment",
    executable = "uv",
    command = { "run", "python", "-m", "module_name" },
  },
  {
    name = "uv run pytest",
    desc = "Run pytest inside the project environment",
    executable = "uv",
    command = { "run", "pytest" },
  },
  {
    name = "uv run ruff",
    desc = "Run Ruff inside the project environment",
    executable = "uv",
    command = { "run", "ruff", "check", "." },
  },

  -- uv pip interface
  {
    name = "uv pip install",
    desc = "Install packages into a Python environment",
    executable = "uv",
    command = { "pip", "install" },
  },
  {
    name = "uv pip uninstall",
    desc = "Uninstall packages from a Python environment",
    executable = "uv",
    command = { "pip", "uninstall" },
  },
  {
    name = "uv pip list",
    desc = "List installed packages",
    executable = "uv",
    command = { "pip", "list" },
  },
  {
    name = "uv pip freeze",
    desc = "Export installed packages in requirements format",
    executable = "uv",
    command = { "pip", "freeze" },
  },
  {
    name = "uv pip compile",
    desc = "Compile dependency requirements into a locked file",
    executable = "uv",
    command = { "pip", "compile" },
  },
  {
    name = "uv pip sync",
    desc = "Synchronize an environment with a requirements file",
    executable = "uv",
    command = { "pip", "sync" },
  },
  {
    name = "uv pip check",
    desc = "Check installed packages for dependency conflicts",
    executable = "uv",
    command = { "pip", "check" },
  },

  -- uv tools
  {
    name = "uv tool install",
    desc = "Install a standalone Python CLI tool",
    executable = "uv",
    command = { "tool", "install" },
  },
  {
    name = "uv tool uninstall",
    desc = "Uninstall a standalone Python CLI tool",
    executable = "uv",
    command = { "tool", "uninstall" },
  },
  {
    name = "uv tool list",
    desc = "List installed standalone CLI tools",
    executable = "uv",
    command = { "tool", "list" },
  },
  {
    name = "uv tool upgrade",
    desc = "Upgrade installed standalone CLI tools",
    executable = "uv",
    command = { "tool", "upgrade" },
  },
  {
    name = "uv cache clean",
    desc = "Remove cached data",
    executable = "uv",
    command = { "cache", "clean" },
  },

  -- pip
  {
    name = "pip install",
    desc = "Install packages using pip",
    command = { "-m", "pip", "install" },
  },
  {
    name = "pip uninstall",
    desc = "Uninstall packages using pip",
    command = { "-m", "pip", "uninstall" },
  },
  {
    name = "pip list",
    desc = "List installed Python packages",
    command = { "-m", "pip", "list" },
  },
  {
    name = "pip freeze",
    desc = "Export installed packages in requirements format",
    command = { "-m", "pip", "freeze" },
  },
  {
    name = "pip show",
    desc = "Display information about an installed package",
    command = { "-m", "pip", "show" },
  },
  {
    name = "pip check",
    desc = "Check installed packages for dependency conflicts",
    command = { "-m", "pip", "check" },
  },

  -- testing
  {
    name = "pytest",
    desc = "Run tests using pytest",
    command = { "-m", "pytest" },
  },
  {
    name = "pytest verbose",
    desc = "Run pytest with verbose test names",
    command = { "-m", "pytest", "-v" },
  },
  {
    name = "pytest coverage",
    desc = "Run pytest with coverage reporting",
    command = { "-m", "pytest", "--cov" },
  },
  {
    name = "unittest",
    desc = "Discover and run tests using unittest",
    command = { "-m", "unittest", "discover" },
  },

  -- code quality
  {
    name = "ruff check",
    desc = "Check Python code for linting issues",
    command = { "-m", "ruff", "check", "." },
  },
  {
    name = "ruff fix",
    desc = "Automatically fix supported Ruff linting issues",
    command = { "-m", "ruff", "check", "--fix", "." },
  },
  {
    name = "ruff format",
    desc = "Format Python source code using Ruff",
    command = { "-m", "ruff", "format", "." },
  },
  {
    name = "mypy",
    desc = "Check Python type annotations using mypy",
    command = { "-m", "mypy", "." },
  },
  {
    name = "compile",
    desc = "Compile Python files to check for syntax errors",
    command = { "-m", "compileall", "." },
  },

  -- build and distribution
  {
    name = "build",
    desc = "Build source and wheel distributions",
    command = { "-m", "build" },
  },
  {
    name = "install editable",
    desc = "Install the current project in editable mode",
    command = { "-m", "pip", "install", "-e", "." },
  },

  -- debugging and profiling
  {
    name = "pdb",
    desc = "Run a Python script under the debugger",
    command = { "-m", "pdb", "script.py" },
  },
  {
    name = "profile",
    desc = "Profile script execution using cProfile",
    command = { "-m", "cProfile", "-s", "cumulative", "script.py" },
  },

  -- diagnostics
  {
    name = "site",
    desc = "Display Python installation and site-package paths",
    command = { "-m", "site" },
  },
  {
    name = "sys.path",
    desc = "Display Python module search paths",
    command = {
      "-c",
      "import sys; print('\\n'.join(sys.path))",
    },
  },
  {
    name = "http server",
    desc = "Start a local HTTP server on port 8000",
    command = { "-m", "http.server", "8000" },
  },
}

return {
  name = "Python",

  condition = {
    callback = function()
      if vim.bo.filetype == "lazy" then
        return false
      end

      if vim.bo.buftype ~= "" then
        return false
      end

      return find_root() ~= nil
    end,
  },

  cache_key = function()
    return find_root()
  end,

  generator = function(_, callback)
    local root = find_root()

    if not root then
      callback({})
    end

    local templates = {}

    for _, command in ipairs(commands) do
      local item = command

      table.insert(templates, {
        name = string.format("%-38s %s", "Python: " .. item.name, item.desc),
        -- short name so keymaps can run it: overseer.run_task({ name = "Python: uv sync" })
        aliases = { "Python: " .. item.name },

        builder = function()
          local extra = vim.fn.input({
            prompt = "Additional args: ",
            default = "",
          })

          local extra_args, err = parse_args(extra)

          if not extra_args then
            vim.notify(err, vim.log.levels.ERROR)
            return nil
          end

          local args = vim.deepcopy(item.command)
          vim.list_extend(args, extra_args)

          return {
            -- uv entries set executable = "uv"; `-m venv` commands use the base Python, not the venv
            cmd = { item.executable or python(root, item.command[2] ~= "venv") },
            args = args,
            cwd = root,
            components = {
              "default",
              "open_output",
            },
          }
        end,
      })
    end

    callback(templates)
  end,
}
