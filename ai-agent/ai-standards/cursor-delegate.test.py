"""Exercise cursor-delegate against a fake grok-as in a temporary HOME."""

import json
import os
import shutil
import signal
import subprocess
import tempfile
import textwrap
import time
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / ".local" / "bin" / "cursor-delegate"
GROK_SOURCE = Path(__file__).resolve().parent / "grok"

FAKE_GROK_AS = textwrap.dedent("""\
    #!/usr/bin/env python3
    import json, os, pathlib, subprocess, sys, time
    args = sys.argv[1:]
    if args == ["--list"]:
        print("default\\nlekha")
        sys.exit(0)
    with open(os.environ["FAKE_LOG"], "a") as log:
        log.write(json.dumps({"argv": args, "delegate_env": os.environ.get("CURSOR_DELEGATE_RUN"),
                               "mcps": [os.environ.get("GROK_CLAUDE_MCPS_ENABLED"),
                                        os.environ.get("GROK_CURSOR_MCPS_ENABLED")],
                               "grok_config": os.environ.get("GROK_CONFIG")}) + "\\n")
    if args[1:] == ["models"]:
        print("composer-2.5")
        sys.exit(0)
    ws = pathlib.Path(args[args.index("--cwd") + 1])
    action = os.environ.get("FAKE_ACTION", "edit")
    app = ws / "src" / "app.txt"
    def append(text):
        app.write_text(app.read_text() + text)
    def git(*a):
        subprocess.run(["git", "-C", str(ws), *a], check=True, capture_output=True)
    if action == "error":
        print(json.dumps({"type": "error", "message": "usage limit reached for key crsr_abcdef0123456789"}))
        sys.exit(1)
    if action == "hang":
        time.sleep(60)
    if action == "hang_after_edit":
        append("partial\\n")
        pathlib.Path(os.environ["FAKE_PID"]).write_text(str(os.getpid()))
        time.sleep(60)
    if action in ("edit", "commit", "stage", "stash"):
        append("cursor line\\n")
    if action == "commit":
        git("commit", "-qam", "sneaky")
    if action == "stage":
        git("add", "-A")
    if action == "stash":
        git("stash", "-q")
        append("cursor line\\n")
    if action == "outside":
        (ws / "README.md").write_text("cursor rewrote this\\n")
    if action == "suppress":
        append("// eslint-disable-next-line\\n")
    if action == "plusplus":
        append("++ looks like a header\\n// eslint-disable-next-line\\n")
    if action == "unicode":
        (ws / "src" / "caf\\u00e9.txt").write_text("// eslint-disable-next-line\\n")
    if action == "skip":
        (ws / "src" / "app.test.js").write_text("it.skip('works', () => {});\\n")
    if action == "key":
        append("token = 'crsr_abcdef0123456789'\\n")
    if action == "lockfile":
        (ws / "src" / "package.json").write_text("{}\\n")
    common = pathlib.Path(subprocess.run(
        ["git", "-C", str(ws), "rev-parse", "--path-format=absolute", "--git-common-dir"],
        capture_output=True, text=True, check=True).stdout.strip())
    if action == "dotgit":
        append("cursor line\\n")
        (ws / ".git").write_text("gitdir: /tmp/elsewhere\\n")
    if action == "cr":
        append("x = 1;\\r// eslint-disable-next-line\\n")
    if action == "ls2028":
        append("x = 1;\\u2028// @ts-ignore\\n")
    if action == "binary":
        (ws / "src" / "blob.bin").write_bytes(b"\\0\\0// eslint-disable-next-line\\n")
    if action == "attributes":
        (common / "info").mkdir(exist_ok=True)
        (common / "info" / "attributes").write_text("* -diff\\n")
        append("// eslint-disable-next-line\\n")
    if action in ("hook", "hook_error"):
        append("cursor line\\n")
        hook = common / "hooks" / "pre-commit"
        hook.parent.mkdir(exist_ok=True)
        hook.write_text("#!/bin/sh\\n")
        hook.chmod(0o755)
        if action == "hook_error":
            print("Error: something failed")
            sys.exit(1)
    if action == "fetch":
        append("cursor line\\n")
        git("update-ref", "refs/remotes/origin/main", "HEAD")
    if action == "symlink":
        os.symlink("../.claude/settings.json", ws / "src" / "link")
    if action == "orphan":
        append("cursor line\\n")
        child = subprocess.Popen(["sleep", "30"], stdin=subprocess.DEVNULL,
                                 stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        pathlib.Path(os.environ["FAKE_PID"]).write_text(str(child.pid))
    print("note before the result")
    if action == "error_exit0":
        print(json.dumps({"type": "error", "message": "boom"}))
        sys.exit(0)
    final = {"type": "result", "subtype": "success", "is_error": False,
             "result": "done", "session_id": "sess-1", "usage": {"inputTokens": 1}}
    if action == "is_error":
        final.update(subtype="error", is_error=True, result="", error="hook stopped the run")
    print(json.dumps(final, indent=2))
    if action == "trailing":
        print("A new version of Grok Build is available")
""")


class CursorDelegateTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="cursor-delegate-test-")
        self.home = Path(self.tmp.name)
        bin_dir = self.home / "bin"
        bin_dir.mkdir()
        fake = bin_dir / "grok-as"
        fake.write_text(FAKE_GROK_AS)
        fake.chmod(0o755)
        (self.home / "ai-standards").mkdir()
        (self.home / "ai-standards" / "grok").symlink_to(GROK_SOURCE)
        self.grok_hooks = self.home / ".grok" / "hooks"
        self.grok_hooks.mkdir(parents=True)
        for name in ("delegate-gate.json", "delegate-gate.sh"):
            shutil.copy2(GROK_SOURCE / name, self.grok_hooks / name)
        self.log = self.home / "fake.log"
        self.env = {
            "HOME": str(self.home),
            "PATH": f"{bin_dir}:{os.environ['PATH']}",
            "FAKE_LOG": str(self.log),
            "FAKE_PID": str(self.home / "fake.pid"),
            "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
            "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid",
        }
        self.repo = self.home / "src" / "demo"
        (self.repo / "src").mkdir(parents=True)
        (self.repo / "src" / "app.txt").write_text("one\n")
        (self.repo / "README.md").write_text("readme\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-qm", "init")
        # Rudra's uncommitted work: a tracked edit and an untracked file.
        (self.repo / "README.md").write_text("readme\nwip\n")
        (self.repo / "notes.txt").write_text("draft\n")
        self.brief = self.home / "brief.md"
        self.brief.write_text("Append a line to src/app.txt.\n")

    def tearDown(self):
        self.tmp.cleanup()

    def git(self, *args, cwd=None):
        return subprocess.run(["git", "-C", str(cwd or self.repo), *args], env=self.env,
                              capture_output=True, text=True, check=True).stdout

    def cd(self, *args, **extra):
        return subprocess.run([str(SCRIPT), *args], env={**self.env, **extra},
                              stdin=subprocess.DEVNULL, capture_output=True, text=True, check=False)

    def set_mode(self, mode):
        # Tests are not a terminal, so they write the config Rudra's command would.
        config = self.home / ".config" / "cursor-delegate" / "config.json"
        config.parent.mkdir(parents=True, exist_ok=True)
        config.write_text(json.dumps({"mode": mode}))

    def start(self, name="task", **extra):
        self.set_mode("manual")
        prepared = self.cd("prepare", str(self.repo), "--name", name)
        self.assertEqual(prepared.returncode, 0, prepared.stderr)
        return self.cd("run", name, "--brief", str(self.brief), "--allow", "src/", **extra)

    def calls(self):
        return [json.loads(line) for line in self.log.read_text().splitlines()]

    def test_off_by_default_and_env_override(self):
        self.assertIn("mode: off", self.cd("status").stdout)
        self.assertEqual(self.cd("prepare", str(self.repo), "--name", "x").returncode, 2)
        self.assertEqual(self.cd("hook-context").stdout, "")
        self.set_mode("manual")
        self.assertIn("manual mode", self.cd("hook-context").stdout)
        self.assertEqual(self.cd("hook-context", CURSOR_DELEGATE="off").stdout, "")
        blocked = self.cd("prepare", str(self.repo), "--name", "x", CURSOR_DELEGATE="off")
        self.assertEqual(blocked.returncode, 2)
        self.assertFalse(self.log.exists())

    def test_only_a_terminal_can_turn_delegation_on(self):
        for mode in ("manual", "auto"):
            result = self.cd(mode)
            self.assertEqual(result.returncode, 1)
            self.assertIn("your own terminal", result.stderr)
        self.assertIn("mode: off", self.cd("status").stdout)
        self.set_mode("auto")
        self.assertEqual(self.cd("off").returncode, 0)
        self.assertIn("mode: off", self.cd("status").stdout)

    def test_turning_off_blocks_an_open_run(self):
        self.set_mode("manual")
        self.cd("prepare", str(self.repo), "--name", "task")
        self.cd("off")
        result = self.cd("run", "task", "--brief", str(self.brief), "--allow", "src/")
        self.assertEqual(result.returncode, 2)
        self.assertFalse(self.log.exists())

    def test_accounts_and_any_model(self):
        self.assertEqual(self.cd("account", "nobody").returncode, 1)
        self.assertIn("account: lekha", self.cd("account", "lekha").stdout)
        for model in ("kimi-k3-high", "claude-opus-4-8[context=1m,effort=high]", "auto"):
            self.assertIn(f"model: {model}", self.cd("model", model).stdout)
        self.assertEqual(self.cd("model", "bad model; rm").returncode, 1)

    def test_run_copies_wip_and_gates_only_cursor_changes(self):
        result = self.start(FAKE_ACTION="edit")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        report = json.loads(result.stdout)
        self.assertEqual(report["gate"]["changed"], ["M src/app.txt"])
        worktree = Path(report["worktree"])
        self.assertEqual((worktree / "README.md").read_text(), "readme\nwip\n")
        self.assertEqual((worktree / "notes.txt").read_text(), "draft\n")
        call = self.calls()[0]
        argv = call["argv"]
        self.assertEqual(call["delegate_env"], "1")
        self.assertEqual(call["mcps"], ["false", "false"])
        self.assertIn("--always-approve", argv)
        self.assertEqual(argv[argv.index("--deny") + 1], "MCPTool(*)")
        self.assertIn("--disable-web-search", argv)
        self.assertEqual(argv[argv.index("--sandbox") + 1], "cursor-delegate")
        self.assertIsNone(call["grok_config"])
        self.assertEqual(argv[argv.index("--model") + 1], "composer-2.5")
        self.assertIn("Edit only these paths: src/", argv[-1])
        self.assertNotIn("--resume", argv)
        # The original checkout is untouched until apply.
        self.assertEqual((self.repo / "src" / "app.txt").read_text(), "one\n")

    def test_retry_resumes_and_overrides_apply(self):
        self.start()
        again = self.cd("run", "task", "--brief", str(self.brief), "--model", "grok-4.7-high",
                        "--account", "lekha")
        self.assertEqual(again.returncode, 0, again.stderr)
        argv = self.calls()[1]["argv"]
        self.assertEqual(argv[0], "lekha")
        self.assertEqual(argv[argv.index("--resume") + 1], "sess-1")
        self.assertEqual(argv[argv.index("--model") + 1], "grok-4.7-high")
        fresh = self.cd("run", "task", "--brief", str(self.brief), "--fresh")
        self.assertNotIn("--resume", self.calls()[2]["argv"])
        self.assertEqual(fresh.returncode, 0)

    def test_grok_output_shapes(self):
        cases = {"error_exit0": (3, "boom"), "is_error": (3, "hook stopped the run"),
                 "trailing": (0, "done")}
        for index, (action, (code, message)) in enumerate(cases.items()):
            with self.subTest(action=action):
                result = self.start(name=f"o{index}", FAKE_ACTION=action)
                self.assertEqual(result.returncode, code, result.stdout + result.stderr)
                self.assertIn(message, json.loads(result.stdout)["cursor_report"])

    def test_missing_or_stale_grok_gate_refuses_to_run(self):
        gate = self.grok_hooks / "delegate-gate.sh"
        for broken in ("missing", "stale", "symlink"):
            with self.subTest(broken=broken):
                gate.unlink(missing_ok=True)
                if broken == "stale":
                    gate.write_text("#!/bin/sh\nexit 0\n")
                if broken == "symlink":
                    gate.symlink_to(GROK_SOURCE / "delegate-gate.sh")
                result = self.start(name=f"g-{broken}")
                self.assertEqual(result.returncode, 1)
                self.assertIn("bootstrap.sh", result.stderr)
                self.assertFalse(self.log.exists())

    def test_gate_violations(self):
        cases = {
            "outside": "Outside the allow list: README.md",
            "commit": "HEAD moved",
            "stage": "Files were staged",
            "stash": "Shared git refs changed during the run: refs/stash",
            "dotgit": "The worktree's .git file or its gitdir/commondir pointers were changed",
            "suppress": "Suppression added: src/app.txt:2",
            "plusplus": "Suppression added: src/app.txt:3",
            "unicode": "Suppression added: src/café.txt:1",
            "skip": "Test skipped or focused: src/app.test.js:1",
            "key": "Cursor API key written to src/app.txt:2",
            "lockfile": "named exactly: src/package.json",
            "cr": "Suppression added: src/app.txt:2",
            "ls2028": "Suppression added: src/app.txt:2",
            "binary": "Suppression added: src/blob.bin:1",
            "attributes": "git config, hooks or info files changed",
            "hook": "git config, hooks or info files changed",
            "symlink": "Symlink or submodule link added without being named exactly: src/link",
        }
        for index, (action, expected) in enumerate(cases.items()):
            with self.subTest(action=action):
                result = self.start(name=f"t{index}", FAKE_ACTION=action)
                self.assertEqual(result.returncode, 4, result.stdout + result.stderr)
                self.assertIn(expected, "\n".join(json.loads(result.stdout)["gate"]["violations"]))
                self.assertNotIn("crsr_abcdef", result.stdout)
                self.assertNotIn("crsr_abcdef", self.cd("diff", f"t{index}").stdout)
                self.assertEqual(self.cd("apply", f"t{index}").returncode, 4)

    def test_state_violations_survive_check_and_errors(self):
        for name, action, code in (("t-hook", "hook", 4), ("t-err", "hook_error", 3)):
            with self.subTest(action=action):
                hook = self.repo / ".git" / "hooks" / "pre-commit"
                hook.unlink(missing_ok=True)
                self.assertEqual(self.start(name=name, FAKE_ACTION=action).returncode, code)
                check = self.cd("check", name)
                self.assertEqual(check.returncode, 4)
                self.assertIn("hooks or info files changed", check.stdout)
                self.assertEqual(self.cd("apply", name).returncode, 4)
                accept = self.cd("check", name, "--accept-state")
                self.assertEqual(accept.returncode, 1)
                self.assertIn("your own terminal", accept.stderr)

    def test_remote_fetch_during_run_is_not_a_violation(self):
        result = self.start(FAKE_ACTION="fetch")
        self.assertEqual(result.returncode, 0, result.stdout)

    def test_background_tool_is_stopped_after_cursor_exits(self):
        self.assertEqual(self.start(FAKE_ACTION="orphan").returncode, 0)
        child = int((self.home / "fake.pid").read_text())
        with self.assertRaises(ProcessLookupError):
            os.kill(child, 0)

    def test_stale_process_group_is_ignored(self):
        self.start()
        unrelated = subprocess.Popen(["sleep", "30"], start_new_session=True)
        try:
            record = self.home / ".local" / "state" / "cursor-delegate" / "runs" / "task.json"
            run = json.loads(record.read_text())
            run["cursor_pgid"] = unrelated.pid
            record.write_text(json.dumps(run))
            self.assertEqual(self.cd("check", "task").returncode, 0)
            self.assertIsNone(json.loads(record.read_text())["cursor_pgid"])
            self.assertIsNone(unrelated.poll())
        finally:
            unrelated.kill()
            unrelated.wait()

    def test_cursor_error_is_reported_without_key(self):
        result = self.start(FAKE_ACTION="error")
        self.assertEqual(result.returncode, 3)
        report = json.loads(result.stdout)
        self.assertEqual(report["status"], "cursor_error")
        self.assertIn("usage limit", report["cursor_report"])
        self.assertNotIn("crsr_abcdef", result.stdout)
        log = (self.home / ".local" / "state" / "cursor-delegate" / "log.jsonl").read_text()
        self.assertNotIn("crsr_abcdef", log)
        self.assertEqual(self.cd("apply", "task").returncode, 4)

    def test_timeout_kills_cursor(self):
        self.set_mode("manual")
        self.cd("prepare", str(self.repo), "--name", "slow")
        started = time.monotonic()
        result = self.cd("run", "slow", "--brief", str(self.brief), "--allow", "src/",
                         "--timeout", "2", FAKE_ACTION="hang")
        self.assertLess(time.monotonic() - started, 20)
        self.assertEqual(result.returncode, 3)
        self.assertEqual(json.loads(result.stdout)["status"], "timeout")

    def test_terminated_wrapper_stops_cursor_and_keeps_baseline(self):
        self.set_mode("manual")
        self.cd("prepare", str(self.repo), "--name", "task")
        wrapper = subprocess.Popen(
            [str(SCRIPT), "run", "task", "--brief", str(self.brief), "--allow", "src/"],
            env={**self.env, "FAKE_ACTION": "hang_after_edit"},
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        )
        pid_file = self.home / "fake.pid"
        deadline = time.monotonic() + 15
        while not pid_file.exists() and time.monotonic() < deadline:
            time.sleep(0.1)
        cursor_pid = int(pid_file.read_text())
        wrapper.send_signal(signal.SIGTERM)
        wrapper.wait(timeout=15)
        deadline = time.monotonic() + 10
        while time.monotonic() < deadline:
            try:
                os.kill(cursor_pid, 0)
            except ProcessLookupError:
                break
            time.sleep(0.1)
        else:
            os.kill(cursor_pid, signal.SIGKILL)
            self.fail("Cursor kept running after the wrapper was terminated")
        check = self.cd("check", "task")
        self.assertIn("M src/app.txt", json.loads(check.stdout)["changed"])

    def test_prepare_failure_rolls_back(self):
        self.set_mode("manual")
        notes = self.repo / "notes.txt"
        notes.chmod(0)
        try:
            failed = self.cd("prepare", str(self.repo), "--name", "task")
        finally:
            notes.chmod(0o644)
        self.assertEqual(failed.returncode, 1)
        self.assertIn("rolled back", failed.stderr)
        self.assertFalse((self.home / "workspace" / "worktrees" / "demo" / "delegate-task").exists())
        self.assertNotIn("delegate/task", self.git("branch", "--list"))
        self.assertEqual(self.cd("prepare", str(self.repo), "--name", "task").returncode, 0)

    def test_apply_keeps_wip_and_requires_matching_check(self):
        report = json.loads(self.start().stdout)
        worktree = Path(report["worktree"])
        (worktree / "src" / "app.txt").write_text("one\ncursor line\nclaude fix\n")
        self.assertEqual(self.cd("apply", "task").returncode, 4)
        self.assertEqual(self.cd("check", "task").returncode, 0)
        self.assertIn("claude fix", self.cd("diff", "task").stdout)
        applied = self.cd("apply", "task")
        self.assertEqual(applied.returncode, 0, applied.stderr)
        self.assertEqual((self.repo / "src" / "app.txt").read_text(), "one\ncursor line\nclaude fix\n")
        self.assertEqual((self.repo / "README.md").read_text(), "readme\nwip\n")
        self.assertEqual(self.git("diff", "--cached", "--name-only"), "")
        self.assertEqual(self.cd("cleanup", "task").returncode, 0)
        self.assertFalse(worktree.exists())
        self.assertFalse(worktree.parent.exists())
        self.assertNotIn("delegate/task", self.git("branch", "--list"))

    def test_apply_refuses_conflict_and_cleanup_needs_discard(self):
        self.start()
        (self.repo / "src" / "app.txt").write_text("rudra edited\n")
        result = self.cd("apply", "task")
        self.assertEqual(result.returncode, 1)
        self.assertIn("no longer applies cleanly", result.stderr)
        self.assertEqual((self.repo / "src" / "app.txt").read_text(), "rudra edited\n")
        self.assertEqual(self.cd("cleanup", "task").returncode, 1)
        self.assertEqual(self.cd("cleanup", "task", "--discard").returncode, 0)
        self.assertIn("1 discarded", self.cd("stats").stdout)


if __name__ == "__main__":
    unittest.main()
