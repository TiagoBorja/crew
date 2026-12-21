---
name: code-review-checklist
description: Checklist for reviewing a diff for correctness, clarity, tests, error handling, naming and size, with severity tags. Use when reviewing a change, self-reviewing before handoff, or writing review findings.
tags: [review, quality]
---

# Code review checklist

## How to review
1. **Independent pass first:** Audit the diff and full changed files before reading existing PR comments or bot threads to avoid anchoring. Reconcile against existing discussion only in a second pass.
2. Understand intent first: read the task, description, commit messages and any requirements folder (skill:intent-review). Decide what the change is supposed to do.
3. Look at the whole diff shape (`--stat`) before the details. Is the size reasonable? Is anything unexpected touched?
4. Read tests first; they state the intended behaviour. Then read the code against them.
5. Run the build and tests when you can (see skill:verification-loop). Review without running is a stated limitation.
6. For medium or large diffs where multiple models are available, dispatch parallel sub-reviewers per skill:multi-model-review and validate single-model findings before including or dismissing them.
7. Report findings with file and line, what is wrong, why it matters, and a suggested fix.

## Rigor gates (before claiming "No issues found")
- **Isolate Spec vs Standards:** Separate findings under `### Spec` (missing or partial ACs, contradicted decisions, scope creep, wrong behaviour) and `### Standards` (security, maintainability, code smells). Never trade clean code against wrong behaviour.
- **DevEx regression check:** Flag undocumented new env vars or config keys, changed local ports, broken build/test scripts or local setup drift.
- **Four mandatory regression checks:**
  1. *Sentinel, null and boundary inputs:* empty lists, zero vs null, missing optional fields.
  2. *Side-effect contracts:* transaction boundaries, message publish/ack ordering, shared-state mutations.
  3. *Call-ordering invariants:* authentication and input validation before persistence or side effects.
  4. *Broadened guard clauses:* an early return or fallback that silently skips a valid path.
- **Surgical diff and anti-overengineering:** Flag speculative single-use abstractions, unrequested config flags, narration comments that restate code, unjustified lint-suppression directives (`eslint-disable`, `@ts-ignore`, `@SuppressWarnings`) and orphaned imports/helpers left by the diff.

## Severity tags
- `[critical]` data loss, security hole, crash on a main path, broken build. Blocks.
- `[major]` incorrect behaviour in a realistic case, missing error handling, missing tests for new logic, breaking compatibility. Blocks.
- `[minor]` readability, naming, small duplication, style inside project conventions. Does not block.
- `[nit]` taste. Optional; keep rare.
Any critical or major finding means the review verdict is FAIL.

## Correctness
- Does the code do what the task says, including edge cases: empty, null, zero, one, many, maximum, duplicates, unicode, time zones?
- Off-by-one errors, wrong comparison operators, inverted conditions, integer overflow, floating-point equality.
- Concurrency: shared mutable state, races, ordering assumptions, missing locks or transactions, non-idempotent retries.
- Resource handling: files, connections, streams and timers closed on all paths.
- Behaviour on the unhappy path: what happens when a dependency fails or is slow?

## Error handling
- No swallowed exceptions or empty catch blocks; no fallback that hides a real failure.
- Errors carry context (what failed, which input id) without leaking secrets or personal data.
- Errors propagate to a layer that can handle them; user-facing messages are safe and useful.

## Tests
- New behaviour has tests; a bug fix has a regression test that failed before.
- Tests assert outcomes, are deterministic and independent, and are named by behaviour.
- Edge and error cases are covered, not only the happy path.
- No tests disabled or weakened without a reason in the diff.

## Design and clarity
- Names reveal intent; no misleading names, no abbreviations that need a legend.
- Functions do one thing; deep nesting and long parameter lists are flagged.
- Comments explain why, not what; no stale or commented-out code.
- Follows existing patterns and layering; no new abstraction without a second use.
- Public interfaces: backward compatibility, validation at boundaries, documented behaviour.

## Size and scope
- One concern per change. Unrelated formatting, renames or refactors are called out and should be split.
- Large diffs: ask for a split, or review by commit.

## Security and operations quick scan
- Untrusted input validated; no string-built queries or commands; secrets not in code or logs. For depth use skill:security-checklist.
- New configuration documented; migrations safe (skill:database-migrations); logging not noisy or sensitive.

## Output shape
List findings ordered by severity. For each: tag, location, problem, impact, suggested fix. End with a short summary of what was checked, what was not, and the verdict.
