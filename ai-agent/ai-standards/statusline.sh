#!/usr/bin/env bash
# Claude Code status line: model, context used, repo:branch with dirty count, session cost.
# Fields missing from the payload are left out rather than shown as empty.
set -u

input=$(cat)
field() { jq -r "$1 // empty" <<<"$input" 2>/dev/null; }

model=$(field '.model.display_name')
dir=$(field '.workspace.current_dir')
[[ -z $dir ]] && dir=$(field '.cwd')
ctx=$(field '.context_window.used_percentage')
cost=$(field '.cost.total_cost_usd')

parts=()
[[ -n $model ]] && parts+=("$model")
[[ -n $ctx ]] && parts+=("ctx $(printf '%.0f' "$ctx")%")

if [[ -n $dir ]] && branch=$(git -C "$dir" symbolic-ref --short -q HEAD 2>/dev/null || git -C "$dir" rev-parse --short HEAD 2>/dev/null); then
  dirty=$(git -C "$dir" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  repo=$(basename "$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)")
  label="$repo:$branch"
  [[ $dirty != 0 ]] && label+=" ±$dirty"
  parts+=("$label")
elif [[ -n $dir ]]; then
  parts+=("${dir/#$HOME/~}")
fi

[[ -n $cost ]] && parts+=("\$$(printf '%.2f' "$cost")")

out=""
for p in "${parts[@]}"; do out+="${out:+ · }$p"; done
printf '%s' "$out"
