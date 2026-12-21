---
name: arch-review
description: Run a YAGNI-scoped architectural debt audit and deep-module review on active code hot-spots without editing files.
agent: architect
argument_hint: <optional module or directory path; defaults to recent git hot-spots>
---

Audit structural friction and module boundaries in the target area. Stay strictly read-only until the user approves any refactor or ADR.

Target:

$ARGUMENTS

Procedure:
1. Follow skill:codebase-architecture and read `.crew/context.md` first.
2. Scope to the named module or the highest-churn files from recent git history.
3. Apply Ousterhout deep-module criteria (depth as leverage, deletion test, 1-vs-2-adapter seam rule and the four dependency categories).
4. Present a ranked report with strength badges, one top recommendation with a compact before/after diagram, and offer Design It Twice or an ADR (skill:adr) where the three-part ADR gate is met.
