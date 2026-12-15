---
name: notes-placement
description: Decide where a note, plan, research write-up, checklist, runbook, or draft goes (Obsidian vault or a repo's docs) and how to open it. Use when a task asks for such a document, or when Rudra asks to open or show a note.
---

# Notes placement

Rudra's notes vault is `~/Obsidian`. When a task asks for a note, plan,
research write-up, checklist, runbook, or draft that one repo does not own,
write it there:

- Unsorted or unsure: `Inbox/`. Work notes: `Work/<area>/`. Learning:
  `Learning/`. Tech references: `Reference/`. Use `[[wikilinks]]`.
- Repo docs appear in the vault as `Repos/<name>/`, symlinks to each repo's
  `docs/`. Edit through the real repo path and never keep a second copy.
- A document goes in a repo's `docs/` only when it is specific to that
  project and should ship or be reviewed with its code (specs, contracts,
  ADRs, handoffs). Repository instructions decide; follow them first.
- Never write credentials, tokens, connection strings, or private commands to
  the vault outside `Private/`, and never to a repo. `Private/` is git-ignored
  and local only; do not read or quote it unless asked.
- Do not commit or push the vault. It auto-commits locally and push is manual.
- When Rudra asks to open or show a note, open it in Obsidian with the
  `obsidian` CLI or an `obsidian://open?vault=Obsidian&file=<path>` link, not
  an editor. `md` is an interactive shell function and is not available to
  agents.
- Do not rename, move, or delete existing vault notes unless asked.

This skill says where a document goes. It does not authorize writing
documents the task did not ask for.
