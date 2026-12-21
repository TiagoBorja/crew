---
name: session-handoff
description: Writes or restores a compact 20-30 line working-context checkpoint with decisions, rejected dead ends, pointer-only references and next action, plus a phase-boundary reset guide. Use when handing off multi-day work or switching sessions.
tags: [process, handoff]
---

# Session handoff and context hygiene

Adapted from [garrytan/gstack](https://github.com/garrytan/gstack) (`context-save`, `context-restore`, MIT License) and [mattpocock/skills](https://github.com/mattpocock/skills) (`handoff`, `PHASE-BOUNDARIES`, MIT License).

## Phase-boundary decision tree
Pick the first option that fits:
1. **Continue here:** Same phase, light context, no stale dead ends.
2. **Start a fresh session (no handoff needed):** Previous work is merged or closed and all durable facts live in git, tickets or PRs.
3. **Write a handoff checkpoint (this skill):** Multi-day task or phase boundary (clarity/plan -> implementation, or diagnosis -> fix) where unwritten decisions and rejected dead ends matter.
4. **Delegate to a fresh subagent:** Isolated lookup, review or verification that should not pollute the main thread.
5. **Compact:** Last resort when mid-edit and unable to stop cleanly at a phase boundary.

## Saving a checkpoint
Write a **20-30 line** Markdown checkpoint into the local gitignored session folder (for example `.crew/sessions/handoff-<YYYY-MM-DD>-<slug>.md` or the tool's session workspace), or output it inline in chat.

Hard rules:
- **Never commit** handoff checkpoints to the repository.
- **Pointer-only:** Cite file paths, commit SHAs, branch names, PR numbers and ticket IDs; never paste whole diffs, specs or logs.
- **Redact secrets and personal data** as `<REDACTED>`.
- **Include Reversals / Do-not-repeat:** Name approaches tried and rejected so the next session never repeats a dead end.

### Template (target 20-30 lines)
```markdown
# Handoff — <ticket or topic>
> Saved: <YYYY-MM-DD HH:MM TZ> | Repo/branch: `<repo>` @ `<branch>` (`<sha7>`)
> Verify mutable state first: re-check `git status`, `git log -1` and PR status before acting.

## Objective
- <1-2 lines: goal and done condition>

## Confirmed decisions
- <Decision + pointer to file/PR/ADR>

## Reversals / do not repeat
- <Tried X -> failed or rejected because Y>

## Current state and test evidence
- Done: <concrete completed items>
- Last checks: <command + exact outcome: PASS / FAIL / NOT RUN>
- Open blockers / pending approvals: <items or None>

## Next concrete action
1. <Single bounded first step>

## Suggested skills and agents
- Load: `skill:<name>` / dispatch `agent:<name>`
```

## Restoring a checkpoint
1. Read the checkpoint file or pasted handoff.
2. Verify live mutable state immediately (`git status`, current branch and HEAD, open PR state); live state always beats a stale checkpoint.
3. Load the suggested skills and restate the current step and next concrete action before editing anything.
