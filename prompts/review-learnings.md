---
name: review-learnings
description: Review, deduplicate, prune and curate .crew/learnings.md and ~/.crew/learnings.md without losing high-value rules.
agent: session-reporter
argument_hint: <optional scope: project | personal | both>
---

Review and curate the learnings files for the requested scope. Stay read-only until the user approves any edit or deletion.

Scope (default: both `.crew/learnings.md` and `~/.crew/learnings.md`):

$ARGUMENTS

Procedure:
1. Read `.crew/learnings.md` and `~/.crew/learnings.md` when present, plus `.crew/context.md`.
2. Check each entry for: secret or personal-data leaks (flag immediately), staleness or no-ops, rules that belong in a linter/CI check instead of prose (skill:agent-retro), duplicates across project and personal files (skill:pipeline-artifacts), and proximity to the 200-entry cap.
3. Present a concise report (skill:skip-the-essay) with proposed keep, merge, move or delete actions.
4. Apply changes only after explicit user approval.
