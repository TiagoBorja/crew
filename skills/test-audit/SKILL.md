---
name: test-audit
description: Report-only audit of an existing test suite to detect tautological, mock-heavy, implementation-coupled, duplicate or dead test-only code without eroding coverage. Use when pruning test bloat or assessing test value.
tags: [testing, review]
---

# Test value audit

Adapted from [garrytan/gstack](https://github.com/garrytan/gstack) (`test-audit`, MIT License) and [mattpocock/skills](https://github.com/mattpocock/skills) (`tdd`, MIT License).

## Safety rules
- **Report-only by default:** Never delete, skip or rewrite any test or helper until the user explicitly approves a batch.
- **Protect real coverage:** Every `DELETE` or `CONSOLIDATE` recommendation must state its coverage risk and confirm another higher-seam test covers the branch (or pair deletion with a stronger replacement).
- **Boundaries:** Use `skill:tdd-workflow` when writing new tests, `skill:e2e-gap-discovery` for missing E2E coverage and `agent:refactor-cleaner` for unrelated production dead code.

## Evidence ladder
A candidate is a hypothesis until evidence supports it. For each removal, answer by skill:testing-strategy: **what meaningful regression could escape?**
1. Static: same setup, inputs and assertions.
2. Coverage overlap, per test. Necessary, not sufficient.
3. Mutation (skill:mutation-testing): every mutant killed before is still killed without it. Ask the user before this measurement. Remove the test only in a throwaway worktree that is never copied back.
4. Intent: contract, security, error-path and past-bug tests stay unless the behaviour is gone.
5. User approval of the final removal. Remove in small batches and run the suite again.

State the highest step each item reached. If no user is reachable, stop at static or coverage evidence. Per-test coverage is often not available: say so. In a large file, sample and say what you did not read. Merge cases into a parameterized test before you delete one.

## Five audit categories
| Category | Signal | Typical action |
|---|---|---|
| **1. Tautological / zero-signal** | Asserts a mock returns its stubbed value, recomputes expected values with the same production formula, tests trivial constants/getters or lacks a real assertion. | `DELETE` or `REWRITE` |
| **2. Mock-everything / mock drift** | Mocks every collaborator so tests pass even when real mapping or queries break, or stubs payloads and errors the real dependency never produces. | `REWRITE` at a cleaner seam |
| **3. Implementation-coupled** | Asserts private fields, internal helper calls, raw CSS classes or rigid call-count sequences instead of observable behaviour. | `REWRITE` to behavioural checks |
| **4. Duplicate / subsumed** | Repeats the exact scenario already covered by a faster unit or cleaner integration test with no extra edge-case value. | `CONSOLIDATE` |
| **5. Test-only dead production code** | Constructors, setters or test-only hooks unused anywhere in production code. | `DELETE` (after grep check) |

## Workflow
1. **Confirm scope:** Target module, directory or current branch diff.
2. **Read tests alongside production code:** Never judge a test file without reading the production code it exercises.
3. **Verify subsumption:** Search the module before recommending `DELETE` to confirm whether another test exercises the same branch.
4. **Emit a ranked report (no edits):**

```markdown
## Test audit report — <scope>

| # | File:Line | Category | Why low value | Action | Coverage risk | Evidence step |
|---|---|---|---|---|---|---|
| 1 | `tests/orders.test.ts:42` | Tautological | Asserts stubbed mock return only | REWRITE | Medium — replace with service-seam check | 1 static |
| 2 | `tests/cart.test.ts:88` | Duplicate | Subsumed by `cart.test.ts:51` | CONSOLIDATE | Low — same branch covered | 2 coverage |

### Summary
- Candidates: N (DELETE: X, CONSOLIDATE: Y, REWRITE: Z)
- Coverage impact: <none / needs replacement tests>
- Next: approve item numbers to apply, then run `skill:verification-loop`.
```
