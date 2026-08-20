-- Local workarounds for codymikol/neotest-kotlin (v1 line: Treesitter
-- discovery + Gradle console output parsing).
--
-- Last known good: neotest-kotlin main, Gradle 9.4.0, Dec 2026.
-- Each patch is independent and reports (once) if it cannot apply, so an
-- upstream change shows up as a warning instead of silently doing nothing.
--
-- Usage: call require("<this module>").apply() from the neotest `config`
-- function, after the neotest-kotlin adapter has loaded.

local M = {}

local function warn(msg)
  vim.notify_once("neotest-kotlin patches: " .. msg, vim.log.levels.WARN)
end

-- Returns the name of the first missing function, or nil if all exist.
local function missing_function(module, names)
  for _, name in ipairs(names) do
    if type(module[name]) ~= "function" then
      return name
    end
  end
  return nil
end

function M.apply()
  local patches = {
    { name = "command", fn = M.patch_command },
    { name = "output_parser", fn = M.patch_output_parser },
    { name = "discovery", fn = M.patch_discovery },
  }

  -- One failing patch must not prevent the others from applying.
  for _, patch in ipairs(patches) do
    local ok, err = pcall(patch.fn)
    if not ok then
      warn(patch.name .. " patch failed: " .. tostring(err))
    end
  end
end

-- Workaround: neotest-kotlin does not pass the selected spec
-- to Gradle's native --tests filter.
--
-- This ensures Gradle executes only the selected test class.
-- Remove this patch if upstream adds native Gradle filtering.
function M.patch_command()
  local ok, command = pcall(require, "neotest-kotlin.command")

  if not ok then
    return warn("neotest-kotlin.command not found (is apply() called after the plugin loads?)")
  end

  if command._gradle_filter_patched then
    return
  end

  local missing = missing_function(command, { "build" })
  if missing then
    return warn("command." .. missing .. " is gone, command patch disabled")
  end

  command._gradle_filter_patched = true

  local original_build = command.build

  command.build = function(tests, specs, outfile)
    local cmd = original_build(tests, specs, outfile)

    -- Leave the command alone if we cannot filter safely, or if upstream
    -- already adds its own --tests filter.
    if type(cmd) ~= "string" or type(specs) ~= "string" or specs == "" then
      return cmd
    end

    if cmd:find("--tests", 1, true) then
      return cmd
    end

    local marker = " --console=plain"
    local position = cmd:find(marker, 1, true)

    if not position then
      return cmd
    end

    local filter = " --tests " .. vim.fn.shellescape(specs)

    return cmd:sub(1, position - 1) .. filter .. cmd:sub(position)
  end
end

-- Workaround: neotest-kotlin shows passing tests as failed (red cross)
-- Why: neotest-kotlin builds results by parsing Gradle's console output,
-- and it assumes two things that are no longer true for our setup
-- (Gradle 9.4.0):
--   1. Lines start with the fully qualified class name
--      ("com.x.MainTest > test() PASSED"), but Gradle now prints the
--      short name ("MainTest > test() PASSED"), so every line is ignored.
--   2. JUnit method names are kept as printed, "thirdTest()", while the
--      neotest tree IDs are "thirdTest". The IDs don't match, so results
--      never attach to the right test.
--
-- We patch the plugin's functions here instead of editing its files, so
-- the plugin can still be updated. Remove this block once upstream
-- (codymikol/neotest-kotlin) fixes it (issue #114).
function M.patch_output_parser()
  local ok, parser = pcall(require, "neotest-kotlin.output_parser")

  if not ok then
    return warn("neotest-kotlin.output_parser not found (is apply() called after the plugin loads?)")
  end

  if parser._patched then
    return
  end

  local missing = missing_function(parser, { "determine_all_classes", "parse_test_id" })
  if missing then
    return warn("output_parser." .. missing .. " is gone, output parser patch disabled")
  end

  parser._patched = true

  -- Register short class names.
  local original_classes = parser.determine_all_classes

  parser.determine_all_classes = function(path)
    local res = original_classes(path)

    if type(res) ~= "table" then
      return res
    end

    local extra = {}

    for fq, file in pairs(res) do
      local short = fq:match("([^.]+)$")

      if short and res[short] == nil then
        extra[short] = file
      end
    end

    return vim.tbl_extend("keep", res, extra)
  end

  -- Normalize JUnit method names.
  local original_id = parser.parse_test_id

  parser.parse_test_id = function(line, class_to_path)
    local id = original_id(line, class_to_path)

    if id then
      local head, method = id:match("^(.*)::([^:]-)%(%)$")

      if method then
        id = head .. "::" .. (method:find(" ") and ("`" .. method .. "`") or method)
      end
    end

    return id
  end
end

-- Workaround: neotest-kotlin (main) only discovers Kotest specs. JUnit 5 and
-- kotlin.test @Test methods are not in the tree, so results have nothing to
-- attach to (JUnit support lives on the unmerged feat/junit-support branch).
--
-- This wraps discover_positions: if the original finds no tests in a file,
-- fall back to a Treesitter query for @Test-annotated functions.
-- Remove this patch once upstream discovers @Test methods on main.
function M.patch_discovery()
  local ok, adapter = pcall(require, "neotest-kotlin")

  if not ok or type(adapter) ~= "table" then
    return warn("neotest-kotlin adapter not found (is apply() called after the plugin loads?)")
  end

  if adapter._discovery_patched then
    return
  end

  if type(adapter.discover_positions) ~= "function" then
    return warn("adapter.discover_positions is gone, discovery patch disabled")
  end

  local ok_lib, lib = pcall(require, "neotest.lib")
  if not ok_lib then
    return warn("neotest.lib not found, discovery patch disabled")
  end

  adapter._discovery_patched = true

  local original = adapter.discover_positions

  local function build_query(ident)
    return string.format(
      [[
      (function_declaration
        (modifiers
          (annotation
            [(user_type (type_identifier) @annotation)
             (constructor_invocation (user_type (type_identifier) @annotation))]))
        (%s) @test.name
        (#any-of? @annotation "Test" "ParameterizedTest" "RepeatedTest")) @test.definition
    ]],
      ident
    )
  end

  -- Match the ids produced by the output parser patch (no class segment,
  -- backticks only when the name contains a space).
  local function position_id(position)
    local name = position.name:gsub("`", "")
    if name:find(" ") then
      name = "`" .. name .. "`"
    end
    return position.path .. "::" .. name
  end

  local function has_tests(tree)
    if not tree then
      return false
    end
    for _, pos in tree:iter() do
      if pos.type == "test" then
        return true
      end
    end
    return false
  end

  -- Grammar versions differ: older ones use simple_identifier. Remember
  -- which variant compiled so later files don't retry the failing one.
  local working_ident

  adapter.discover_positions = function(path)
    local ok_orig, tree = pcall(original, path)
    if ok_orig and has_tests(tree) then
      return tree
    end

    local candidates = working_ident and { working_ident } or { "simple_identifier", "identifier" }

    for _, ident in ipairs(candidates) do
      local ok_junit, junit_tree = pcall(lib.treesitter.parse_positions, path, build_query(ident), {
        nested_tests = false,
        require_namespaces = false,
        position_id = position_id,
      })

      if ok_junit then
        working_ident = ident
        if has_tests(junit_tree) then
          return junit_tree
        end
      end
    end

    if ok_orig then
      return tree
    end
    error(tree, 0)
  end
end

return M
