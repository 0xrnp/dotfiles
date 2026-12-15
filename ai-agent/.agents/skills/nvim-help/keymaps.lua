-- Print every keymap Neovim has registered, one per line: mode<TAB>lhs<TAB>description.
-- Run headless so it reads the real config:
--   nvim --headless -c 'luafile ~/.agents/skills/nvim-help/keymaps.lua' -c 'qa!'
-- LazyVim loads its keymaps on the VeryLazy event, which a headless start never fires.
pcall(vim.api.nvim_exec_autocmds, "User", { pattern = "VeryLazy" })

local leader = vim.g.mapleader or "\\"
local seen, rows = {}, {}
for _, mode in ipairs({ "n", "x", "i", "o", "t" }) do
  for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
    local desc = map.desc or ""
    local lhs = map.lhs:gsub("^" .. vim.pesc(leader), "<leader>"):gsub(" ", "<leader>")
    local key = mode .. lhs
    if desc ~= "" and not lhs:match("^<Plug>") and not seen[key] then
      seen[key] = true
      table.insert(rows, mode .. "\t" .. lhs .. "\t" .. desc:gsub("[\t\n]", " "))
    end
  end
end
table.sort(rows)
io.stdout:write(table.concat(rows, "\n") .. "\n")
