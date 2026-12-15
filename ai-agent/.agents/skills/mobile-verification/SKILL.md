---
name: mobile-verification
description: Run a mobile app on a simulator or emulator with the lazymobile tools to see a change working, or to check the screen, logs, and crash report when an app crashes or misbehaves. Use for Flutter, React Native, or Expo changes that should be seen running.
---

# Mobile verification

When a change to a mobile app should be seen running, or an app crashes or
misbehaves on a device, use the lazymobile MCP tools: run the app, then check
the screen, logs, and crash report. Tapping and typing work on Android
emulators only. If the tools are unavailable, say so and use the `lazymobile`
CLI or the project's own commands.

- Use the repository's run command, flavor, and flags, pointed at a dev or
  staging backend. If the target backend is unclear or is production, ask
  before running the app.
- Use a simulator or emulator. Use a physical phone only when Rudra names it.
- Ask before tapping through actions with real effects, such as payments, SOS,
  visitor, or gate actions.
- Logs and screenshots enter the model context. Read only what the task needs
  and do not repeat tokens or personal data.

## Reporting lazymobile problems

If a lazymobile tool or command fails, behaves wrongly, is confusing, or lacks
something the task needed, record it in `~/Obsidian/Inbox/lazymobile-issues.md`.
This write is allowed without being asked. Update a matching entry instead of
adding a duplicate. Follow the fields at the top of that file. Leave out app and
company names, app and device IDs, tokens, personal data, log contents, and
screenshots. Do not log bugs in the app under test and do not open GitHub
issues. Mention the entry in the final reply and carry on with the task. If the
write is blocked, put the entry in the reply.
