---
name: nvim-help
description: Answer "how do I ... in Neovim" or "what does this key do" from Rudra's actual LazyVim config, and regenerate the keymap cheatsheet note. Use for Neovim shortcuts, keymaps, motions, plugins, or which-key questions. Rudra is a Neovim beginner.
---

# Neovim help

Rudra uses LazyVim (config in `~/dotfiles/nvim/.config/nvim`, with which-key)
and is a beginner. Answer from the real config, not from memory of LazyVim
defaults: plugins and keymaps differ between versions and setups.

## Answer a question

1. Dump the live keymaps (read-only, about a second):
   `nvim --headless -c 'luafile ~/.agents/skills/nvim-help/keymaps.lua' -c 'qa!'`
   Output is `mode<TAB>lhs<TAB>description`; `<leader>` is Space.
2. Search the output for the action (`grep -i 'rename\|format'`). Built-in Vim
   motions and operators (`ciw`, `gg`, `.`) are not in the dump: use `:h`
   knowledge for those and say they are built in.
3. Answer with the keys first, the mode, and one line on how to remember it.
   Suggest one related key at most. If nothing is mapped, say so and show the
   built-in way or the command (`:lua vim.lsp.buf.rename()`).

Do not edit the Neovim config unless Rudra asks. It may hold uncommitted
changes; check `git -C ~/dotfiles status -- nvim` first.

## Regenerate the cheatsheet

When Rudra asks, or after keymap or plugin changes:

```bash
nvim --headless -c 'luafile ~/.agents/skills/nvim-help/keymaps.lua' -c 'qa!' \
  | python3 ~/.agents/skills/nvim-help/cheatsheet.py ~/Obsidian/Learning/Neovim/Neovim\ keymaps.md
```

Then give the `obsidian://open?vault=Obsidian&file=Learning/Neovim/Neovim%20keymaps`
link. Follow `notes-placement`.
