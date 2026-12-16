-- Yazi in a float, using the same ~/.config/yazi config as the shell `y` function.
-- Files picked in Yazi open as buffers here. Directories still open in the LazyVim
-- explorer (open_for_directories = false) so `nvim .` keeps working as before.
return {
  "mikavilpas/yazi.nvim",
  cmd = "Yazi",
  dependencies = { "nvim-lua/plenary.nvim" },
  keys = {
    { "<leader>fy", "<cmd>Yazi<cr>", desc = "Yazi (current file)" },
    { "<leader>fY", "<cmd>Yazi cwd<cr>", desc = "Yazi (cwd)" },
    { "<leader>fz", "<cmd>Yazi toggle<cr>", desc = "Yazi (resume last)" },
  },
  opts = {
    open_for_directories = false,
    keymaps = { show_help = "<f1>" },
  },
}
