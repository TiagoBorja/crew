---
name: diagnose
description: Run the six-phase read-only bug diagnosis protocol to reproduce, minimise, hypothesise and confirm a root cause before fixing.
agent: debugger
argument_hint: <symptom, failing test, stack trace or error message>
---

Diagnose the failure below to a confirmed root cause without modifying tracked source files.

Symptom:

$ARGUMENTS

Procedure:
1. Follow skill:debugging (six-phase protocol) and shape the final report with skill:skip-the-essay.
2. Establish a fast, deterministic failing reproduction first and capture the verbatim failure output before hypothesising.
3. Minimise inputs, list 3-5 ranked falsifiable hypotheses, test them systematically and confirm the full cause-to-symptom chain.
4. Return the confirmed root cause (`path:line`), ruled-out hypotheses, a minimal fix direction and the highest clean seam for the regression test.
