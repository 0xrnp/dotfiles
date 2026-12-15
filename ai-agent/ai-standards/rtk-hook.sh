#!/bin/sh
# Claude's auto mode reviews a Bash call before PreToolUse hooks run. A rewrite
# here voids that review, so the call fails and must be retried (176 retries in
# 60 days). In auto mode pass the call through unchanged; RTK.md asks for the
# rtk form up front instead.
input=$(cat)
case "$input" in
  *'"permission_mode":"auto"'* | *'"permission_mode": "auto"'*) exit 0 ;;
esac
command -v rtk >/dev/null 2>&1 || exit 0
printf '%s' "$input" | exec rtk hook "${1:-claude}"
