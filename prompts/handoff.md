---
name: handoff
description: Write or restore a compact 20-30 line working-context handoff checkpoint for multi-day work or phase switches.
agent: session-reporter
argument_hint: <save [topic] | restore [path-or-pasted-handoff]>
---

Save or restore a compact session handoff checkpoint. Never commit handoff files or include secrets or personal data.

Request:

$ARGUMENTS

Procedure:
1. Follow skill:session-handoff and keep the checkpoint scannable (skill:skip-the-essay).
2. On save: write a pointer-only 20-30 line checkpoint (objective, confirmed decisions, reversals/do-not-repeat, current state and verified test outcomes, one concrete next action, suggested skills/agents).
3. On restore: immediately verify live mutable state (`git status`, current branch/HEAD, PR status) before acting on the checkpoint, then restate the active step and next concrete action.
