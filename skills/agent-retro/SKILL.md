---
name: agent-retro
description: Read-only retrospective of the AI engineering setup across seven friction categories, separating mechanical linter/CI checks from judgement rules. Use when reviewing a rough sprint, multi-PR run or recurring agent friction.
tags: [process, retrospective]
---

# Agent-environment retrospective

Adapted from [mattpocock/skills](https://github.com/mattpocock/skills) (`retro`, MIT License).

Strictly read-only: gather evidence and propose ranked improvements. Never edit project configs, `.crew/context.md`, learnings or crew source files without explicit user approval.

## Binding principles
1. **Mechanical vs judgement split:** Every syntactic, formatting, import-order, banned-API or static-analysis rule belongs in a deterministic linter, type-checker or CI step — never prose. Reserve `.crew/context.md`, learnings and skills for genuine judgement calls.
2. **Repo vs global boundary:** Conventions specific to one repository belong in `.crew/context.md` or `.crew/learnings.md`, not in global crew skills.

## Step 1 — Gather evidence
Inspect only what relates to the sessions or repo under review:
1. Recent friction: repeated corrections, false greens, slow feedback loops, gate rejections or missed commands.
2. `.crew/context.md`, `.crew/learnings.md` and existing build/lint/CI configs (look for checks that already exist but are unwired).
3. Context budget: size of `AGENTS.md` (limit `< 16384` bytes in crew) and learnings count (limit 200 entries).

## Step 2 — Audit seven categories
| # | Category | Look for |
|---|---|---|
| 1 | **Navigation** | Repeatedly hunting for entry points, module maps, config files or test commands |
| 2 | **Automated checks** | Rules enforced only in prose that should be deterministic lint/type/CI checks, or existing scripts forgotten in runs |
| 3 | **Coding standards** | Judgement rules repeated in reviews that belong in review checklists rather than always-loaded instructions |
| 4 | **Instructions and budget** | Bloat, stale rules, duplicate prose or oversized context files |
| 5 | **Tool economy** | Full-suite runs during tight TDD loops instead of single-test runs, or noisy unbounded commands |
| 6 | **No-ops and sediment** | Instructions the model already obeys without being told, or obsolete rules safe to delete |
| 7 | **Information access** | Missing read-only tools, undocumented local setup steps or broken references |

## Step 3 — Ranked report (read-only)
```markdown
## Agent-environment retro — <scope>

### Context budget snapshot
- Context / learnings size: <actual values>

### Top improvement candidates
| Rank | Category | Friction observed | Fix type | Proposed home | Effort |
|---|---|---|---|---|---|
| 1 | Automated checks | Repeated lint failure caught late | Deterministic check | Repo CI / pre-commit | S |
| 2 | No-ops and sediment | Duplicate rule in context file | Prune prose | `.crew/context.md` | S |

### Next
Pick candidate numbers to apply (each change needs approval; new skills use `skill:skill-intake`).
```
