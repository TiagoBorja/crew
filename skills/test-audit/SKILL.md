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
3. Mutation (skill:mutation-testing): every mutant killed before is still killed without it. Ask the user before this measurement. Remove the test only in the disposable worktree. A removal made only to measure is never exported: `cleanup`, then a fresh `setup` before any export. Export or apply a removal only after step 5 (removal workflow, steps 5 to 7). A mutation result shows overlapping protection. It never proves that two tests are behaviourally equivalent.
4. Intent: contract, security, error-path and past-bug tests stay unless the behaviour is gone.
5. User approval of the final removal. Remove in small batches and run the suite again.

State the highest step each item reached. If no user is reachable, stop at static or coverage evidence. Per-test coverage is often not available: say so. In a large file, sample and say what you did not read. Merge cases into a parameterized test before you delete one.

Before you merge tests, list every input they cover (screens, routes, widths, roles). For each test layer or input that you remove, put in a defect and see the remaining tests fail. If they do not fail, state the loss. A check of CSS class names does not prove layout.

## Redundancy check
Before `DELETE` or `CONSOLIDATE`, compare the candidate with the tests that remain:
- Business contract: the same rule and expected outcome?
- Execution path: the same branches, order and async or retry path?
- Failure domain: the same things can break it (code, config, wiring, data, timing)?
- Integration boundary: the same real database, queue, service or serialization?
- Security behaviour: the same authentication, authorization, input rejection and leak checks?
- Past regressions: was it added for a bug? Check the git history.

One difference that matters means keep or strengthen. Never delete an integration or E2E test only because unit tests kill the same mutants: mutants do not model wiring, configuration or real dependencies.

## Behaviour coverage map
For the audited behaviours, list the tests that protect each one. Mark a cell `?` if you did not read that layer.

| Behaviour | Unit | Component | Integration | Contract | E2E |
|---|---|---|---|---|---|

## E2E curation
Record for each E2E candidate:
1. User journey, from start to outcome.
2. Business rules it exercises.
3. Integration boundaries it crosses for real.
4. Protection that lower layers already give.
5. Failures that only this E2E can detect.

Recommend removal only when field 5 is empty and fields 1 to 4 give the evidence. Keep a few high-value journeys (the flows that lose money, data or access when they break). Never remove the last real proof of a cross-layer integration. Merge journeys that share a path before you delete one.

## Removal workflow
1. Find candidates.
2. Get a green baseline. Add a mutation baseline when the mutation tier allows it (skill:testing-strategy), with skill:mutation-testing or `agent:mutation-hunter`.
3. Evaluate redundancy: the check above, the coverage map and the E2E record.
4. Propose removal or consolidation in the report.
5. Get explicit user approval.
6. Run the reduced suite. Delete in the disposable worktree and `accept` the deleted or changed files (`mutant.sh` does not delete tests itself).
7. Run the same mutants again and compare mutant by mutant. `MUTANT_ASSERT` must also match the failure lines of the remaining tests, not only those of the removed test. Only `KILLED` before and `KILLED` after keeps a kill, and you confirm each one in the output. An `ERROR` in the comparison blocks the removal until it is resolved. If any kill is lost, keep that test: `cleanup`, `setup` again and remove only the others.
8. Get an independent review from `agent:code-quality-reviewer`.

Export and apply a removal only after step 5, when step 7 lost no kill. A removal made only to measure is never exported.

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

### Coverage map and E2E records
<the two sections above, for the audited scope>

### Summary
- Candidates: N (DELETE: X, CONSOLIDATE: Y, REWRITE: Z)
- Coverage impact: <none / needs replacement tests>
- Next: approve item numbers to apply, then run `skill:verification-loop`.
```
