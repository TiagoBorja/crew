---
name: agentic-engineering
description: Practices for multi-step autonomous engineering: evals before code, 15-minute verifiable units, cost-aware tier selection, session hygiene and reviewing AI-written code. Use when splitting complex work for agents or reviewing AI-authored diffs.
tags: [orchestration, quality]
---

# Agentic engineering

For workflows where agents write most of the code while humans own quality, boundaries and risk. Do not load for a trivial single-file edit or quick Q&A.

## Core rules
1. Agree what "done" means before work starts (`skill:definition-of-ready-done`).
2. Cut work into small units one agent can finish and verify alone.
3. Match the model tier to task difficulty (cost routing).
4. Judge progress with concrete evals, tests and regression checks — never impressions.

## Evals first
1. Write a capability check (what the new behaviour must do) and a regression check (what must keep working).
2. Run both on the current code and record how the capability check fails.
3. Implement the smallest change that passes.
4. Re-run both checks and compare against the baseline (`skill:verification-loop`).

## Sizing units (the 15-minute rule)
A well-sized unit:
- can be verified on its own with one deterministic command,
- carries one primary risk,
- owns a bounded, disjoint file scope,
- leaves the repository green when complete.

## Tier selection
- **`fast`**: classification, narrow mechanical edits, boilerplate, summaries, changelog entries.
- **`standard`**: normal feature implementation, refactors with tests, routine reviews, documentation.
- **`deep`**: architecture choices, unclear root-cause debugging, security, concurrency, data migrations, cross-file invariants.

Escalate one tier only after a lower tier fails with a clear reasoning gap, never by default. Record tier and escalations in the stage log.

## Session boundaries
- Stay in one session while units are tightly coupled.
- Start a fresh session (with `skill:session-handoff` when unwritten decisions matter) after a major phase ends.
- Compact after a green milestone, never mid-debugging.

## Reviewing AI-authored code
Focus review effort on high-signal defects, not formatter-owned style:
- broken invariants and missed boundary or null cases,
- where errors are swallowed or fallbacks hide real failures,
- security, authorisation and trust-boundary assumptions,
- plausible-looking code that is not wired into real config, routes, DI or build files,
- unnecessary abstractions or drive-by edits outside the requested scope.
