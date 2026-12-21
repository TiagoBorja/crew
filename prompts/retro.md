---
name: retro
description: Run a read-only retrospective of the AI engineering setup across seven friction categories to separate linter checks from judgement rules.
agent: session-reporter
argument_hint: <optional repo, sprint or recent friction notes to review>
---

Run an agent-environment retrospective for the scope below. Stay strictly read-only; do not edit configs, context files or learnings without user approval.

Scope:

$ARGUMENTS

Procedure:
1. Follow skill:agent-retro and shape the summary with skill:skip-the-essay.
2. Inspect `.crew/context.md`, `.crew/learnings.md`, existing lint/CI configs and recent session friction.
3. Audit all seven categories (navigation, automated checks, coding standards, instructions and budget, tool economy, no-ops and sediment, information access), separating deterministic checks from prose rules.
4. Present a ranked table of improvement candidates with proposed home and effort, and wait for user approval before applying any item.
