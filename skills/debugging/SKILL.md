---
name: debugging
description: Systematic path from a failure to a confirmed root cause: reproduce, isolate, hypothesise, bisect, confirm. Use when something fails, behaves unexpectedly, a test is red for unknown reasons, or before proposing a fix.
tags: [debugging, process]
---

# Debugging

Goal: a confirmed root cause with evidence, then the smallest fix. Do not fix by guessing.

## 1. Define the failure
- Write the expected behaviour and the actual behaviour in one sentence each.
- Capture the exact error text, stack trace, inputs, environment, version or commit, and when it started.
- Ask what changed recently: code, dependencies, configuration, data, infrastructure.

## 2. Reproduce (hard gate before hypothesising)
- Do not hypothesise or edit production code until one fast, deterministic failing command runs: a single targeted test, local HTTP/CLI check, `git bisect run` or a minimal throwaway harness inside the session workspace.
- Capture the exact failing output verbatim (assertion, diff or stack trace).
- If it is intermittent, raise the failure rate first (100x loop, parallel workers, boundary timing) until it fails reliably before debugging.
- If it cannot be reproduced, gather more evidence (logs, state dumps) instead of theorising. Say so in the report.
- Turn the reproduction into an automated failing test as early as possible (skill:tdd-workflow).

## 3. Isolate and minimise
- Strip inputs, fixtures, mocks and UI steps one at a time until every remaining element is load-bearing.
- Determine which side of each boundary is wrong: client or server, caller or callee, code or data, app or environment. Check values at the boundary.
- Read the actual error before anything else; read the first error in a cascade, not the last.
- Read the real source and docs of the library involved instead of recalling from memory.

## 4. Hypothesise before editing
- List three to five candidate causes ranked by likelihood and cost to test, each naming the exact file, symbol and suspected clause.
- For each, state a falsifiable prediction: "if this is the cause, then X will be observed". Design the cheapest check that could disprove it.
- Use binary-search elimination along the call chain; change one thing at a time and record each experiment.

## 5. Bisect
- **History:** use `git bisect` (with a scripted test) to find the first bad commit when it used to work.
- **Input:** halve the input or configuration set repeatedly.
- **Code:** disable or stub half of a pipeline to see which half carries the failure.
- **Environment:** compare a working and a failing environment, option by option, version by version.

## 6. Instrument safely, do not assume
- Prefer debugger inspection or targeted assertions over temporary logging.
- When temporary log lines are needed, tag every one with a unique per-session prefix such as `[DEBUG-<id>]` so none can be left behind.
- Check the assumptions that "cannot be wrong": the file actually loaded, the configuration actually in effect, the branch actually deployed, the cache actually cleared.
- Never log secrets or personal data while debugging; scrub sensitive fields as `<REDACTED>`.

## 7. Confirm root cause
A root cause is confirmed when you can explain the full chain from cause to symptom and a targeted change makes the symptom disappear and reverting it brings the symptom back. A fix that works for unknown reasons is not a confirmed cause.

## 8. Fix, lock a seam test and clean up
- Write the regression test at the **highest clean seam** that catches the bug. If no clean seam exists without mocking internals, record the missing seam explicitly as an architectural finding.
- Make the smallest change addressing the cause, not the symptom. Re-run the original un-minimised reproduction to confirm the full symptom is gone.
- Grep the diff for `[DEBUG-` and remove every temporary log line and scratch harness.
- Look for the same defect pattern elsewhere and note it (do not widen scope without asking).
- Run the full verification sequence (skill:verification-loop).

## Stop rules
- After three failed hypotheses on the same failure, stop, summarise what was ruled out, and ask for input or escalate.
- If diagnosis needs access you lack (production, credentials, other systems), report BLOCKED and list exactly what is needed.

## Report template
```
Symptom: <expected vs actual>
Reproduction: <command or test>
Root cause: <explanation> (confirmed | probable | unknown)
Evidence: <observations, experiments>
Ruled out: <hypotheses and how>
Suggested fix: <smallest change> ; risk: <what could break>
```
