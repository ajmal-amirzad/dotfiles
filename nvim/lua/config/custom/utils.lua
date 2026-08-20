local M = {}

function M.resize_window(percent, orientation)
  if orientation == "vertical" then
    vim.cmd("vertical resize " .. math.floor(vim.o.columns * percent))
  else
    vim.cmd("resize " .. math.floor(vim.o.lines * percent))
  end
end

function M.delete_keybinding(buf, ...)
  local modes = { "n", "i", "v", "x", "s", "o", "t", "c" }

  for _, key in ipairs({ ... }) do
    for _, mode in ipairs(modes) do
      if buf then
        pcall(vim.keymap.del, mode, key, { buffer = buf })
      else
        pcall(vim.keymap.del, mode, key)
      end
    end
  end
end

function M.kotlin_qualified_class_name()
  local root = LazyVim.root()

  -- Find Kotlin files containing fun main
  local files = vim.fn.systemlist({
    "rg",
    "-l",
    "fun main",
    "-g",
    "*.kt",
    "-g",
    "*.kts",
    root,
  })

  if #files == 0 then
    vim.notify("Kotlin main() not found", vim.log.levels.WARN)
    return
  end

  local main_file = files[1]

  -- Extract package declaration
  local package_lines = vim.fn.systemlist({
    "rg",
    "-m",
    "1",
    "^\\s*package\\s+",
    main_file,
  })

  local package_name = package_lines[1] and package_lines[1]:match("^%s*package%s+([%w_%.]+)")
  local main_class_path = package_name .. "." .. vim.fn.fnamemodify(main_file, ":t:r") .. "Kt"

  return main_class_path
end

return M
