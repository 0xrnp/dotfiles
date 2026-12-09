#!/usr/bin/env bash
set -euo pipefail

export PATH="/opt/homebrew/bin:$PATH"
export PYTHONDONTWRITEBYTECODE=1
H="$HOME"

test -r "$H/ai-standards/AGENTS.md"
test -x "$H/.cursor/hooks/gate-shell.sh"
test -x "$H/.cursor/hooks/gate-mcp.sh"
test -x "$H/.cursor/hooks/gate-read.sh"
test -r "$H/.cursor/hooks/strip-cursor-attribution.sh"
test -x "$H/.cursor/hooks/verify-turn.sh"
test -x "$H/ai-standards/verify-turn.py"
test -x "$H/.local/bin/cursor-as"
test -x "$H/.local/bin/grok-as"
test -x "$H/.local/bin/cursor-delegate"
for f in delegate-gate.json delegate-gate.sh; do
  { test ! -L "$H/.grok/hooks/$f" && cmp -s "$H/ai-standards/grok/$f" "$H/.grok/hooks/$f"; } \
    || { echo "~/.grok/hooks/$f is missing, a symlink or stale; run bootstrap.sh" >&2; exit 1; }
done
test -x "$H/.grok/hooks/delegate-gate.sh"
test -r "$H/.agents/skills/using-skill-guide/SKILL.md"
command -v jq >/dev/null

python3 - "$H" <<'PY'
from __future__ import annotations

import importlib.util
import json
import subprocess
import sys
import tempfile
from pathlib import Path


home = Path(sys.argv[1])
standards = home / "ai-standards"
skills = home / ".agents" / "skills"
cursor = home / ".cursor"

required_skills = {
    "add-pr-comments",
    "blast-radius",
    "commit-authoring",
    "contract-design",
    "cursor-delegate",
    "dart-flutter-engineering",
    "delivery-engineering",
    "explain",
    "go-engineering",
    "golang-concurrency",
    "golang-context",
    "golang-error-handling",
    "golang-testing",
    "homes-flutter",
    "homes-git",
    "homes-js-ts",
    "js-ts-engineering",
    "meta-react-native",
    "mongo-aggregations",
    "pr-authoring",
    "pr-feedback",
    "pr-feedback-fix",
    "pr-feedback-resolve",
    "pr-review",
    "pr-review-and-comment",
    "python-engineering",
    "react-native",
    "rust-engineering",
    "schema-design",
    "security-hardening",
    "self-review",
    "service-reliability",
    "system-design",
    "systematic-debugging",
    "terraform-engineering",
    "test-first",
    "ts-correctness",
    "unslop",
    "using-skill-guide",
    "vercel-react-native",
    "verification-before-completion",
}

canonical = (standards / "AGENTS.md").resolve()
for target in (
    home / ".codex" / "AGENTS.md",
    home / ".grok" / "AGENTS.md",
):
    assert target.resolve() == canonical, f"wrong canonical policy: {target}"

import tomllib

grok_source = standards / "grok"
gate_config = json.loads((grok_source / "delegate-gate.json").read_text())
(gate_group,) = gate_config["hooks"]["PreToolUse"]
assert gate_group["matcher"] == "Shell", "delegate-gate must match Grok's shell tool"
assert gate_group["hooks"][0]["failClosed"] is True, "delegate-gate must fail closed"
profile = tomllib.loads((grok_source / "sandbox.toml").read_text())["profiles"]["cursor-delegate"]
live_sandbox = home / ".grok" / "sandbox.toml"
live = tomllib.loads(live_sandbox.read_text()) if live_sandbox.exists() else {}
assert live.get("profiles", {}).get("cursor-delegate") == profile, (
    "~/.grok/sandbox.toml lacks the current cursor-delegate profile; copy it from "
    "ai-standards/grok/sandbox.toml"
)

core = canonical.read_text()
for required in (
    "Checkout placement",
    "Plan, then implement",
    "Scope and impact",
    "Commits",
    "Pull requests",
    "No special token or final-line syntax is needed",
    "Waiting to commit with the message above.",
    "Waiting to open the PR with the title/body above.",
    "Waiting to post N inline comment(s) on",
):
    assert required in core, f"missing standard: {required}"
assert "gooo" not in core
assert "last non-empty line" not in core

found = {path.parent.name for path in skills.glob("*/SKILL.md")}
assert not required_skills - found, f"missing skills: {sorted(required_skills - found)}"
for path in [
    standards / "AGENTS.md",
    standards / "README.md",
    standards / "cursor-user-rules.md",
    *(skills / name / "SKILL.md" for name in required_skills),
]:
    content = path.read_text()
    assert "\u2014" not in content and "\u2013" not in content, f"dash found: {path}"

for name in required_skills:
    path = skills / name / "SKILL.md"
    lines = path.read_text().splitlines()
    assert lines[0] == "---", f"missing frontmatter: {path}"
    end = lines.index("---", 1)
    frontmatter = "\n".join(lines[1:end])
    assert f"name: {name}" in frontmatter, f"name mismatch: {path}"
    assert "description:" in frontmatter, f"missing description: {path}"
    assert "disable-model-invocation:" not in frontmatter, (
        f"personal skills must retain default automatic invocation: {path}"
    )
    legacy = cursor / "skills" / name
    assert not (legacy.is_symlink() and not legacy.exists()), f"broken skill link: {legacy}"
    native = home / ".claude" / "skills" / name
    assert native.resolve() == path.parent.resolve(), f"wrong skill link: {native}"

guide = (skills / "using-skill-guide" / "SKILL.md").read_text()
assert "Checkout gate" not in guide
assert "`systematic-debugging`" in guide
assert "`verification-before-completion`" in guide
assert "`security-hardening`" in guide
for name in (
    "go-engineering",
    "golang-concurrency",
    "golang-context",
    "golang-error-handling",
    "golang-testing",
    "test-first",
    "explain",
    "ts-correctness",
    "service-reliability",
    "delivery-engineering",
    "rust-best-practices",
    "rust-review",
    "rust-port",
):
    assert f"`{name}`" in guide, f"missing skill route: {name}"
for name in ("rust-best-practices", "rust-review", "rust-port"):
    installed = skills / name
    if installed.exists():
        native = home / ".claude" / "skills" / name
        assert native.resolve() == installed.resolve(), (
            f"wrong or broken Claude link for {name}: {native}"
        )
homes_git = (skills / "homes-git" / "SKILL.md").read_text()
assert "Checkout gate" not in homes_git
assert "~/workspace/worktrees/<repo>/<name>/" in homes_git
assert "~/workspace/homes/worktrees/" not in homes_git

config = json.loads((cursor / "hooks.json").read_text())
hooks = config["hooks"]
assert "beforeSubmitPrompt" not in hooks
assert [item["command"] for item in hooks["stop"]] == ["./hooks/verify-turn.sh stop"]
assert hooks["stop"][0].get("loop_limit") == 1
assert "./hooks/verify-turn.sh start" in [item["command"] for item in hooks["sessionStart"]]
assert not any("orca" in json.dumps(items).lower() for items in hooks.values()), "third-party hook in tracked Cursor config"
review_brief = skills / "self-review" / "references" / "independent-review.md"
assert review_brief.is_file(), "self-review independent review brief is missing"
assert "—" not in review_brief.read_text(), f"dash found: {review_brief}"
assert not any("gate-edit.sh" in item.get("command", "") for item in hooks["preToolUse"])
for event in ("beforeShellExecution", "beforeMCPExecution", "beforeReadFile"):
    assert hooks[event] and all(item.get("failClosed") is True for item in hooks[event])
assert hooks["beforeShellExecution"][0]["command"] == "./hooks/gate-shell.sh"
assert hooks["beforeMCPExecution"][0]["command"] == "./hooks/gate-mcp.sh"
assert hooks["beforeReadFile"][0]["command"] == "./hooks/gate-read.sh"
assert any("strip-cursor-attribution.sh" in item["command"] for item in hooks["preToolUse"])
rtk_cursor = [item for item in hooks["preToolUse"] if item.get("command") == "rtk hook cursor"]
assert rtk_cursor == [{"command": "rtk hook cursor", "matcher": "Shell"}]
assert all(
    item.get("failClosed") is True
    for item in hooks["preToolUse"]
    if item.get("command") != "rtk hook cursor"
)
claude_md = home / ".claude" / "CLAUDE.md"
assert "@RTK.md" in claude_md.read_text()
rtk_md = home / ".claude" / "RTK.md"
package_rtk = standards.resolve().parent / ".claude" / "RTK.md"
assert rtk_md.is_symlink() and rtk_md.resolve() == package_rtk.resolve()
assert "\u2014" not in rtk_md.read_text() and "\u2013" not in rtk_md.read_text()

injected = subprocess.check_output(
    [str(cursor / "hooks" / "inject-standards.sh")],
    input="{}",
    text=True,
)
context = json.loads(injected)["additional_context"]
assert "Plan, then implement" in context
assert "gooo" not in context

spec = importlib.util.spec_from_file_location("agent_hooks", standards / "install-agent-hooks.py")
assert spec is not None and spec.loader is not None
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

with tempfile.TemporaryDirectory(prefix="agent-hooks-check-") as directory:
    fixture = Path(directory) / "settings.json"
    fixture.write_text(json.dumps({"hooks": {
        "UserPromptSubmit": [{"hooks": [
            {"command": module.command("claude", "prompt")},
            {"command": "third-party prompt"},
        ]}],
        "PreToolUse": [
            {"hooks": [{"command": module.command("claude", "tool")}]},
            {"hooks": [{"command": "third-party tool"}]},
        ],
        "Stop": [{"hooks": [
            {"command": module.command("claude", "lock")},
            {"command": "third-party stop"},
        ]}],
    }}))
    assert module.reconcile("claude", fixture)
    assert not module.reconcile("claude", fixture)
    kept = json.loads(fixture.read_text())["hooks"]
    assert kept["UserPromptSubmit"][0]["hooks"] == [{"command": "third-party prompt"}]
    assert kept["PreToolUse"][0] == {"hooks": [{"command": "third-party tool"}]}
    assert kept["PreToolUse"][1] == {
        "matcher": "Bash",
        "hooks": [{"type": "command", "command": module.rtk_command("claude")}],
    }
    assert kept["Stop"][0]["hooks"] == [{"command": "third-party stop"}]
    for event, verify_event, _ in module.VERIFY_EVENTS:
        handlers = [handler for group in kept[event] for handler in group["hooks"]]
        assert handlers[-1]["command"] == module.verify_command("claude", verify_event)

    source = Path(directory) / "source"
    (source / "example").mkdir(parents=True)
    (source / "example" / "SKILL.md").write_text("example")
    native = Path(directory) / "native"
    assert module.link_skills(source, [native]) == 1
    assert (native / "example").resolve() == (source / "example").resolve()
    assert module.link_skills(source, [native]) == 0
    conflict = Path(directory) / "conflict"
    (conflict / "example").mkdir(parents=True)
    untouched = Path(directory) / "untouched"
    try:
        module.link_skills(source, [untouched, conflict])
    except ValueError:
        pass
    else:
        raise AssertionError("installer replaced an unrelated skill")
    assert not untouched.exists(), "partial installation before conflict detection"

for product in ("claude", "codex"):
    live = json.loads((home / f".{product}" / ("settings.json" if product == "claude" else "hooks.json")).read_text())
    commands = [
        handler["command"]
        for groups in live.get("hooks", {}).values()
        for group in groups
        for handler in group.get("hooks", [])
        if isinstance(handler, dict) and "command" in handler
    ]
    for event in ("prompt", "tool", "lock"):
        assert module.command(product, event) not in commands, f"legacy {product} gate remains"
    for event in ("start", "stop"):
        assert module.verify_command(product, event) in commands, f"{product} verify hook missing; run install-agent-hooks.py"
    assert module.rtk_command(product) in commands, f"{product} rtk hook missing; run install-agent-hooks.py"
    expected_delegate = product == "claude"
    assert (module.DELEGATE_CONTEXT in commands) == expected_delegate, (
        f"{product} cursor-delegate context hook mismatch; run install-agent-hooks.py"
    )

def hook_decision(name: str, payload: str) -> str:
    result = subprocess.run(
        [str(cursor / "hooks" / name)],
        input=payload,
        text=True,
        capture_output=True,
        check=False,
    )
    assert result.returncode == 0, result.stderr
    return json.loads(result.stdout)["permission"]

def shell(command: str) -> str:
    return hook_decision("gate-shell.sh", json.dumps({"command": command}))

assert shell("touch local.txt") == "allow"
assert shell("git reset --hard") == "deny"
assert shell("rm -rf /") == "deny"
assert shell("rm -rf docs/ripple") == "ask"
assert shell("git commit -m change") == "ask"
assert shell("git commit -m change --trailer Co-authored-by: Cursor <agent@cursor.com>") == "deny"
assert shell("cat .env") == "ask"
assert hook_decision("gate-shell.sh", "{") == "deny"
assert hook_decision("gate-mcp.sh", json.dumps({"tool_name": "list_issues"})) == "allow"
assert hook_decision("gate-mcp.sh", json.dumps({"tool_name": "update_issue"})) == "ask"
assert hook_decision("gate-mcp.sh", "{") == "deny"
assert hook_decision("gate-read.sh", json.dumps({"file_path": ".env"})) == "deny"
assert hook_decision("gate-read.sh", json.dumps({"file_path": ".env.example"})) == "allow"

sanitized = subprocess.check_output(
    ["bash", str(cursor / "hooks" / "strip-cursor-attribution.sh")],
    input=json.dumps({"tool_input": {
        "command": "git commit -m change Co-authored-by: Cursor <cursoragent@cursor.com>",
        "working_directory": "/tmp/example",
    }}),
    text=True,
)
updated = json.loads(sanitized)["updated_input"]
assert "cursoragent@cursor.com" not in updated["command"]
assert updated["working_directory"] == "/tmp/example"

print("OK")
PY

python3 -B "$H/ai-standards/hook-safety.test.py"
python3 -B "$H/ai-standards/verify-turn.test.py"
python3 -B "$H/ai-standards/cursor-delegate.test.py"
