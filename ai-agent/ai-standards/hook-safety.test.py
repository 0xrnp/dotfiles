"""Exercise hook decisions with inert payloads; never execute their commands."""

import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path


HOOKS = Path(__file__).resolve().parents[1] / ".cursor" / "hooks"
GROK_GATE = Path(__file__).resolve().parent / "grok" / "delegate-gate.sh"


class HookSafetyTests(unittest.TestCase):
    def decision(self, hook, payload, env=None):
        result = subprocess.run(
            [str(HOOKS / hook)], input=json.dumps(payload), text=True,
            capture_output=True, check=True,
            env={k: v for k, v in {**os.environ, **(env or {})}.items() if v is not None},
        )
        return json.loads(result.stdout)["permission"]

    def test_delegated_run_shell_decisions(self):
        delegated = {"CURSOR_DELEGATE_RUN": "1"}
        cases = {
            "git status --short": "allow",
            "git -C /tmp/example diff --stat": "allow",
            "git log --oneline -5 && git show HEAD": "allow",
            "npm test": "allow",
            "git add -A": "deny",
            "git add -A && git commit -m pilot": "deny",
            "git -C /tmp/example commit -m example": "deny",
            "git stash": "deny",
            "git checkout -- src": "deny",
            "git push origin HEAD": "deny",
            "git status && git branch -D topic": "deny",
            "gh pr view 1": "deny",
            "bkt pr diff 1": "deny",
            "/opt/homebrew/bin/gh api -X POST repos/o/r/issues/1/comments": "deny",
        }
        for command, expected in cases.items():
            with self.subTest(command=command):
                self.assertEqual(
                    self.decision("gate-shell.sh", {"command": command}, delegated), expected,
                )
        # Outside a delegated run, the normal rules still apply.
        normal = {"CURSOR_DELEGATE_RUN": None}
        self.assertEqual(self.decision("gate-shell.sh", {"command": "git add -A"}, normal), "allow")
        self.assertEqual(self.decision("gate-shell.sh", {"command": "gh pr view 1"}, normal), "allow")

    def test_grok_delegate_gate(self):
        with tempfile.TemporaryDirectory(prefix="grok-gate-check-") as home:
            (Path(home) / ".cursor").mkdir()
            (Path(home) / ".cursor" / "hooks").symlink_to(HOOKS)

            def grok(payload, delegated=True, root=None, gate_home=home):
                env = {**os.environ, "HOME": gate_home}
                env.pop("CURSOR_DELEGATE_RUN", None)
                env.pop("GROK_WORKSPACE_ROOT", None)
                if delegated:
                    env["CURSOR_DELEGATE_RUN"] = "1"
                if root:
                    env["GROK_WORKSPACE_ROOT"] = root
                raw = payload if isinstance(payload, str) else json.dumps(payload)
                result = subprocess.run([str(GROK_GATE)], input=raw, text=True,
                                        capture_output=True, check=True, env=env)
                return json.loads(result.stdout)["decision"] if result.stdout.strip() else "allow"

            def shell(command, **extra):
                return {"toolName": "run_terminal_command", "toolInput": {"command": command},
                        "toolInputTruncated": False, **extra}

            cases = {
                "git status --short": "allow",
                "npm test": "allow",
                "git -C /tmp/example commit -m example": "deny",
                "gh pr view 1": "deny",
                "rm -rf build": "deny",  # "ask" in the shared gate; nobody can answer it here
            }
            for command, expected in cases.items():
                with self.subTest(command=command):
                    self.assertEqual(grok(shell(command)), expected)
            self.assertEqual(grok(shell("ls", toolInputTruncated=True)), "deny")
            self.assertEqual(grok({"toolInput": {"command": "ls"}}), "deny")
            self.assertEqual(grok("{"), "deny")
            self.assertEqual(grok(shell("git commit -m example"), delegated=False), "allow")
            # A delegate worktree is gated even when the run's environment is lost.
            worktree = "/Users/x/workspace/worktrees/demo/delegate-task"
            self.assertEqual(grok(shell("git commit -m example"), delegated=False, root=worktree), "deny")
            self.assertEqual(grok(shell("git status"), delegated=False, root=worktree), "allow")
            with tempfile.TemporaryDirectory(prefix="grok-gate-missing-") as bare:
                self.assertEqual(grok(shell("ls"), gate_home=bare), "deny")

    def test_invalid_payloads_fail_closed(self):
        for hook in ("gate-shell.sh", "gate-mcp.sh", "gate-read.sh"):
            for payload in (None, [], {}, {"command": 1, "tool_name": 1, "path": 1}):
                with self.subTest(hook=hook, payload=payload):
                    self.assertEqual(self.decision(hook, payload), "deny")

    def test_shell_decisions(self):
        cases = {
            "git status --short": "allow",
            "git -C '/tmp/example directory' diff": "allow",
            "touch local.txt": "allow",
            "git commit -m example": "ask",
            "git -C /tmp/example commit -m example": "ask",
            "git -c user.name=Example -C '/tmp/example directory' push origin topic": "ask",
            "git --git-dir=/tmp/example/.git reset --hard": "deny",
            "git -C /tmp/example push --force origin main": "deny",
            "gh pr create --title example --body example": "ask",
            "gh pr view 1": "allow",
            "bkt --repo example pr comment 1 --text example": "ask",
            "bkt pr diff 1": "allow",
            "terraform -chdir=/tmp/example apply": "ask",
            "terraform -chdir='/tmp/example directory' plan": "ask",
            "terraform fmt -check": "allow",
            "rm -rf /": "deny",
        }
        for command, expected in cases.items():
            with self.subTest(command=command):
                self.assertEqual(self.decision("gate-shell.sh", {"command": command}), expected)

    def test_mcp_decisions(self):
        cases = [
            ({"tool_name": "list_issues"}, "allow"),
            ({"tool_name": "mcp__github__get_pull_request"}, "allow"),
            ({"tool_name": "get_input_schema"}, "allow"),
            ({"tool_name": "read_output"}, "allow"),
            ({"tool_name": "get_and_delete"}, "ask"),
            ({"tool_name": "getAndDelete"}, "ask"),
            ({"tool_name": "update_issue"}, "ask"),
            ({"toolName": "query", "serverName": "database", "arguments": {"query": "DELETE FROM example"}}, "ask"),
            ({"tool_name": "query", "arguments": {"query": "SELECT 1"}}, "ask"),
            ({"tool_name": "find", "serverName": "mongodb"}, "ask"),
            ({"tool_name": "custom_action"}, "ask"),
            ({"serverName": "github"}, "deny"),
        ]
        for payload, expected in cases:
            with self.subTest(payload=payload):
                self.assertEqual(self.decision("gate-mcp.sh", payload), expected)

    def test_read_paths(self):
        cases = {
            "src/app.py": "allow", ".env.example": "allow",
            ".env": "deny", ".env.production": "deny",
            ".aws/credentials": "deny", ".ssh/config": "deny",
            "secrets/.env.example": "deny", "secrets/token.txt": "deny",
            "folder/../.aws/credentials": "deny",
            "C:\\Users\\example\\.aws\\credentials": "deny",
        }
        for path, expected in cases.items():
            with self.subTest(path=path):
                self.assertEqual(self.decision("gate-read.sh", {"file_path": path}), expected)
        with tempfile.TemporaryDirectory(prefix="read-hook-check-") as directory:
            root = Path(directory)
            (root / "alias.txt").symlink_to(root / ".env")
            self.assertEqual(self.decision("gate-read.sh", {
                "path": "alias.txt", "cwd": directory,
            }), "deny")


if __name__ == "__main__":
    unittest.main()
