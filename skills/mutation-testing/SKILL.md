---
name: mutation-testing
description: Run a mutation campaign that finds behaviour the tests do not protect, triage survivors and strengthen tests. Use when coverage looks good but test value is doubtful, or before trusting tests on risky code.
tags: [testing]
---

# Mutation testing

A mutant is a small deliberate fault. If the tests stay green, it survived: they may not protect that behaviour. Add, strengthen and layer decisions follow skill:testing-strategy.

## Campaign
1. **Scope.** Changed lines and high-risk code first (money, auth, validation, state). Not the whole repository. Skip generated code, logging, plain data holders and bootstrap.
2. **Baseline.** Run the relevant tests. They must be green. Use fake data and no production credentials: mutants disable guards.
3. **Mutate** with the project's tool (PIT, Stryker or another) only if the project already has it. Otherwise mutate by hand. Never install a tool without user approval.
4. **Triage** every survivor and uncovered mutant.
5. **Fix** tests, then run the same scope again. After test edits, run all mutants again, not only the survivors. Not once per TDD step. Run a long campaign in the background.

## Mutants by hand
- Always work in a separate throwaway worktree, never in the original tree.
- Copy an uncommitted change under test into the worktree first, including new files, and `git add` those paths so the index is the baseline.
- Dependency folders may be linked into the worktree. Never `git add` them: add named paths, not `-A`.
- Make all test changes (new and strengthened) in the original tree. Copy them into the worktree and `git add` those test paths before the next mutant.
- One mutant at a time: flip a condition, move a boundary, drop a call or guard, change a returned value, skip an error.
- Set a timeout. Never run a mutant that removes a guard on a delete, a filesystem path or an external network call unless that target is faked or sandboxed.
- Run the narrowest tests, record killed or survived, then `git restore -- <prod file>`.
- After each restore, `git diff --exit-code` must be clean (it checks unstaged changes only). Stop if it is not.

## Finish
The tests are already in the original tree. Run them there, write the results (skill:testing-strategy), then remove the worktree.

## Triage
| Class | Meaning | Action |
|---|---|---|
| Missing behaviour | No test runs this case | Add a test |
| Weak assertion | A test runs the code but does not check the result | Strengthen it |
| Missing boundary | Inputs avoid the edge value | Add the boundary case to the existing test |
| Equivalent | No input gives a different observable result | Record a one-line proof; user approves the exclusion |
| Unreachable | The code cannot run | Report as dead code; do not test it |
| Not a business contract | The difference does not matter to any caller | Record why; user approves the exclusion |
| Defensive, input cannot occur | A guard for input that no caller can send | Record why; user approves the exclusion |
| Needs a layer not run | Only a test layer outside this run can kill it | Status unknown, not equivalent; report the layer |

Do not trust your own "equivalent" call: try to write the killing input first.

## Kill loop
Strengthen before you add. Then prove the kill: the test fails with the mutant applied and passes with the code restored. One fault can fail many tests: count causes, not failures.

## Report
Counts of killed, survived, uncovered and timed out (timeouts apart); each survivor with location, class and action; commands run. Set no score target before a baseline exists. Compare scores only for the same mutators and scope. Store the result as skill:testing-strategy says.
