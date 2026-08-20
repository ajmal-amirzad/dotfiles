local function find_root()
  return vim.fs.root(0, {
    "go.mod",
    "go.work",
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
    elseif char == "\\" and quote ~= "'" then
      escaped = true
      started = true
    elseif quote then
      if char == quote then
        quote = nil
      else
        table.insert(current, char)
      end
      started = true
    elseif char == "'" or char == '"' then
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
    return nil, "Argument list ends with an incomplete escape"
  end

  if quote then
    return nil, "Unclosed quote in additional arguments"
  end

  if started then
    table.insert(args, table.concat(current))
  end

  return args
end

local commands = {
  -- useful
  {
    name = "go run .",
    desc = "Run the current package",
    command = { "run", "." },
  },
  {
    name = "go run ",
    desc = "Run a current package",
    command = { "run" },
  },
  {
    name = "go install",
    desc = "Install a Go executable",
    command = { "install" },
  },
  {
    name = "go version",
    desc = "Show the installed Go version",
    command = { "version" },
  },
  {
    name = "go help",
    desc = "Show Go command help",
    command = { "help" },
  },
  {
    name = "go get",
    desc = "Add or update dependencies",
    command = { "get" },
  },
  {
    name = "go get package",
    desc = "Add a specific dependency",
    command = { "get" },
  },
  {
    name = "go get -u ./...",
    desc = "Update dependencies across all packages",
    command = { "get", "-u", "./..." },
  },
  {
    name = "go get -u=patch ./...",
    desc = "Apply available dependency patch updates",
    command = { "get", "-u=patch", "./..." },
  },
  {
    name = "go bug",
    desc = "Open the Go bug reporting page",
    command = { "bug" },
  },
  {
    name = "go fmt .",
    desc = "Format the current package",
    command = { "fmt", "." },
  },
  {
    name = "go fmt ./...",
    desc = "Format all project packages",
    command = { "fmt", "./..." },
  },
  {
    name = "go vet",
    desc = "Check the current package for suspicious code",
    command = { "vet" },
  },
  {
    name = "go vet ./...",
    desc = "Check all packages for suspicious code",
    command = { "vet", "./..." },
  },
  {
    name = "go fix",
    desc = "Apply available source code fixes",
    command = { "fix" },
  },
  {
    name = "go fix ./...",
    desc = "Apply source fixes across all packages",
    command = { "fix", "./..." },
  },
  {
    name = "go version -m",
    desc = "Inspect embedded binary build information",
    command = { "version", "-m" },
  },

  -- build commands
  {
    name = "go build",
    desc = "Build the current package",
    command = { "build" },
  },
  {
    name = "go build .",
    desc = "Build the current directory",
    command = { "build", "." },
  },
  {
    name = "go build ./...",
    desc = "Build all project packages",
    command = { "build", "./..." },
  },
  {
    name = "go build -o",
    desc = "Build with a custom output filename",
    command = { "build", "-o" },
  },
  {
    name = "go build -v",
    desc = "Show packages as they are compiled",
    command = { "build", "-v" },
  },
  {
    name = "go build -x",
    desc = "Show the build commands being executed",
    command = { "build", "-x" },
  },
  {
    name = "go build -n",
    desc = "Preview build commands without executing them",
    command = { "build", "-n" },
  },
  {
    name = "go build -a",
    desc = "Rebuild all packages, ignoring the build cache",
    command = { "build", "-a" },
  },
  {
    name = "go build -race",
    desc = "Enable the race detector",
    command = { "build", "-race" },
  },
  {
    name = "go build -gcflags",
    desc = "Pass additional flags to the Go compiler",
    command = { "build", "-gcflags" },
  },
  {
    name = "go build -ldflags",
    desc = "Pass additional flags to the Go linker",
    command = { "build", "-ldflags" },
  },
  {
    name = "go build -trimpath",
    desc = "Remove filesystem paths from the build output",
    command = { "build", "-trimpath" },
  },
  {
    name = "go build -buildvcs=false",
    desc = "Disable embedding version control information",
    command = { "build", "-buildvcs=false" },
  },
  {
    name = "GOOS=linux go build",
    desc = "Cross-compile for Linux",
    command = { "build" },
    env = { GOOS = "linux" },
  },
  {
    name = "GOOS=windows go build",
    desc = "Cross-compile for Windows",
    command = { "build" },
    env = { GOOS = "windows" },
  },
  {
    name = "GOOS=darwin go build",
    desc = "Cross-compile for macOS",
    command = { "build" },
    env = { GOOS = "darwin" },
  },
  {
    name = "GOARCH=amd64 go build",
    desc = "Cross-compile for x86-64",
    command = { "build" },
    env = { GOARCH = "amd64" },
  },
  {
    name = "GOARCH=arm64 go build",
    desc = "Cross-compile for ARM64",
    command = { "build" },
    env = { GOARCH = "arm64" },
  },
  {
    name = "CGO_ENABLED=0 go build",
    desc = "Build without CGO support",
    command = { "build" },
    env = { CGO_ENABLED = "0" },
  },

  -- test commands
  {
    name = "go test",
    desc = "Run tests in the current package",
    command = { "test" },
  },
  {
    name = "go test ./...",
    desc = "Run tests across all packages",
    command = { "test", "./..." },
  },
  {
    name = "go test -list",
    desc = "List tests in the current package",
    command = { "test", "-list", "." },
  },
  {
    name = "go test -list ./...",
    desc = "List tests across all packages",
    command = { "test", "-list", ".", "./..." },
  },
  {
    name = "go test -v",
    desc = "Show detailed test output",
    command = { "test", "-v" },
  },
  {
    name = "go test -run",
    desc = "Run tests matching a regular expression",
    command = { "test", "-run" },
  },
  {
    name = "go test -count=1",
    desc = "Run tests without using cached results",
    command = { "test", "-count=1" },
  },
  {
    name = "go test -race",
    desc = "Detect data races during tests",
    command = { "test", "-race" },
  },
  {
    name = "go test -short",
    desc = "Skip tests marked as long-running",
    command = { "test", "-short" },
  },
  {
    name = "go test -cover",
    desc = "Show test coverage percentage",
    command = { "test", "-cover" },
  },
  {
    name = "go test -coverprofile",
    desc = "Save coverage data to coverage.out",
    command = { "test", "-coverprofile=coverage.out" },
  },
  {
    name = "go test -covermode=atomic",
    desc = "Use atomic counters for coverage",
    command = { "test", "-covermode=atomic" },
  },
  {
    name = "go test -bench",
    desc = "Run benchmarks in the current package",
    command = { "test", "-bench=." },
  },
  {
    name = "go test -benchmem",
    desc = "Show memory allocation statistics for benchmarks",
    command = { "test", "-benchmem" },
  },
  {
    name = "go test -run=^$",
    desc = "Skip regular tests, useful for running benchmarks",
    command = { "test", "-run=^$" },
  },
  {
    name = "go test -shuffle=on",
    desc = "Randomize test execution order",
    command = { "test", "-shuffle=on" },
  },
  {
    name = "go test -failfast",
    desc = "Stop after the first test failure",
    command = { "test", "-failfast" },
  },
  {
    name = "go test -timeout",
    desc = "Set the maximum test execution time",
    command = { "test", "-timeout=30s" },
  },
  {
    name = "go test -json",
    desc = "Output test events in JSON format",
    command = { "test", "-json" },
  },
  {
    name = "go test -parallel",
    desc = "Limit parallel test execution",
    command = { "test", "-parallel=4" },
  },

  -- module commands
  {
    name = "go mod init",
    desc = "Initialize a new Go module",
    command = { "mod", "init" },
  },
  {
    name = "go mod tidy",
    desc = "Add missing and remove unused dependencies",
    command = { "mod", "tidy" },
  },
  {
    name = "go mod download",
    desc = "Download module dependencies",
    command = { "mod", "download" },
  },
  {
    name = "go mod verify",
    desc = "Verify downloaded module checksums",
    command = { "mod", "verify" },
  },
  {
    name = "go mod graph",
    desc = "Print the module dependency graph",
    command = { "mod", "graph" },
  },
  {
    name = "go mod why",
    desc = "Explain why a module is required",
    command = { "mod", "why" },
  },
  {
    name = "go mod edit",
    desc = "Modify the go.mod file",
    command = { "mod", "edit" },
  },
  {
    name = "go mod edit -json",
    desc = "Print go.mod configuration as JSON",
    command = { "mod", "edit", "-json" },
  },
  {
    name = "go mod vendor",
    desc = "Copy dependencies into the vendor directory",
    command = { "mod", "vendor" },
  },

  -- list commands
  {
    name = "go list",
    desc = "Show information about the current package",
    command = { "list" },
  },
  {
    name = "go list ./...",
    desc = "List all packages in the project",
    command = { "list", "./..." },
  },
  {
    name = "go list -f '{{.Name}}'",
    desc = "Print package names",
    command = { "list", "-f", "{{.Name}}" },
  },
  {
    name = "go list -f '{{.ImportPath}}' ./...",
    desc = "Print package import paths",
    command = { "list", "-f", "{{.ImportPath}}", "./..." },
  },
  {
    name = "go list -f '{{.Dir}}'",
    desc = "Print package source directories",
    command = { "list", "-f", "{{.Dir}}" },
  },
  {
    name = "go list -f '{{.GoFiles}}'",
    desc = "Print Go source files in each package",
    command = { "list", "-f", "{{.GoFiles}}" },
  },
  {
    name = "go list -f '{{.Imports}}'",
    desc = "Print direct package imports",
    command = { "list", "-f", "{{.Imports}}" },
  },
  {
    name = "go list -f '{{.Module.Path}}'",
    desc = "Print the module path",
    command = { "list", "-f", "{{.Module.Path}}" },
  },
  {
    name = "go list -f '{{.TestGoFiles}}'",
    desc = "Print internal test source files",
    command = { "list", "-f", "{{.TestGoFiles}}" },
  },
  {
    name = "go list -json",
    desc = "Print package information as JSON",
    command = { "list", "-json" },
  },
  {
    name = "go list -deps .",
    desc = "List dependencies of the current package",
    command = { "list", "-deps", "." },
  },
  {
    name = "go list -m all",
    desc = "List all modules in the build graph",
    command = { "list", "-m", "all" },
  },
  {
    name = "go list -m",
    desc = "Show the current module",
    command = { "list", "-m" },
  },
  {
    name = "go list -m -json all",
    desc = "Show module details as JSON",
    command = { "list", "-m", "-json", "all" },
  },
  {
    name = "go list -m -versions",
    desc = "List available versions of a module",
    command = { "list", "-m", "-versions" },
  },

  -- environment commands
  {
    name = "go env",
    desc = "Show all Go environment settings",
    command = { "env" },
  },
  {
    name = "go env GOPATH",
    desc = "Show the Go workspace directory",
    command = { "env", "GOPATH" },
  },
  {
    name = "go env GOROOT",
    desc = "Show the Go installation directory",
    command = { "env", "GOROOT" },
  },
  {
    name = "go env GOOS",
    desc = "Show the target operating system",
    command = { "env", "GOOS" },
  },
  {
    name = "go env GOARCH",
    desc = "Show the target architecture",
    command = { "env", "GOARCH" },
  },
  {
    name = "go env GOBIN",
    desc = "Show the executable installation directory",
    command = { "env", "GOBIN" },
  },
  {
    name = "go env GOMODCACHE",
    desc = "Show the downloaded module cache directory",
    command = { "env", "GOMODCACHE" },
  },
  {
    name = "go env GOPROXY",
    desc = "Show the configured module proxy",
    command = { "env", "GOPROXY" },
  },
  {
    name = "go env -w",
    desc = "Persist a Go environment setting",
    command = { "env", "-w" },
  },
  {
    name = "go env -u",
    desc = "Remove a persisted Go environment setting",
    command = { "env", "-u" },
  },
  {
    name = "go env -changed",
    desc = "Show environment settings changed from defaults",
    command = { "env", "-changed" },
  },

  -- generate commands
  {
    name = "go generate",
    desc = "Run generation directives in the current package",
    command = { "generate" },
  },
  {
    name = "go generate ./...",
    desc = "Run generation directives across all packages",
    command = { "generate", "./..." },
  },
  {
    name = "go generate -v ./...",
    desc = "Show generation directives as they run",
    command = { "generate", "-v", "./..." },
  },
  {
    name = "go generate -n ./...",
    desc = "Preview generation commands without executing them",
    command = { "generate", "-n", "./..." },
  },
  {
    name = "go generate -x ./...",
    desc = "Show generation commands as they execute",
    command = { "generate", "-x", "./..." },
  },

  -- documentation commands
  {
    name = "go doc",
    desc = "Show documentation for the current package",
    command = { "doc" },
  },
  {
    name = "go doc fmt",
    desc = "Show documentation for the fmt package",
    command = { "doc", "fmt" },
  },
  {
    name = "go doc fmt.Println",
    desc = "Show documentation for fmt.Println",
    command = { "doc", "fmt.Println" },
  },
  {
    name = "go doc net/http",
    desc = "Show documentation for the net/http package",
    command = { "doc", "net/http" },
  },
  {
    name = "go doc -all fmt",
    desc = "Show all documentation for the fmt package",
    command = { "doc", "-all", "fmt" },
  },
  {
    name = "go doc -src fmt.Println",
    desc = "Show the source code for fmt.Println",
    command = { "doc", "-src", "fmt.Println" },
  },
  {
    name = "go doc -short",
    desc = "Show brief package documentation",
    command = { "doc", "-short" },
  },

  -- workspace commands
  {
    name = "go work init",
    desc = "Create a new Go workspace",
    command = { "work", "init" },
  },
  {
    name = "go work use",
    desc = "Add module directories to the workspace",
    command = { "work", "use" },
  },
  {
    name = "go work use -r",
    desc = "Recursively add modules under the current directory",
    command = { "work", "use", "-r", "./" },
  },
  {
    name = "go work sync",
    desc = "Synchronize workspace dependencies with module files",
    command = { "work", "sync" },
  },
  {
    name = "go work edit",
    desc = "Modify the go.work file",
    command = { "work", "edit" },
  },
  {
    name = "go work edit -json",
    desc = "Print workspace configuration as JSON",
    command = { "work", "edit", "-json" },
  },
  {
    name = "go work vendor",
    desc = "Copy workspace dependencies into the vendor directory",
    command = { "work", "vendor" },
  },

  -- cleanup commands
  {
    name = "go clean",
    desc = "Remove temporary build files",
    command = { "clean" },
  },
  {
    name = "go clean -cache",
    desc = "Remove the Go build cache",
    command = { "clean", "-cache" },
  },
  {
    name = "go clean -testcache",
    desc = "Remove cached test results",
    command = { "clean", "-testcache" },
  },
  {
    name = "go clean -modcache",
    desc = "Remove the downloaded module cache for all projects",
    command = { "clean", "-modcache" },
  },
  {
    name = "go clean -fuzzcache",
    desc = "Remove cached fuzzing data",
    command = { "clean", "-fuzzcache" },
  },
  {
    name = "go clean -i",
    desc = "Remove installed packages (legacy GOPATH mode)",
    command = { "clean", "-i" },
  },
  {
    name = "go clean -r",
    desc = "Clean dependencies recursively (legacy GOPATH mode)",
    command = { "clean", "-r" },
  },

  -- toolchain commands
  {
    name = "go tool",
    desc = "List available Go toolchain utilities",
    command = { "tool" },
  },
  {
    name = "go tool pprof",
    desc = "Analyze CPU and memory profiling data",
    command = { "tool", "pprof" },
  },
  {
    name = "go tool trace",
    desc = "Analyze Go execution traces",
    command = { "tool", "trace" },
  },
  {
    name = "go tool cover",
    desc = "Analyze code coverage profiles",
    command = { "tool", "cover" },
  },
  {
    name = "go tool compile",
    desc = "Invoke the low-level Go compiler",
    command = { "tool", "compile" },
  },
  {
    name = "go tool link",
    desc = "Invoke the low-level Go linker",
    command = { "tool", "link" },
  },
  {
    name = "go tool vet",
    desc = "Run the low-level Go vet tool",
    command = { "tool", "vet" },
  },
  {
    name = "go tool nm",
    desc = "List symbols in a compiled binary",
    command = { "tool", "nm" },
  },
  {
    name = "go tool objdump",
    desc = "Disassemble functions in a compiled binary",
    command = { "tool", "objdump" },
  },
  {
    name = "go tool addr2line",
    desc = "Resolve binary addresses to source locations",
    command = { "tool", "addr2line" },
  },
  {
    name = "go tool cgo",
    desc = "Generate Go and C interoperability code",
    command = { "tool", "cgo" },
  },
  {
    name = "go tool fix",
    desc = "Apply source code fixes using the fix tool",
    command = { "tool", "fix" },
  },

  -- telemetry commands
  {
    name = "go telemetry",
    desc = "Show Go telemetry help and status",
    command = { "telemetry" },
  },
  {
    name = "go telemetry on",
    desc = "Enable telemetry collection and uploading",
    command = { "telemetry", "on" },
  },
  {
    name = "go telemetry off",
    desc = "Disable telemetry collection and uploading",
    command = { "telemetry", "off" },
  },
  {
    name = "go telemetry local",
    desc = "Collect telemetry locally without uploading",
    command = { "telemetry", "local" },
  },
}

return {
  name = "Go",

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
      return
    end

    local templates = {}

    for _, command in ipairs(commands) do
      -- Capture the current command for this builder closure.
      local item = command

      table.insert(templates, {
        name = string.format("%-38s %s", "Go: " .. item.name, item.desc),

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
            cmd = { "go" },
            args = args,
            cwd = root,
            env = item.env and vim.deepcopy(item.env) or nil,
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
