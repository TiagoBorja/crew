---
name: advisor
description: Run a read-only deep-tier second-opinion checkpoint with verbatim evidence before a risky change or when stuck.
agent: architect
argument_hint: <decision, stuck problem or pre-completion diff to sanity-check>
---

Perform a fresh-context, read-only advisor checkpoint on the question below.

Context:

$ARGUMENTS

Procedure:
1. Follow skill:advisor-checkpoint and shape the response with skill:skip-the-essay.
2. Read the cited files and verbatim evidence directly to verify every claim before judging.
3. Return exactly one concrete verdict (`PROCEED`, `CHANGE COURSE` or `BLOCK`) with verified `path:line` references and concrete watch-outs or alternatives.
4. Do not modify files or write to external systems.
