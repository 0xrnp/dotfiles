#!/usr/bin/env bash
# Grok PreToolUse hook for shell commands. Inside a cursor-delegate run it
# applies the shared shell gate (~/.cursor/hooks/gate-shell.sh), which Grok
# does not load itself; anywhere else it stays out of the way.
set -eu

# GROK_WORKSPACE_ROOT is set by Grok for every hook, so a delegate worktree is
# gated even if the run's own environment never reaches the hook.
case "${CURSOR_DELEGATE_RUN:-}:${GROK_WORKSPACE_ROOT:-}" in
  1:*|*/worktrees/*/delegate-*) ;;
  *) exit 0 ;;
esac

input=$(cat || true)

python3 - "$input" <<'PY'
import json, os, subprocess, sys
from pathlib import Path

def deny(reason):
    print(json.dumps({"decision": "deny", "reason": reason}))
    raise SystemExit(0)

try:
    data = json.loads(sys.argv[1])
except (ValueError, IndexError):
    deny("Delegate gate could not parse the hook payload.")
if not isinstance(data, dict):
    deny("Delegate gate could not parse the hook payload.")
tool_input = data.get("toolInput") or data.get("tool_input")
command = tool_input.get("command") if isinstance(tool_input, dict) else None
if not isinstance(command, str) or not command.strip():
    deny("Delegate gate found no shell command to check.")
# Grok cuts long inputs; a truncated command cannot be checked.
if data.get("toolInputTruncated") is not False:
    deny("Delegate gate cannot check a truncated command.")

gate = Path.home() / ".cursor" / "hooks" / "gate-shell.sh"
try:
    result = subprocess.run([str(gate)], input=json.dumps({"command": command}),
                            env={**os.environ, "CURSOR_DELEGATE_RUN": "1"},
                            capture_output=True, text=True, timeout=8, check=False)
    verdict = json.loads(result.stdout)
except (OSError, ValueError, subprocess.TimeoutExpired):
    deny("Delegate gate could not run the shell gate.")
if not isinstance(verdict, dict):
    deny("Delegate gate got an unreadable verdict from the shell gate.")
if verdict.get("permission") == "allow":
    raise SystemExit(0)
# A delegated run is headless: an "ask" would wait for nobody, so refuse it.
deny(verdict.get("user_message") or "Blocked by the delegated-run shell gate.")
PY
