-- Mirrors the `md` zsh function: a file is openable in Obsidian when it lives in the
-- vault or under a symlinked folder in Repos/ or Agents/ (those point outside the vault).
local M = {}

local vault = vim.fs.normalize("~/Obsidian")

---@param file string absolute path
---@return string? uri
function M.uri(file)
  local rel
  if vim.startswith(file, vault .. "/") then
    rel = file:sub(#vault + 2)
  else
    for _, dir in ipairs({ "Repos", "Agents" }) do
      for name, kind in vim.fs.dir(vault .. "/" .. dir) do
        local target = kind == "link" and vim.uv.fs_realpath(vault .. "/" .. dir .. "/" .. name)
        if target and (file == target or vim.startswith(file, target .. "/")) then
          rel = dir .. "/" .. name .. file:sub(#target + 1)
          break
        end
      end
      if rel then
        break
      end
    end
  end
  if rel then
    return "obsidian://open?vault=Obsidian&file=" .. vim.uri_encode(rel)
  end
end

function M.open()
  local file = vim.api.nvim_buf_get_name(0)
  local uri = file ~= "" and (M.uri(file) or M.uri(vim.uv.fs_realpath(file) or file))
  if not uri then
    vim.notify("Not in the Obsidian vault or a linked Repos/ or Agents/ folder", vim.log.levels.WARN)
    return
  end
  vim.system({ "open", uri })
end

return M
