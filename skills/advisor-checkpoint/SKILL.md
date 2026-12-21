---
name: advisor-checkpoint
description: Read-only stronger-model second-opinion checkpoint with a verbatim-evidence briefing before risky changes or when stuck. Use when facing an irreversible change, a debug spiral after 2-3 attempts, or a high-risk pre-completion check.
tags: [review, process]
---

# Advisor checkpoint

Adapted from [cursor/plugins](https://github.com/cursor/plugins) (`advisor`, MIT License).

Run an explicit, fresh-context, read-only sanity check from a stronger (`deep` tier) agent before committing to a risky direction.

## When to invoke
1. **Irreversible or high-blast-radius decision:** Schema migrations or data backfills, financial or security-critical logic, auth/privacy rules, public API or event contract changes, or cross-service state-machine edits.
2. **Debug spiral:** Two to three consecutive edit/test cycles still fail to resolve the root cause.
3. **Pre-completion sanity check:** Before finalising a complex multi-file change or opening a high-risk PR.

## Step 1 — Build a verbatim-evidence briefing
Never send a paraphrased summary. Supply exact, verifiable facts and redact secrets or personal data as `<REDACTED>`:

```markdown
## Advisor briefing
- **Goal:** <one-line objective or ticket id>
- **Checkpoint type:** Decision | Stuck | Pre-completion
- **Files / diff scope:** <exact paths + line ranges or unified diff>
- **Verbatim evidence:** <exact failing output, query plan, stack trace or schema>
- **Options weighed:**
  1. <Option A — trade-offs>
  2. <Option B — trade-offs>
- **Specific question:** <one concrete decision to resolve>
```

## Step 2 — Dispatch one read-only deep-tier agent
Send the briefing to one fresh-context, read-only `deep` agent (for example `agent:architect` or `agent:security-reviewer`, or via `crew run <agent> - --tier deep`):
- Instruct it to **read the cited files directly** to verify every claim before answering.
- Forbid file edits, external writes and nested advisor calls.
- Require exactly one verdict:
  - `VERDICT: PROCEED` — direction is sound; list at most 2 concrete watch-outs.
  - `VERDICT: CHANGE COURSE` — name the exact flaw (`path:line`), why it fails and the concrete alternative.
  - `VERDICT: BLOCK` — missing evidence, broken invariant or open requirement decision that must be settled first.

## Step 3 — Act on the verdict
- Verify any cited `path:line` yourself before changing course or dismissing a concern.
- If the advisor flags a security, auth or data-loss risk, run `agent:security-reviewer` or `agent:database-reviewer`.
- Record the advisor verdict and your decision in the run summary.
