---
name: cursor-delegate
description: Delegate a scoped implementation task to the Grok Build CLI (formerly the Cursor CLI), then gate, review and apply the result. Use when Rudra asks to delegate to Cursor or Grok, or when a session note says delegation is in auto mode and the task fits.
---

# Cursor delegate

The delegate runs Grok Build (`grok-as`, which replaced the Cursor CLI) with
the configured Cursor key. "Cursor" below means that delegated agent.

Claude stays the planner and reviewer. Cursor only types. Nothing Cursor writes
counts as done until Claude accepts it to the same standard as Claude's own code.

## Before anything

Run `cursor-delegate status`. If the mode is `off`, do the work yourself and do
not delegate, even if asked; tell Rudra to run `cursor-delegate manual`.

- `manual`: delegate only when Rudra asks for this task.
- `auto`: delegate tasks that fit below; say in one line that you are delegating.

Use the configured account and model. Use another account or model only when
Rudra names it. Third-party models (Claude, GPT, Gemini, Kimi and others) bill
team credit at list price; Composer and Grok use Cursor's pool. Never switch
accounts because one failed; report and ask.

## Fit

Delegate: changes that follow an existing pattern, mechanical edits across
files, tests for behavior already specified, boilerplate with a check that
proves it.

Do yourself: unclear requirements, design, debugging an unknown cause, schema
or public contract changes, security and auth, anything smaller than its brief.
Never delegate Homes high-risk areas: tenant `project` scope, visitors, gates,
SOS, CallKit, payments, Razorpay, Shorebird, live operations.

## Workflow

1. Investigate first, as you would before editing: instructions, callers,
   contracts, tests, nearest example. Load the stack skills for the repo.
2. `cursor-delegate prepare <repo> --name <short-name>`. It creates
   `~/workspace/worktrees/<repo>/delegate-<name>` on a throwaway branch and
   copies uncommitted work. Grok's `cursor-delegate` sandbox profile allows
   writes only to the worktree, temp dirs and parts of `~/.grok`, and hides
   credentials. macOS cannot block its network, so only the brief forbids
   network use: install dependencies in that worktree yourself if checks
   need them.
3. Write the brief to a scratch file (template below).
4. `cursor-delegate run <name> --brief <file> --allow <path> [--allow ...]`.
   Paths are exact files, `dir/` prefixes or globs. Build, lint, lockfile,
   CI and agent files must be named exactly. Run it in the background with a
   long timeout; do not edit the worktree while it runs.
5. Read the JSON. Exit 3: Cursor failed or timed out; report `cursor_report`.
   Exit 4: gate violations; treat them as a failed attempt. Shared git state
   violations (refs, config, hooks) stay on the run until Rudra clears them
   with `check --accept-state` in his terminal; show them to him and never
   try to clear them yourself.
6. Review `cursor-delegate diff <name>` fully. Run the repository's real checks
   in the worktree yourself. Cursor's own claims about tests do not count.
7. Retry at most twice with `run <name> --brief <findings file>` (it resumes
   the same Cursor chat). Findings must be specific: file, problem, required fix.
   After that, or on any design problem, finish the work yourself in the worktree.
8. When the change meets the review bar, `cursor-delegate check <name>`, then
   `cursor-delegate apply <name>`. It applies as uncommitted edits and refuses
   if the checked tree changed or the checkout moved.
9. `cursor-delegate cleanup <name>` (add `--discard` for unapplied work).
   Then follow normal definition of done in the original checkout, including
   `self-review` for multi-file changes.

## Brief template

```
Goal: <one sentence, the user-visible outcome>
Context: <files and the existing example to copy, with paths>
Steps: <numbered, concrete>
Callers and contracts that must keep working: <list>
Out of scope: <what not to touch>
Done when: <checks to run and the expected result>
```

The script adds a header with the non-interactive rules and the allow list.

## Review bar

Accept only what you would accept had you written it: callers and contracts in
the brief are handled, errors and edge cases are covered, code matches nearby
style, no dead code or speculative additions, tests assert behavior. If the gate
passes but the code is weak, do not apply it.

## Report

Tell Rudra: account and model used, attempts, what you changed after Cursor,
checks you ran, and whether the task was applied or discarded.
