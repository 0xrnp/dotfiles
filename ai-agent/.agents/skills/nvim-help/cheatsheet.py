#!/usr/bin/env python3
"""Turn keymaps.lua output (mode<TAB>lhs<TAB>desc on stdin) into an Obsidian note.

    nvim --headless -c 'luafile keymaps.lua' -c 'qa!' | python3 cheatsheet.py OUT.md
"""
import sys
from collections import defaultdict
from datetime import date

FIRST_WEEK = """## First week (built into Vim, so not in the tables below)

| Keys | Does |
|---|---|
| `h` `j` `k` `l` | Left, down, up, right |
| `w` / `b` / `e` | Next word, back a word, end of word |
| `0` / `$` / `gg` / `G` | Line start, line end, file start, file end |
| `i` / `a` / `o` | Insert before cursor, after cursor, on a new line |
| `Esc` | Back to normal mode |
| `x` / `dd` / `yy` / `p` | Delete char, delete line, copy line, paste |
| `ciw` / `diw` / `yiw` | Change, delete, copy the word under the cursor |
| `u` / `Ctrl-r` | Undo, redo |
| `/text` then `n` / `N` | Search, next match, previous match |
| `.` | Repeat the last change |
| `:w` / `:q` / `:wq` | Save, quit, save and quit |

## Finding a shortcut

- Press `Space` and wait: which-key shows every leader group and key.
- `<leader>sk` searches all keymaps by name; `<leader>?` shows the ones for
  this buffer.
- `:Tutor` is the built-in 30-minute tutorial. `:h <topic>` opens help.
- Ask Claude "how do I ... in nvim": the `nvim-help` skill answers from this
  config.
"""

def code(keys: str) -> str:
    """A Markdown code span that survives keys containing a backtick."""
    return f"`` {keys} ``" if "`" in keys else f"`{keys}`"


MODES = {"n": "normal", "x": "visual", "i": "insert", "o": "operator", "t": "terminal"}


def main() -> None:
    out = sys.argv[1]
    leader: dict[str, list[tuple[str, str, str]]] = defaultdict(list)
    other: list[tuple[str, str, str]] = []
    for line in sys.stdin:
        parts = line.rstrip("\n").split("\t")
        if len(parts) != 3:
            continue
        mode, lhs, desc = parts
        if lhs.startswith("<leader>") and len(lhs) > len("<leader>"):
            leader[lhs[len("<leader>")]].append((mode, lhs, desc))
        else:
            other.append((mode, lhs, desc))

    def table(rows):
        lines = ["| Keys | Mode | Does |", "|---|---|---|"]
        for mode, lhs, desc in rows:
            keys = code(lhs).replace("|", "\\|")
            lines.append(f"| {keys} | {MODES.get(mode, mode)} | {desc.replace('|', '/')} |")
        return "\n".join(lines)

    body = [
        "# Neovim keymaps",
        "",
        f"Generated {date.today().isoformat()} from the live LazyVim config by the "
        "`nvim-help` skill. Regenerate after adding plugins or keymaps.",
        "",
        FIRST_WEEK,
        "## Leader keys (`<leader>` is Space)",
    ]
    for prefix in sorted(leader):
        body += ["", f"### {code('<leader>' + prefix)}", "", table(leader[prefix])]
    body += ["", "## Other mapped keys", "", table(other), ""]
    with open(out, "w") as f:
        f.write("\n".join(body))


if __name__ == "__main__":
    main()
