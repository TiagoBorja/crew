---
name: multi-model-review
description: Procedure for running parallel sub-reviewers across different models, validating single-model findings and merging them into one report. Use when a review gate dispatches independent reviewers to reduce single-model blind spots.
tags: [review, process]
---

# Multi-model review

A single model tends to repeat its own assumptions on ambiguous diffs. When the harness supports dispatching subagents with distinct models (or isolated `crew run` invocations across engines/models), a review gate runs parallel sub-reviewers and merges their findings using this procedure. Each gate keeps its own verdict rules.

## Dispatch sizing
Count total changed lines across all files under review:

| Changed lines | Sub-reviewers |
|---|---|
| 10 or fewer | 1: review directly yourself |
| 11 to 500 | 3 independent sub-reviewers |
| More than 500 | 5 independent sub-reviewers |

- Run the same reviewer role on **different models** (target at least 3 models across at least 2 providers when available).
- Give every sub-reviewer the exact same diff/file list and checklist. Never share one sub-reviewer's output with another.
- If a requested model is unavailable, substitute the next available model from another provider and record the models actually used.
- If the environment supports only one model, state that honestly (`single-model run`) and perform a strict two-pass self-check instead of pretending multi-model review ran.

## Aggregation and validation
1. **`[UNANIMOUS]`** (all reviewers agree): confirmed finding; report directly.
2. **`[MAJORITY]`** (two or more agree): high-signal finding; report and prioritise.
3. **`[SINGLE:<model>]`** (one reviewer only): **validate against the actual code yourself** before deciding. Never dismiss a single-model finding without checking the file and line, and include it only if it remains high-confidence after verification.
4. **Security gate exception (`agent:security-reviewer`):** Keep any single-model `[critical]` or `[major]` security finding unless your code verification actively disproves it.
5. Produce one merged report with every finding tagged `[UNANIMOUS]`, `[MAJORITY]` or `[SINGLE:<model>]`, then apply the gate's verdict rule (any `[critical]` or `[major]` finding -> `VERDICT: FAIL`).
