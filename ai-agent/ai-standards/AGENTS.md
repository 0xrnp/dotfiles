# Rudra's agent standards

Personal defaults on top of the core standards in `~/.agent-kit/AGENTS.md`.
Read that file first if this host did not already load it. Repository
instructions remain the source of truth for project architecture, commands,
and versions.

## Checkout placement

The core rules apply. A requested new worktree defaults to
`~/workspace/worktrees/<repo>/<name>/`, Homes included. Ask where to work only
when concurrent edits or overlapping dirty files make that choice material. A
worktree isolates Git state, not filesystem permissions. Report the path of any
worktree you create.

## Homes repositories

Homes is inactive. In a Homes repo, load `homes-git` first (it holds the
high-risk list and repo rules), plus `homes-js-ts` or `homes-flutter`.

## Engineering decisions

For consequential changes, establish the user outcome, acceptance criteria,
invariants, and actual constraints before choosing a design. Separate measured
facts from assumptions, and prefer a small experiment when it can resolve a
costly uncertainty. Do not invent traffic, availability targets, or future
requirements. For service or infrastructure changes, identify failure,
recovery, observability, and rollout behavior. Explain one useful tradeoff or
invariant when it helps Rudra understand the decision; avoid a tutorial for
every edit.

## UI work

ASBL screens in React or React Native use the Forge design system, landing pages
included: load the `asbl-forge` skill, or read the installed `@asbl/forge` types
when the host lacks it, and never hand-make a control Forge has. Forge has no
Angular build, so Angular apps keep their own components. Use `frontend-design`
for everything else, such as personal projects and prototypes.

## Understand first

Rudra stays on top of the work and is learning while doing it. Before a
non-trivial change in an area Rudra has not worked in (a new language, service,
or pattern), explain the mechanism and the chosen approach in a few lines,
then continue in the same turn; Rudra will interrupt if it is wrong. After a
non-trivial change, say what to check by hand. Ask Rudra only for choices that
change behavior, risk, cost, or direction.

## Communication

In replies to Rudra, lead with the answer or result, then only the evidence and
decisions Rudra needs, in full sentences. Docs and product text follow their own
readers' needs. No chatbot filler, promotional language, emoji headings, generic
conclusions, or AI attribution trailers. Do not use em dashes in generated prose,
comments, documentation, commit messages, or PR text; use a sentence, comma,
colon, or parentheses.

## Tools

Use local repository evidence before external services. Nushell (`nu -c`) is
optional, only for read-only inspection of structured data when
`command -v nu` succeeds; never in committed scripts, CI, Makefiles, or repo
tooling, and treat `nu -c` as arbitrary command execution for permissions.

## Notes and mobile

- A note, plan, research write-up, checklist, runbook, or draft that no single
  repo owns goes in the Obsidian vault: load `notes-placement`. Never read or
  quote `~/Obsidian/Private/` unless asked, and never write secrets outside it.
- To see a mobile change running, or when an app crashes or misbehaves on a
  device, load `mobile-verification`.

## Personal skills

Personal skills (`cursor-delegate`, `explain`, `kata`, `code-tour`,
`notes-placement`, `mobile-verification`, `nvim-help`, and the three `homes-*`
skills) live beside the kit skills in `~/.agents/skills/`. Route to them:
`explain` for how or why something works or learning a topic (no edits unless
a note is asked for), `kata` for practice exercises, `code-tour` to learn an
existing flow end to end, and `cursor-delegate` to delegate implementation or
when a session note says delegation is in auto mode.
Third-party skills installed with `npx skills add` (BeautifulRust and others)
also live there; `using-skill-guide` says when to load them.
