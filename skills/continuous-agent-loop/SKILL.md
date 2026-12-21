---
name: continuous-agent-loop
description: Patterns for running agents in bounded loops (sequential pipelines, parallel generation, iterative PR loops, cleanup passes and RFC/DAG execution) with exit conditions and failure recovery. Use when orchestrating multi-unit autonomous runs.
tags: [orchestration, process]
---

# Continuous agent loop

Approvals guardrail always applies: pause and ask the user before every push, PR, deploy, deletion or external write. Approval covers one action only.

## Loop patterns
| Pattern | Complexity | Best for |
|---|---|---|
| **Sequential pipeline** | Low | Fixed ordered steps (implement -> clean up -> verify), each with an explicit exit check. |
| **Parallel generation** | Medium | Independent variations or disjoint modules from one spec. Assign each worker a distinct scope and cap concurrency. |
| **Iterative PR loop** | Medium | Multi-PR delivery with CI gates: branch -> change -> verify -> ask to push/open PR -> fix CI/review -> ask to merge. Bridge state with a local session notes file (`skill:session-handoff`). |
| **Cleanup pass** | Add-on | Separate read-only review + cleanup step after implementation using a fresh agent rather than long negative prompt lists. |
| **RFC / DAG** | High | Large features decomposed into dependency-ordered work units with per-unit gates and a merge queue. |

## Choosing a pattern
- One focused change -> sequential pipeline (or a single interactive run).
- Written spec/RFC + parallel independent units -> RFC / DAG.
- Written spec/RFC + sequential slices -> iterative PR loop.
- Many independent variations -> parallel generation with assigned scopes.

## RFC / DAG for large features
Use when one pass cannot finish a feature and work must split into independently verifiable units (`agent:planner`, `skill:planning-blueprint`):
- Add per unit: `risk_level` (**tier 1**: isolated single-file edit with deterministic tests; **tier 2**: cross-file behaviour change; **tier 3**: schema, auth, performance or security change) and a `rollback_plan`.
- **Gates per unit (in order):** analysis -> plan -> test-first implementation -> verification (`skill:verification-loop`) -> independent review gates -> summary.
- **Merge queue discipline:** Never land a unit while a prerequisite fails; rebase each unit on the latest integration branch and re-run integration tests after each merge.
- **Stalled unit:** Evict it from the queue, save its findings, narrow its scope and retry with updated constraints.

## Mandatory exit conditions
Every loop must define at least one hard stop:
- Maximum iterations (crew default: at most 3 fix loops per failed gate, then `STATUS: BLOCKED`).
- Maximum wall-clock duration or cost/tier cap.
- Explicit completion signal verified by real command output.

A loop without an exit condition is a defect.

## Failure modes and recovery
Watch for: **churn** (no measurable diff/test progress), **repeated retries** (retrying without feeding the real error forward), **file overlap** (two parallel workers touching one file), **merge-queue stalls** and **cost drift** (unbounded escalation to `deep` tier).

Recovery steps:
1. Freeze the loop.
2. Run `skill:verification-loop` on the current working tree to establish ground truth.
3. Shrink scope to the single failing unit (or run `skill:advisor-checkpoint` if stuck after 2-3 attempts).
4. Resume with explicit acceptance checks and disjoint file ownership.
