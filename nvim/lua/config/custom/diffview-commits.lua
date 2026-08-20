local M = {}

function M.apply(key)
  vim.keymap.set("n", key, function()
    local commits = vim.fn.systemlist({
      "git",
      "log",
      "--format=%H%x09%h %s (%cr) - %an",
      "HEAD",
    })

    if vim.v.shell_error ~= 0 or #commits == 0 then
      vim.notify("No commits found", vim.log.levels.ERROR)
      return
    end

    local items = {}

    for _, line in ipairs(commits) do
      local hash, label = line:match("^(%x+)\t(.+)$")

      if hash then
        table.insert(items, {
          text = label,
          commit = hash,
        })
      end
    end

    Snacks.picker.pick({
      source = "commits",
      title = "Select commit to compare",
      items = items,
      format = function(item)
        return {
          { item.text },
        }
      end,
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

        if item then
          vim.cmd("DiffviewOpen " .. item.commit)
        end
      end,
    })
  end, { desc = "Diffview Commit" })
end

return M
