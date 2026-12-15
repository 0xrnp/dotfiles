#!/usr/bin/env bash
# Inject the team and personal standards into every Cursor agent session.
# Fail open: never block session start.
set -u

PRIORITY='PRIORITY: classify the request, inspect evidence, present a file-level plan for non-trivial changes, then implement and verify within the requested scope in the same turn. Ask only for a material user choice or separately authorized action. Repository instructions outrank personal skills.'

python3 - "$PRIORITY" "${HOME}/.agent-kit/AGENTS.md" "${HOME}/ai-standards/AGENTS.md" <<'PY'
import json, sys
from pathlib import Path
priority, *paths = sys.argv[1:]
parts = [priority]
for path in paths:
    try:
        parts.append(Path(path).read_text())
    except OSError:
        pass
print(json.dumps({"additional_context": "\n\n".join(parts)}))
PY
exit 0
