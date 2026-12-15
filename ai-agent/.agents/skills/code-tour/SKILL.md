---
name: code-tour
description: Walk Rudra through one real flow in a codebase end to end (a request, job, event, or screen) to learn how the system works, with file:line stops, a diagram, and questions that check understanding. Read-only. Use when Rudra asks to understand, onboard onto, or learn how a feature or service works, not to change it.
---

# Code tour

Read-only. A tour explains what exists; it does not suggest refactors unless
asked.

## Plan the route

1. Agree on one flow and its trigger ("POST /visitors creates a visitor and
   notifies the guard"). If the request is wider, propose two or three flows
   and let Rudra pick.
2. Find the entry point and follow the real call path: route or handler,
   validation, service or domain logic, data access, side effects (queues,
   events, push), and the response. Use the Explore agent for a wide search;
   read the files yourself for the stops you show.

## Give the tour

1. **Map first.** One diagram of the whole flow, boxes with `file` names and
   arrows labeled with verbs, as in `explain`.
2. **Stops.** Five to ten stops, each `path:line` plus two or three lines:
   what happens here, which contract or invariant it holds, and what would
   break if it changed. Quote only the lines that matter.
3. **Edges.** Where the flow can fail, retry, or run twice, and how the code
   handles it (or does not).
4. **Bridge.** Relate the design to something Rudra knows, and say where the
   analogy fails.
5. **Check.** Two questions Rudra should be able to answer now ("where would
   you add rate limiting?", "what happens if the push fails?"). Answer them
   when asked.

Mark anything inferred rather than read. Do not run code that writes data or
calls external services.

## Save

Offer in one line to save the tour as a note. Follow `notes-placement`: a tour
of one repository belongs in that repo's `docs/` only if the repo wants it;
otherwise `~/Obsidian/Learning/` or `Work/<area>/`.
