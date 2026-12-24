---
name: test-audit
description: Run a report-only test value audit to find tautological, mock-heavy, implementation-coupled, duplicate or dead test-only code.
agent: tdd-guide
argument_hint: <directory, test files or ref range to audit>
---

Audit the test suite below for low-value or brittle tests. This is strictly report-only: do not delete or edit any files until the user approves specific items.

Target (empty means tests touched on the current branch):

$ARGUMENTS

Procedure:
1. Follow skill:test-audit and read each test file alongside the production code it exercises.
2. Classify findings into the five categories: tautological/zero-signal, mock-everything/mock drift, implementation-coupled, duplicate/subsumed, and test-only dead production code.
3. Check subsumption before recommending DELETE or CONSOLIDATE so real coverage is never eroded.
4. For integration and E2E candidates, build the behaviour coverage map and the E2E records, and run the redundancy check.
5. Present a ranked report table with coverage risk and wait for explicit user approval before making any edit.
6. After approval, follow the removal workflow in skill:test-audit: validate the reduced suite, compare mutation evidence and get an independent review.
