---
name: test-first
description: >-
  Write a failing test before the production change, prove it fails for the
  intended reason, then make the smallest change that passes. Use for bug fixes
  with a reproducible failure and for new behavior with clear acceptance
  criteria.
---

# Test first

Prove the test can catch the problem before writing the fix. A test written
after the code often passes for the wrong reason.

Adapted from the ECC `tdd-workflow` skill (MIT). Repository test conventions
and language test skills such as `golang-testing` outrank this skill.

## When not to use

- No test harness exists and adding one is outside the request. Use a focused
  reproduction and say so, per `verification-before-completion`.
- Spikes, configuration or copy changes, or behavior no test can observe.
- Trivial edits where an existing test already covers the behavior, or where
  the repository has no meaningful check.
- The cause is unknown. Run `systematic-debugging` through root cause (steps 1
  to 3), then return here: the RED test comes before its Fix step and serves
  as its Guard.

## Process

1. **Find the runner.** Read the manifest, scripts, and CI config for the test
   command. The package manager and test runner can differ (`bun test` is not
   `bun run test`). Run the narrowest target, such as one file or package.
2. **State the behavior.** One sentence per acceptance criterion or bug, in
   terms a caller can observe. Include the failure and boundary cases that
   matter: invalid, empty, duplicate, unauthorized, or concurrent input.
3. **Write the test.** Assert results or side effects through the public
   contract, not private helpers or call order. Follow the nearest existing
   test file's structure and fixtures. Use synthetic data only. If this needs
   a new test file, list it in the plan's files.
4. **RED gate.** Run it. It counts only if it compiled, executed, and failed
   because the behavior is missing or wrong. A typo, missing import, broken
   fixture, or unrelated failure is not RED: fix the test and rerun. A compile
   error counts only when the missing symbol is the behavior being added. If
   an existing test already fails for this reason, that is RED: do not write a
   duplicate. Do not edit production code before RED.
5. **GREEN.** Make the smallest production change that passes. No extra
   options, features, or cleanup.
6. **Refactor while green.** Only in lines this change added or modified, and
   only when it makes the change clearer. Rerun after each step.
7. **Broaden.** Run the surrounding suite or package, then continue with
   `verification-before-completion`.

## Red flags

- The new test passed on its first run. It does not exercise the change, or
  the bug is not where you think: go back to the reproduction.
- Editing the assertion to match what the code currently does.
- Mocking the unit under test, or asserting on mock calls instead of results.
- Computing the expected value with a copy of the implementation's algorithm.
- Letting a coverage number decide which tests to write.

## Commits

Do not create checkpoint commits for RED or GREEN. Commits follow the normal
preview and authorization flow in `commit-authoring`.

## Report

For each behavior: the test, the RED command and failure reason, the GREEN
command and result, and anything that could not be tested first, with why.
