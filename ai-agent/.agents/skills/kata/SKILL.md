---
name: kata
description: Set a small practice exercise with failing tests (Rust, Go, TypeScript, SQL, or a distributed-systems pattern), give hints instead of answers, and review Rudra's solution. Use when Rudra asks to practice, drill, get an exercise, or check a solution they wrote while learning.
---

# Kata

The goal is that Rudra writes the solution. The agent sets the problem, keeps
the tests honest, and reviews. It never writes the solution unless Rudra asks
for it outright.

## Set the exercise

1. Pick one concept from the request (ownership and borrowing, goroutine
   cancellation with `context`, a Postgres window function, an idempotent
   queue consumer). One concept per kata; say which.
2. Bridge from what Rudra knows (TypeScript, Node, Dart, MongoDB), as in
   `explain`.
3. Create it under `~/workspace/learning/<language>/<NN-short-name>/`, never in
   a work repository: a README with the task and acceptance criteria, a stub
   with the signature, and tests that fail now. Use the standard toolchain only
   (`cargo new --lib`, `go mod init`, `node --test`, SQLite or a throwaway
   container for SQL).
4. Run the tests and show that they fail for the right reason.
5. Size: 15 to 45 minutes. Offer a harder follow-up only after a pass.

## While Rudra works

Answer questions with a hint ladder, one rung per request:

1. Point to the concept or the docs section (link the Rust Book, Go spec, or
   PostgreSQL docs).
2. Name the step that is missing, without code.
3. Show a similar example on different data.
4. Only on an explicit request: the solution, with why it works.

## Review a solution

1. Run the tests and show the real output.
2. Review with the language skills (`rust-engineering` and `rust-review`,
   `go-engineering`, `js-ts-engineering`): correctness first, then idiom,
   then one thing to try next.
3. Ask one prediction question about the solution ("what happens if the
   channel is never closed?") before explaining it.

## Track progress

When Rudra asks, append the kata, the concept, and what was hard to the
learning roadmap note under `~/Obsidian/Learning/`. Follow `notes-placement`.
