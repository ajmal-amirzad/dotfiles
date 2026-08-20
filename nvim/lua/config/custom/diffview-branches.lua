local M = {}

function M.apply(key)
  vim.keymap.set("n", key, function()
    local branches = vim.fn.systemlist({
      "git",
      "for-each-ref",
      "--sort=-committerdate",
      "--format=%(refname:short)%09%(objectname:short)%09%(committerdate:relative)%09%(authorname)%09%(subject)",
      "refs/heads",
      "refs/remotes",
    })

    if vim.v.shell_error ~= 0 or #branches == 0 then
      vim.notify("No local branches found", vim.log.levels.ERROR)
      return
    end

    local current = vim.fn.systemlist({
      "git",
      "branch",
      "--show-current",
    })[1]

    local items = {}

    for _, line in ipairs(branches) do
      local branch, hash, date, author, subject = line:match("^(.-)\t(.-)\t(.-)\t(.-)\t(.*)$")

      if branch then
        table.insert(items, {
          text = string.format("%-25s %s | %s | %s | %s", branch, hash, date, author, subject),
          branch = branch,
          hash = hash,
        })
      end
    end

    Snacks.picker.pick({
      source = "branches",
      title = "Select branch to compare",
      items = items,
      format = "text",
      layout = {
        hidden = {
          "preview",
        },
        layout = {
          width = 0.85,
          height = 0.85,
          min_width = 85,
          max_width = 170,
          min_height = 30,
          max_height = 85,
          position = "float",
        },
      },
      confirm = function(picker, item)
        picker:close()

        if not item then
          return
        end

        if item.branch == current then
          vim.notify("Cannot compare a branch against itself", vim.log.levels.WARN)
          return
        end

        vim.cmd("DiffviewOpen " .. item.branch .. " ...HEAD")
      end,
    })
  end, { desc = "Diffview Branch" })
end

return M
