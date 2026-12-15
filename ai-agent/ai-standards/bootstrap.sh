#!/usr/bin/env bash
set -euo pipefail

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
dotfiles_root=$(CDPATH= cd -- "$script_dir/../.." && pwd -P)

command -v stow >/dev/null 2>&1 || {
  printf '%s\n' "GNU Stow is required."
  exit 1
}
command -v python3 >/dev/null 2>&1 || {
  printf '%s\n' "Python 3 is required."
  exit 1
}
command -v jq >/dev/null 2>&1 || {
  printf '%s\n' "jq is required."
  exit 1
}

legacy_cursor_skills=(
  blast-radius homes-flutter homes-git homes-js-ts mongo-aggregations
  react-native schema-design self-review unslop using-skill-guide
)
for skill in "${legacy_cursor_skills[@]}"; do
  legacy="$HOME/.cursor/skills/$skill"
  if [[ -L "$legacy" && ! -e "$legacy" ]]; then
    unlink "$legacy"
  fi
done

# Grok's sandbox refuses a symlinked home, and the policy files below need it.
mkdir -p "$HOME/.grok" "$HOME/.codex"
# A missing target folder would let stow fold it into a link to this repo, and
# agent-kit's install.py would then write skills, agents, and settings inside it.
mkdir -p "$HOME/.agents/skills" "$HOME/.claude" "$HOME/.cursor"
stow --dir="$dotfiles_root" --target="$HOME" --restow ai-agent
# Grok's sandbox refuses symlinked hook files, so these are copied, not stowed.
install -d "$HOME/.grok/hooks"
install -m 644 "$script_dir/grok/delegate-gate.json" "$HOME/.grok/hooks/"
install -m 755 "$script_dir/grok/delegate-gate.sh" "$HOME/.grok/hooks/"
# sandbox.toml may hold Rudra's own profiles, so only an empty one is replaced.
if [[ ! -s "$HOME/.grok/sandbox.toml" ]]; then
  install -m 600 "$script_dir/grok/sandbox.toml" "$HOME/.grok/sandbox.toml"
fi
# Kit skills, subagents, and Claude's verify-turn hooks come from agent-kit.
kit="${AGENT_KIT_DIR:-$HOME/self/github/agent-kit}"
[[ -f "$kit/install.py" ]] || {
  printf '%s\n' "agent-kit is missing at $kit; clone it there or set AGENT_KIT_DIR."
  exit 1
}
env -u CLAUDE_CONFIG_DIR python3 "$kit/install.py"
python3 "$HOME/ai-standards/install-agent-hooks.py"
# Codex and Grok have no @import, so each gets one generated file: core policy,
# then the personal overlay. check.sh reports drift; rerun this script to refresh.
for policy in "$HOME/.codex/AGENTS.md" "$HOME/.grok/AGENTS.md"; do
  [[ -L "$policy" ]] && unlink "$policy"
  { cat "$kit/AGENTS.md"; printf '\n'; cat "$script_dir/AGENTS.md"; } > "$policy"
done
"$HOME/ai-standards/check.sh"
