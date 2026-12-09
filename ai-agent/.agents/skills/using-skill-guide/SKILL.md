---
name: using-skill-guide
description: Routes work to the smallest relevant set of personal skills. Use before non-question work when no skill was named.
---

# Using skill guide

Read this first when Rudra did not name a skill and the request is not only a
question. Read repository instructions before personal skills.

Personal skills live in `~/.agents/skills/<name>/SKILL.md`. Project skills and
repository code remain authoritative.

## Route by task

| Situation | Read |
|---|---|
| Status, lookup, or yes/no question | Nothing. Answer without editing. |
| How or why something works, a difference between two things, or learning a topic | `explain`; no edits to repositories, notes, or config unless Rudra asks for a note |
| Rudra named a skill | That skill, plus other skills only for distinct risks in the task |
| Existing behavior, shared code, or "what else breaks" | `blast-radius` |
| Stored shape, collection, table, field, index, or migration | `schema-design` |
| API, DTO, event, CLI, module, or public type contract | `contract-design` |
| New subsystem, cross-service flow, reliability, scale, or architecture | `system-design` |
| Mongo aggregation or list/dashboard query | `mongo-aggregations` |
| Rust, `.rs`, `Cargo.toml`, or toolchains | `rust-engineering`, then `rust-best-practices` |
| Review or idiomatic cleanup of existing Rust | `rust-engineering`, `rust-review`, and `rust-best-practices` |
| Port or rewrite C, C++, Python, Go, JavaScript, or TypeScript into Rust | `rust-engineering`, `rust-port`, and `rust-best-practices` |
| Go, `.go`, `go.mod`, `go.work`, or Go failures | `go-engineering`, plus the matching skill below |
| Go goroutines, channels, mutexes, pools, or concurrent shutdown | `golang-concurrency` |
| Go error creation, wrapping, checks, or error logging | `golang-error-handling` |
| Go `context.Context`, cancel, or deadlines | `golang-context` |
| Go tests | `golang-testing` |
| Request/worker lifecycle, queues, retries, overload, or recovery | `service-reliability` |
| CI, container builds, artifact promotion, rollout, or rollback | `delivery-engineering` |
| Python, `.py`, `pyproject.toml`, FastAPI, or Pydantic | `python-engineering` |
| Terraform, HCL, state, providers, or modules | `terraform-engineering` |
| Dart or Flutter outside Homes | `dart-flutter-engineering` |
| JavaScript or TypeScript | `js-ts-engineering` and `ts-correctness` when behavior, types, async work, or object merges change; add `homes-js-ts` in Homes API, web, or lambdas |
| React Native or Expo | `react-native`, `meta-react-native`, `vercel-react-native`, and `js-ts-engineering` |
| Homes Dart/Flutter apps and packages | `homes-flutter` and `homes-git` |
| Homes API, Angular, or Node lambdas | `homes-js-ts` and `homes-git` |
| Branch, worktree, or ticket in Homes | `homes-git` |
| Commit drafting, creation, or amend | `commit-authoring`; in Homes also `homes-git` |
| PR drafting, preview, creation, or update | `pr-authoring`; in Homes also `homes-git` |
| Review comments on Rudra's own Bitbucket PR, report only | `pr-feedback` |
| Fix comments on Rudra's own PR (local edits only) | `pr-feedback-fix` |
| Reply to and resolve comments on Rudra's own PR after fixes are pushed | `pr-feedback-resolve` |
| Review someone else's Bitbucket PR (read-only) | `pr-review`; stack/domain skills as needed |
| Review and post Bitbucket PR comments in one step | `pr-review-and-comment` |
| Post finalized Bitbucket PR comments after discussion | `add-pr-comments` |
| Delegate implementation to Cursor, or a session note says delegation is in auto mode | `cursor-delegate` |
| Docs, skill text, or other user-facing prose | `unslop` |
| Tests fail, builds break, or behavior is wrong | `systematic-debugging` |
| Reproducible bug fix, or new behavior with clear acceptance criteria | `test-first`; when the cause is unknown, `systematic-debugging` through root cause first |
| About to claim done on non-trivial code | `verification-before-completion` then `self-review` |
| Auth, input, tenancy, payments, or external trust boundaries | `security-hardening` |
| Before finishing non-trivial or multi-file code | `self-review`, including its independent pass for multi-file or high-risk diffs |
| A stop hook reports failed checks or asks for review | `verification-before-completion` and `self-review` |
| A repository has a narrower matching skill | That project skill |

Read multiple skills only when the task genuinely crosses concerns. A new
persisted API field may need `schema-design`, `contract-design`, and one
language skill. A one-line rename does not. Rust loads both `rust-engineering`
and `rust-best-practices` even for a small edit.

## Rules

- Load a skill through the host's skill tool when it has one; otherwise read
  the file. Load it before writing code, not after.
- Read the current file. Do not recall an older version.
- Do not announce skill loading unless it changes a decision.
- Skills guide work. They do not authorize edits or external writes.
- Repo > skill > memory. Do not invent APIs or approaches.
- For Rust, always read `rust-engineering` before `rust-best-practices`,
  `rust-review`, or `rust-port`. Repository instructions and `rust-engineering`
  own edition, MSRV, features, public APIs, and dependencies.
  `rust-best-practices`, `rust-review`, and `rust-port` are the external
  BeautifulRust skills. Load each one only when its `SKILL.md` is present under
  `~/.agents/skills`.
- If no skill fits, use `~/ai-standards/AGENTS.md` and repository evidence.
- Use the checkout supplied by the user or host. For Homes-specific paths,
  branches, and ticket rules, read `homes-git`.
