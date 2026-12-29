---
name: model-selection
description: Model-agnostic tier-selection rubric (fast, standard, deep) for delegating tasks to the cheapest tier that fits, escalating once on weak output and never lowering review gates. Use when routing or orchestrating agents across any model provider.
tags: [orchestration, cost, routing]
---

# Model-agnostic tier selection

Crew separates **task difficulty** (`fast`, `standard`, `deep`) from specific harnesses and model names. Every engine maps tiers in `~/.crew/config` (`CLAUDE_MODEL_*`, `CODEX_MODEL_*` + `CODEX_EFFORT_*`, `COPILOT_MODEL_*`, `AGY_RUN_MODEL_*`), and optional `RUN_ENGINE_FAST`, `RUN_ENGINE_STANDARD` and `RUN_ENGINE_DEEP` let one session mix harnesses per tier automatically (for example sending `deep` work to one harness, `standard` work to another, and `fast` work to the cheapest option). Run `crew explain <agent>` to see the effective engine and model resolved for any agent.

## Cross-harness resolution order
For `crew run <agent>`:
1. **Engine:** `--engine` CLI flag -> `engine:` line in the HANDOFF -> `RUN_ENGINE_<TIER>` in `~/.crew/config` -> `RUN_ENGINE`.
2. **Model:** `--model` CLI flag -> `model:` line in the HANDOFF -> `<ENGINE>_MODEL_<TIER>` in `~/.crew/config` (`AGY_RUN_MODEL_<TIER>` for `agy`, because `AGY_MODEL_<TIER>` is only for its agent files).

## Tier rubric
| Tier | Task profile | Typical work |
|---|---|---|
| **`fast`** | Mechanical, deterministic, fully specified with a clear check | Renames, boilerplate, formatting, narrow edits with exact paths, simple docs/changelog lines, search, run summaries |
| **`standard`** | Normal software engineering with bounded scope and tests | Feature implementation, scoped refactors, routine code/quality/DB/contract reviews, UX design workflows, test authoring |
| **`deep`** | High judgement, ambiguity, high blast radius or cross-file invariants | Front-door routing (`agent:captain`), orchestration (`agent:orchestrator`), architecture, planning, unclear root-cause debugging, security/privacy, requirement clarity panel |

## Delegation rules
1. **Start from the agent's default tier** (`crew explain <agent>`).
2. **Lower only when mechanical:** Set `tier: fast` in the HANDOFF (or `--tier fast` in `crew run`) only when exact files, exact change and a concrete verification command are already specified.
3. **Raise when riskier than usual:** Raise a `standard` worker to `tier: deep` when touching concurrency, money/billing, auth, migrations or tricky cross-service state.
4. **Never lower a gate agent:** Review and QA gates (`gate: true`) may be raised, never lowered below their default tier. `crew run` enforces this with exit code 2.
5. **Write sharper handoffs before buying a bigger model:** A `fast` or `standard` agent with exact file paths, invariants and test commands beats a `deep` agent given a vague prompt.
6. **Escalate once on weak results:** If a delegated run returns `STATUS: FAIL`, no valid `STATUS:` line or misses the handoff, retry once at the next tier up (`fast` -> `standard` -> `deep`) with the failure output as input. Escalation counts toward the 3-loop cap.
7. **Use end-only gates for bulk sweeps:** For repo-wide mechanical refactors or best-practices sweeps across many modules, run implementation batches directly at `fast` / low effort with targeted tests per batch, and run the full test suite plus independent review gates (`code-quality-reviewer`, `security-reviewer`) once at the end over the full diff.
8. **Record every tier and escalation** in the stage log (`skill:pipeline-artifacts`) so `agent:session-reporter` reports actual cost routing.
