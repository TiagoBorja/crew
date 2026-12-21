---
name: clarity
description: Run the multi-model requirement clarity panel (WHITE, GREY, BLACK) with independent readers and code evidence before planning.
agent: clarity-panel
argument_hint: <ticket text, spec path or requirement to audit>
---

Run the requirement clarity panel for the requirement below. Stay read-only on source code and external trackers.

Requirement:

$ARGUMENTS

Procedure:
1. Follow skill:requirement-clarity end to end.
2. Build a repo-safe snapshot (`ticket.md`) and split all acceptance criteria and uncovered behaviours into numbered items (`AC-1`, `DESC-1`, ...) without interpreting.
3. Dispatch independent `agent:clarity-reader` slots in parallel across different models (minimum 2 valid readers), consolidate ratings deterministically into WHITE, GREY or BLACK, and dispatch `agent:clarity-code-evidence` for all GREY and BLACK items.
4. Present the clarity report and walk the user through the understanding review so confirmed choices can feed into skill:intent-spec (`00-intent.md`).
