local M = {}

local gradle_debug_job = nil
local gradle_debug_buf = nil

local debug_port = 5005
local debug_timeout = 120000

-- Select Gradle task
local function select_gradle_task(callback)
  vim.ui.select({
    {
      label = "Spring Boot",
      task = "bootRun",
      description = "Run Spring Boot application",
    },
    {
      label = "Kotlin/JVM",
      task = "run",
      description = "Run Kotlin application",
    },
  }, {
    prompt = "Select Gradle application type:",
    format_item = function(item)
      return item.label .. " — " .. item.description
    end,
  }, function(choice)
    if choice then
      callback(choice.task)
    end
  end)
end

-- Start Gradle with JDWP enabled
local function start_gradle_debug(gradle_task)
  local root = vim.fs.root(0, {
    "gradlew",
    "settings.gradle.kts",
    "settings.gradle",
  })

  if not root then
    vim.notify("Gradle project root not found", vim.log.levels.ERROR)
    return
  end

  -- Prevent duplicate Gradle processes
  if gradle_debug_job then
    local status = vim.fn.jobwait({ gradle_debug_job }, 0)[1]

    if status == -1 then
      vim.notify("Gradle debug is already running")
      return
    end

    gradle_debug_job = nil
  end

  -- Create terminal split
  vim.cmd("botright 50vsplit")

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(0, buf)

  gradle_debug_buf = buf

  vim.api.nvim_buf_set_name(buf, "Gradle Debug")

  local job_id

  vim.api.nvim_buf_call(buf, function()
    job_id = vim.fn.termopen({
      "./gradlew",
      gradle_task,
      "--debug-jvm",
    }, {
      cwd = root,

      on_exit = function(_, code)
        vim.schedule(function()
          if gradle_debug_job == job_id then
            gradle_debug_job = nil
          end

          vim.notify("Gradle debug process exited: " .. code)
        end)
      end,
    })
  end)

  if job_id <= 0 then
    vim.notify("Failed to start Gradle", vim.log.levels.ERROR)
    return
  end

  gradle_debug_job = job_id

  -- Return focus to source buffer
  vim.cmd("wincmd p")

  vim.notify("Waiting for JDWP port " .. debug_port .. "...")

  local started_at = vim.uv.now()

  local function wait_for_debugger()
    if gradle_debug_job ~= job_id then
      return
    end

    local tcp = vim.uv.new_tcp()

    tcp:connect("127.0.0.1", debug_port, function(err)
      tcp:close()

      vim.schedule(function()
        if gradle_debug_job ~= job_id then
          return
        end

        if not err then
          vim.notify("JDWP ready. Attaching debugger...")
          vim.cmd("KotlinDebug " .. debug_port)
          return
        end

        local status = vim.fn.jobwait({ job_id }, 0)[1]

        if status ~= -1 then
          gradle_debug_job = nil
          vim.notify("Gradle exited before JDWP became available", vim.log.levels.ERROR)
          return
        end

        if vim.uv.now() - started_at > debug_timeout then
          vim.notify("Timed out waiting for JDWP", vim.log.levels.ERROR)
          return
        end

        vim.defer_fn(wait_for_debugger, 500)
      end)
    end)
  end

  wait_for_debugger()
end

-- Close Gradle terminal and stop Gradle process
local function close_gradle_terminal()
  if not gradle_debug_buf or not vim.api.nvim_buf_is_valid(gradle_debug_buf) then
    return
  end

  if gradle_debug_job then
    vim.fn.jobstop(gradle_debug_job)
    gradle_debug_job = nil
  end

  -- Close only our terminal window
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_buf(win) == gradle_debug_buf then
      vim.api.nvim_win_close(win, true)
      break
    end
  end

  local buf = gradle_debug_buf

  vim.schedule(function()
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_delete(buf, { force = true })
    end

    if gradle_debug_buf == buf then
      gradle_debug_buf = nil
    end
  end)
end

-- Public method: start debugging
function M.start()
  select_gradle_task(function(task)
    start_gradle_debug(task)
  end)
end

-- Public method: register DAP cleanup listeners
function M.setup()
  local dap = require("dap")

  dap.listeners.after.event_terminated["gradle_debug"] = close_gradle_terminal
  dap.listeners.after.event_exited["gradle_debug"] = close_gradle_terminal
end

return M
