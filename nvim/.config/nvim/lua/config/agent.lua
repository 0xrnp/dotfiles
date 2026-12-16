-- Send file and code references from Neovim to an agent CLI (Claude Code, Cursor, Grok)
-- running in another Rex pane, instead of hosting the agent inside Neovim.
-- References are typed into the pane without pressing Enter, so you can add to the prompt there.
local M = {}

local function rex(args, opts)
  local res =
    vim.system(vim.list_extend({ "rex" }, args), { text = true, timeout = (opts or {}).timeout or 3000 }):wait()
  return res.code == 0, vim.trim(res.stdout or ""), vim.trim(res.stderr or "")
end

local function in_rex()
  if vim.env.REX_BLOCK and vim.fn.executable("rex") == 1 then
    return true
  end
  vim.notify("Not running inside a Rex pane", vim.log.levels.WARN)
  return false
end

-- Last non-empty screen line, to tell panes apart when they all carry the default label.
local function last_line(block_id)
  local ok, out = rex({ "capture", "-b", block_id }, { timeout = 1000 })
  if not ok then
    return ""
  end
  local lines = vim.split(out, "\n", { trimempty = true })
  for i = #lines, math.max(1, #lines - 40), -1 do
    local line = vim.trim(lines[i])
    if line ~= "" then
      return #line > 70 and line:sub(1, 67) .. "..." or line
    end
  end
  return ""
end

---@param on_pick fun(block_id: string)?
function M.pick(on_pick)
  if not in_rex() then
    return
  end
  local ok, out, err = rex({ "block", "ls", "--json" })
  if not ok then
    vim.notify("rex block ls failed: " .. err, vim.log.levels.ERROR)
    return
  end
  local blocks = vim.tbl_filter(function(b)
    return b.block_id ~= vim.env.REX_BLOCK
  end, vim.json.decode(out).blocks or {})
  if #blocks == 0 then
    vim.notify("No other panes in this Rex session. Open one with `rex split -- claude`.", vim.log.levels.WARN)
    return
  end
  for _, b in ipairs(blocks) do
    b.preview = last_line(b.block_id)
  end
  vim.ui.select(blocks, {
    prompt = "Agent pane",
    format_item = function(b)
      return ("%s  %s  %s"):format(b.label or "?", b.block_id:sub(-6), b.preview)
    end,
  }, function(b)
    if b then
      vim.g.agent_block = b.block_id
      if on_pick then
        on_pick(b.block_id)
      end
    end
  end)
end

---@param text string
---@param submit boolean? press Enter after the text
function M.send(text, submit)
  if not in_rex() then
    return
  end
  local function go(block_id)
    local ok, _, err = rex({ "send", "-b", block_id, text })
    if not ok then
      -- The pane was closed or the session changed: forget it and ask again.
      vim.g.agent_block = nil
      vim.notify("Agent pane is gone (" .. err .. "). Pick another.", vim.log.levels.WARN)
      return M.pick(function()
        M.send(text, submit)
      end)
    end
    if submit then
      rex({ "send-key", "-b", block_id, "enter" })
    end
    rex({ "focus", block_id })
  end
  if vim.g.agent_block then
    go(vim.g.agent_block)
  else
    M.pick(go)
  end
end

-- Path relative to the git root, which is where agent sessions usually start.
local function ref_path(buf)
  local file = vim.api.nvim_buf_get_name(buf or 0)
  if file == "" then
    return nil
  end
  file = vim.fs.normalize(vim.uv.fs_realpath(file) or file)
  local root = vim.fs.root(file, ".git")
  if root then
    root = vim.fs.normalize(vim.uv.fs_realpath(root) or root)
    return file:sub(#root + 2)
  end
  return file
end

local function with_path(fn)
  return function()
    local path = ref_path()
    if not path then
      vim.notify("Buffer has no file", vim.log.levels.WARN)
      return
    end
    fn(path)
  end
end

M.send_file = with_path(function(path)
  M.send("@" .. path .. " ")
end)

M.send_range = with_path(function(path)
  local from, to = vim.fn.line("v"), vim.fn.line(".")
  if from > to then
    from, to = to, from
  end
  if vim.fn.mode():find("^[vV\22]") then
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  end
  local lines = from == to and ("line %d"):format(from) or ("lines %d-%d"):format(from, to)
  M.send(("@%s (%s) "):format(path, lines))
end)

M.send_diagnostics = with_path(function(path)
  local lnum = vim.fn.line(".")
  local diags = vim.diagnostic.get(0, { lnum = lnum - 1 })
  if #diags == 0 then
    vim.notify("No diagnostics on this line")
    return
  end
  local parts = {}
  for _, d in ipairs(diags) do
    parts[#parts + 1] = ("%s: %s"):format(d.source or "diagnostic", (d.message:gsub("\n", " ")))
  end
  M.send(("@%s (line %d) has: %s. "):format(path, lnum, table.concat(parts, "; ")))
end)

M.prompt = with_path(function(path)
  vim.ui.input({ prompt = "Ask agent about " .. path .. ": " }, function(input)
    if input and input ~= "" then
      M.send(("@%s %s"):format(path, input), true)
    end
  end)
end)

function M.setup()
  local map = vim.keymap.set
  map("n", "<leader>aa", function()
    M.pick()
  end, { desc = "Pick agent pane" })
  map("n", "<leader>ao", function()
    if vim.g.agent_block and in_rex() then
      rex({ "focus", vim.g.agent_block })
    else
      M.pick(function(id)
        rex({ "focus", id })
      end)
    end
  end, { desc = "Focus agent pane" })
  map("n", "<leader>af", M.send_file, { desc = "Send file" })
  map({ "n", "x" }, "<leader>as", M.send_range, { desc = "Send line/selection" })
  map("n", "<leader>ad", M.send_diagnostics, { desc = "Send line diagnostics" })
  map("n", "<leader>ap", M.prompt, { desc = "Ask about file" })
  local ok, wk = pcall(require, "which-key")
  if ok then
    wk.add({ { "<leader>a", group = "agent (rex pane)", mode = { "n", "x" } } })
  end
end

return M
