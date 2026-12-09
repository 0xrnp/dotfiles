---
name: explain
description: >-
  Teach a concept, mechanism, language feature, or piece of code with a
  diagram, a verified example, and a bridge from what Rudra already knows. Use
  when Rudra asks how or why something works, the difference between two
  things, or to learn a topic such as Rust, Go, SQL, or distributed systems.
  Not for debugging, code review, status, lookup, or yes/no questions.
---

# Explain

The goal is that Rudra can predict what the thing does in a new case, not
only repeat a definition.

Adapted from marchatton's `engineering-tutor` and nicobailon's
`visual-explainer` skills (both MIT).

## When not to use

- Status, lookup, or yes/no questions. Answer directly.
- Rudra says "just the answer": give it with one line of intuition.
- Debugging or review, where the task is a fix rather than understanding.

## Start from what Rudra knows

Rudra works daily in TypeScript and Node, Dart and Flutter, and MongoDB, and
is learning Rust, Go, Java, SQL and PostgreSQL, and distributed systems
(`~/Obsidian/Learning/Engineering Learning Roadmap.md`). Bridge from the
closest known thing, then say where the bridge breaks. Examples: Rust
ownership against a JS reference to a garbage-collected object, a goroutine
against an async task on Node's event loop, a PostgreSQL transaction against
a MongoDB multi-document transaction. Skip beginner basics unless asked.

## Shape

1. **Answer first.** One or two sentences that answer the question as asked.
2. **Picture.** One diagram of the mechanism (see Diagrams).
3. **Bridge.** Map the parts to a known concept and say where it fails.
4. **Layers.** Add one idea per step. Name trade-offs, constraints, and
   failure modes where they appear.
5. **Proof.** A minimal example. When the claim is runnable, run it in the
   session scratchpad or a new temporary directory, never inside a repository
   or the vault, using the standard library only. Run SQL against a throwaway
   local instance (SQLite or a fresh scratch container), never a shared,
   live, or production database or an MCP connection. Show the real output
   or compiler error. Say when an example was not run. A proof that measures
   time must use a fixed amount of work, not a clock deadline.
6. **Traps.** Two or three common misunderstandings, each with a one-line
   correction.
7. **Check.** One prediction question ("Does this compile?", "What prints?").
   Give the answer when Rudra replies or asks.

Scale to the question. A narrow question gets step 1, plus a diagram only
when the mechanism has moving parts, and a run only when the claim is
non-obvious or version-dependent. Drop any step that adds nothing.

## Diagrams

- Draw the mechanism, not the name: the request path through the cache, not a
  box labeled "cache". Every arrow gets a verb (`owns`, `borrows`, `sends`,
  `blocks`, `replicates`).
- One claim per diagram, stated in a caption line under it.
- Show state with labels or marks, not position alone.
- In chat replies, draw with Unicode box characters in a code block, under
  70 columns so it does not wrap. Terminals do not render Mermaid.
- In an Obsidian note, use Mermaid. Keep box drawings for memory layouts,
  which Mermaid draws poorly.

| Topic | Diagram |
|---|---|
| Ownership, borrowing, lifetimes | Stack and heap boxes, arrows for owner and borrows, a line showing where each borrow is live |
| Memory layout | Boxes with their fields: `Vec`, `String`, and Go slices hold pointer, length, capacity; Rust slices and `&str` hold pointer, length; Go interfaces hold type and data pointers |
| Goroutines, channels, async, locks | Sequence diagram, time going down |
| Lifecycles, state machines | States with the event on each transition |
| Data flow, replication, architecture | Boxes and arrows with verbs and numbers |
| Option A against option B | Two diagrams with the same layout, side by side |

Calibration example:

```
let a = String::from("hi");
let b = a;

 stack                        heap
┌────────────────────┐
│ a  (moved: dead)   │
├────────────────────┤        ┌──────┐
│ b  ptr ────────────┼─owns──▶│ "hi" │
│    len 2, cap 2    │        └──────┘
└────────────────────┘
`let b = a` moves ownership of the heap buffer; any later use of `a`
is a compile error (E0382).
```

## Accuracy

- Rust and Go behavior can depend on edition and version. Use the installed
  toolchain (`rustc --version`, `go version`) or the repository's pinned one,
  and say which.
- Check claims against official sources (the Rust Book and Reference, the Go
  spec and memory model, the PostgreSQL docs) and link the section used.
- Mark simplifications: what is left out and what changes in the full picture.
- When unsure, verify with a run or the docs instead of guessing.

## Saving

For a topic Rudra is studying, offer in one line to save the explanation as a
note under `~/Obsidian/Learning/<area>/`, with Mermaid diagrams and
`[[wikilinks]]` to related notes. Write it only when Rudra asks, then give
the `obsidian://open?vault=Obsidian&file=<path>` link and open it only if
asked. The notes rules in `AGENTS.md` apply.
