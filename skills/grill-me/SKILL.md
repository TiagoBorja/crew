---
name: grill-me
description: Stateless design-tree interview that clarifies an idea, scope or architecture one decision at a time with recommended answers before planning. Use when requirements or design choices are unsettled before writing a plan or stories.
tags: [planning, requirements]
---

# Grill me

Adapted from [mattpocock/skills](https://github.com/mattpocock/skills) (`grill-me` and `grilling`, MIT License).

Interview the user relentlessly about an unsettled idea, feature, architecture choice or plan until you share the same understanding. Stay read-only and chat-only during the interview: write no code, files or tickets until the user confirms the summary and approves the next step.

## When to use
- Before planning (`agent:planner` or `agent:orchestrator`) when scope, edge cases or trade-offs are still open.
- Before splitting work items (`agent:work-item-creator`) from a rough idea.
- Whenever the user asks to "grill me on X", "challenge this plan" or "stress-test this design".
- **Skip when:** the user says `"skip grilling"` or `"just plan"`, or a confirmed `00-clarity.md` / `00-intent.md` already settles every open decision.

## Interview loop
### 1. Map the design tree
Treat the request as a tree of decisions ordered by dependency. Resolve parent decisions first because each answer often prunes or reshapes child branches.

### 2. Separate facts from decisions
- **Facts** (current code behaviour, existing schemas, config keys, test commands): never ask the user if you can verify them by reading `.crew/context.md` and the codebase. Only ask for a fact you could not verify, and say what you checked.
- **Decisions** (scope boundaries, trade-offs, error behaviour, permissions, compatibility, rollout): ask the user.

### 3. Ask one decision at a time (default)
Walk down the tree asking **one question per turn**:
- Give clear options and a concrete recommendation prefixed with `->` so a simple "yes" accepts it:

```
Q1: Which states should allow cancelling an order?
-> Only `pending` and `confirmed` — return HTTP 409 for all other states.
```

- After each answer, update the tree, prune dead branches, verify any newly relevant code facts and ask the next highest-leverage prerequisite.
- **Opt-in batch mode:** If the user asks for `"all questions at once"` or `"batch mode"`, list all currently unblocked frontier decisions in one numbered round (this may exceed the 5-item display cap of `skill:skip-the-essay` so the full frontier stays visible).
- **Non-interactive subagent fallback:** When running without a live user turn (for example inside `crew run`), never invent answers. Return `STATUS: BLOCKED` with the remaining numbered questions and `->` recommendations.

### 4. Recognise ungrillable questions
Visual hierarchy, layout feel and interaction rhythm cannot be settled well in prose. Name them explicitly and suggest a quick prototype or visual sketch instead of grilling in circles.

### 5. Confirm shared understanding
When every branch is settled:
1. Present a concise **Confirmed decisions** summary: scope in/out, key behaviours, edge cases, non-functional and rollout choices, and deferred items.
2. Ask the user to confirm before moving to the next stage.

## Handoffs after confirmation
- **Implementation plan:** Hand off to `agent:planner` (and `skill:intent-spec` if `00-intent.md` is needed).
- **Backlog breakdown:** Hand off to `agent:work-item-creator`.
- **Lasting design trade-off:** Record with `skill:adr` via `agent:architect`.

## Compatibility with overlapping skills
- `skill:requirement-clarity` (`agent:clarity-panel`) audits an *existing ticket or spec* across multiple independent models; `skill:grill-me` interviews *the user* interactively to settle open decisions. Do not re-ask items already confirmed in `00-clarity.md`.
- `skill:intent-spec` records the validated contract in `00-intent.md`; `skill:grill-me` runs upstream so `00-intent.md` starts clean.
