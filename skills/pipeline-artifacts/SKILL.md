---
name: pipeline-artifacts
description: Local session artifact layout, stage numbering, invocation log format and learning write-back protocol for multi-stage runs. Use when orchestrating a multi-agent pipeline or handing structured run evidence to session-reporter.
tags: [orchestration, process]
---

# Pipeline artifacts and learning protocol

Defines where multi-stage pipeline artifacts live so runs stay traceable without polluting git history or causing merge conflicts between developers.

## Storage split
| Artifact | Location | Git tracked? | Purpose |
|---|---|---|---|
| **Session scratch** | `.crew/sessions/<YYYY-MM-DD>-<task-slug>/` | No (gitignored) | Local per-run stage notes, logs and drafts. Never committed. |
| **Requirements folder** | `docs/requirements/<ID>/` (`decisions.md`, `intent.md`, `plan.md`) | Optional, with PR | Sanitised, repo-safe decisions, intent and plan committed alongside the code after user approval. |
| **Project learnings** | `.crew/learnings.md` | Yes | Reusable quirks or conventions for one repository (one line each, <= 200 entries). |
| **Personal learnings** | `~/.crew/learnings.md` | No | Cross-project habits and preferences (one line each, <= 200 entries). |

Before writing local session files, verify `.crew/sessions/` is ignored by git (or store scratch files in the tool's session workspace outside the repo). Never commit scratch files, secrets or personal data.

## Stage artifact naming
```text
.crew/sessions/<YYYY-MM-DD>-<task-slug>/
  00-scope.md              # intake objective, route and DoR check
  00-clarity.md            # clarity-panel report (WHITE / GREY / BLACK)
  00-intent.md             # IntentSpec v1.2 draft / validated contract
  01-analysis.md           # analyser impact & blast-radius report
  01-plan.md               # planner ordered units, scopes and checks
  02-<agent>.md            # implementation agent reports
  03-code-quality.md       # code-quality-reviewer verdict
  03-security.md           # security-reviewer verdict
  04-qa-<type>.md          # QA / acceptance gate reports
  99-session-summary.md    # session-reporter final report
  agent-log.jsonl          # append-only stage start/end events
```

## Invocation log (`agent-log.jsonl`)
Append one JSON line on stage start and one on stage end so `agent:session-reporter` has an accurate timeline:

```json
{"event":"start","agent":"analyser","tier":"standard","stage":2,"timestamp":"2026-01-15T10:00:00Z","task":"Map checkout impact"}
{"event":"end","agent":"analyser","tier":"standard","stage":2,"status":"PASS","timestamp":"2026-01-15T10:02:10Z","findings":2}
```

Include `"verdict":"PASS|FAIL"` on gate `end` lines and `"escalated_from":"fast|standard"` whenever a stage was retried on a higher tier.

## Learning write-back protocol
1. Agents never write directly to `.crew/learnings.md` or `~/.crew/learnings.md`.
2. Any agent that discovers a reusable insight proposes it under `### Proposed learnings` as one concise sentence with a tag and destination (`project` vs `personal`).
3. Ask: **"Would this help a different repository?"** Yes -> `~/.crew/learnings.md`; No -> `.crew/learnings.md`. Never duplicate in both.
4. `agent:orchestrator` or `agent:session-reporter` presents the proposed list to the user once at the end of the run and writes only the entries the user explicitly approves.
5. Keep each learnings file at or below 200 entries; prune or consolidate stale entries when approaching the cap.
