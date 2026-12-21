---
name: skill-intake
description: Evaluate, audit overlap, adapt and plan a new skill, agent or prompt for crew without duplicating existing capabilities.
agent: orchestrator
argument_hint: <open-source repo URL or description of the capability to add>
---

Evaluate the proposed capability using the structured intake workflow before writing any files.

Proposal:

$ARGUMENTS

Procedure:
1. Follow skill:skill-intake through all five phases.
2. Clarify objective, right home (crew vs `.crew/context.md` vs personal), source licence, activation slot and a Before -> After example.
3. Audit existing `agents/`, `skills/` and `prompts/` for overlap and decide honestly between already covered, extend existing, coexist or net-new.
4. Present the exact file plan and `AGENTS.md` byte-budget impact, and wait for explicit user approval before creating or editing files.
