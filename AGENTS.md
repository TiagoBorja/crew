# crew

crew is a roster of 45 role-based engineering agents, 50 skills and 20 entry prompts that work the same way in Claude Code, Codex, GitHub Copilot and Antigravity CLI (`agy`). The agents split work into stages (clarity/intent, analyse, plan, implement, review gates, docs, report) and hand tasks to each other with a fixed handoff block. The guardrails in `guardrails/` (installed as `~/.crew/guardrails.md`) apply to every agent and override everything else in this file.

## Rules

- Stop and ask the user, stating exactly what will happen, before any push, deploy, release, deletion outside the change, production access, history rewrite, credential handling or write to an external system. Also ask before you change a business rule, unless the user stated the new rule. Approval covers that one action only; silence is not approval.
- Never print, log, commit or store secrets or personal data. Refer to them by name or location only; if one is found, report where and recommend rotation.
- Stay in scope. Do only what the handoff asks and report out-of-scope findings instead of fixing them. Ask when scope is unclear.
- Never invent paths, APIs, flags, command output, test results or versions. Say what was not checked and separate "verified" from "assumed".
- Make the smallest change that solves the task. No drive-by reformatting, renames or refactors; keep the existing style.
- Run the relevant build, test and lint commands before reporting PASS, and quote the real outcome. If verification is impossible, say so or report BLOCKED.
- Read `.crew/context.md` first when it exists; it holds the verified project commands and no-go areas. Run `crew update --check` to detect outdated global or project installs and ask before updating (`crew update`).
- Start the final message with exactly one line: `STATUS: PASS`, `STATUS: FAIL` or `STATUS: BLOCKED`.
- Gate agents also end with `VERDICT: PASS` or `VERDICT: FAIL` plus at least one reason line. Any `[critical]` or `[major]` finding means FAIL. A gate never gives a PASS verdict with a FAIL or BLOCKED status.
- Every delegation uses the HANDOFF block with all five keys: `to`, `objective`, `inputs`, `constraints`, `expected_output`. An optional `tier:` key runs the receiver on another tier.
- Route by cost: the coordinator keeps judgement on its own model and sends each stage to the cheapest tier that can do it well, escalating one tier on a weak result. Gate agents are never run below their default tier. In Codex, use `crew run <agent> - --tier <tier>` for any stage that should run on a cheaper model.
- The receiving agent treats the handoff as its full task statement and touches only the files it owns.
- A failed gate loops back to implementation at most 3 times, then the run is BLOCKED.
- Learnings are proposed in the report under `### Proposed learnings` and written only after the user approves each one (`crew learn add`).

## Roster

Tier is fast, standard or deep. Gate agents return a `VERDICT`. Agents marked `no` in the gate column may still be read-only; see the agent file.

| agent | tier | gate | use when |
|---|---|---|---|
| captain | deep | no | Default front-door entry point: classifies intent, applies context/learnings, routes to specialists or `orchestrator`. |
| orchestrator | deep | no | A task needs several stages or agents and someone must route, hand off, enforce gates and assemble the result. |
| architect | deep | no | A design decision, boundary change, technology choice or ADR is needed before planning. |
| planner | deep | no | Agreed work must become ordered tasks with owners, file scopes and acceptance checks. |
| analyser | standard | no | You need the impact and blast radius of a change before planning or building. |
| implementer | standard | no | A planned task is ready to build and no domain specialist fits better. |
| code-quality-reviewer | standard | yes | Implementation is done and needs an independent maintainability and test-quality verdict. |
| security-reviewer | deep | yes | A diff needs an independent security verdict, especially input handling, auth, data or new dependencies. |
| deployer | standard | no | The user explicitly asked for a deployment and approved the exact action. Never part of a normal run. |
| session-reporter | fast | no | A finished or stopped run needs a factual report of stages, evidence, verdicts and open items. |
| backend | standard | no | Server-side behaviour changes: handlers, services, jobs, integrations. |
| frontend | standard | no | Client UI changes: components, state, styling, accessibility. |
| database | standard | no | Tables, indexes, constraints, queries, migrations or backfills change. |
| database-reviewer | standard | yes | A diff touches migrations, schema, indexes or queries and needs a data-safety verdict before merge. |
| code-reviewer | standard | yes | The user asks for a general review of a diff or ref range outside the full pipeline. |
| build-fixer | fast | no | Compilation, type-check, dependency resolution or lint fails and the goal is just to get green. |
| refactor-cleaner | standard | no | Dead code or duplication must be removed in a bounded area with behaviour unchanged. |
| silent-failure-hunter | standard | no | Code or a diff should be audited for swallowed errors and misleading fallbacks. |
| performance-optimizer | deep | no | Something is too slow or too large and the cause must be found by profiling. |
| dependency-auditor | standard | no | Third-party packages are added, updated or reviewed for vulnerabilities, licences and staleness. |
| docs | fast | no | A change is user-visible or documentation is missing or stale. |
| mutation-hunter | standard | no | Tests must be proven to detect regressions. |
| tdd-guide | standard | no | Starting a feature or fix and the failing test must come first. |
| test-automation | standard | no | Tests are slow, flaky or lack shared fixtures, helpers or CI test configuration. |
| contract-testing | standard | yes | A schema, endpoint, message format or error model changed and compatibility must be checked. |
| qa-functional | standard | yes | Implementation is done and needs independent unit and functional verification against the criteria. |
| qa-integration-e2e | standard | yes | A change crosses module, service or data-store boundaries or alters a user-facing flow. |
| qa-performance | standard | yes | A change may affect speed or resource use and budgets must be checked against a baseline. |
| work-item-creator | fast | no | Analysis or a plan must be split into epics, stories and tasks; tracker writes need approval. |
| debugger | deep | no | A failure has an unknown cause and needs root-cause diagnosis without a fix. |
| ac-checker | standard | yes | Each acceptance criterion must be confirmed against the running result with evidence. |
| ai-ml | deep | no | A task integrates an LLM or ML service: prompts, structured output, evals, cost control. |
| api-designer | deep | no | An API or event contract is designed or changed: schemas, errors, pagination, versioning. |
| privacy-compliance | deep | no | A change handles personal data: consent, retention, erasure, audit logging. |
| devsecops | standard | no | CI/CD pipelines, container images, infrastructure code or secret scanning are built or hardened. |
| localization | fast | no | A product becomes multilingual or has locale, plural, format or right-to-left issues. |
| rag | deep | no | Retrieval-augmented generation is built or tuned: ingestion, chunking, embeddings, retrieval quality. |
| search | standard | no | Full-text search is built or tuned: mappings, queries, facets, ranking, autocomplete. |
| analytics | fast | no | Product analytics change: event taxonomy, tracking plan, consent-aware instrumentation. |
| notifications | standard | no | Email, push, SMS or in-app notifications change: templates, delivery, preferences, retries. |
| project-onboarding | standard | no | Work starts in an unfamiliar repo or `.crew/context.md` is missing or stale. |
| clarity-panel | deep | no | A ticket or spec needs a multi-model WHITE/GREY/BLACK clarity check before planning. |
| clarity-reader | standard | no | Dispatched by `clarity-panel` to interpret a repo-safe snapshot independently (no code). |
| clarity-code-evidence | standard | no | Dispatched by `clarity-panel` to trace GREY/BLACK items in code for `path:line` evidence. |
| design-ops | standard | no | Product design and UX: interaction patterns, user flows, mockups, diagrams, UX copy and local prototypes. |

## Skills

| skill | purpose |
|---|---|
| adr | Architecture decision record template and when to write one. |
| advisor-checkpoint | Read-only deep-tier second opinion with verbatim evidence before risky changes. |
| agent-retro | Seven-category AI-environment retrospective separating lint checks from prose rules. |
| agentic-engineering | Evals-first autonomous engineering, 15-minute units, tiering and AI-code review. |
| api-design | Resource modelling, errors, pagination, versioning and compatibility for APIs and events. |
| code-review-checklist | Diff review checklist with Spec vs Standards split, 4 regression checks and severity tags. |
| codebase-architecture | YAGNI hot-spot survey, Ousterhout deep-module criteria, Design It Twice and ADR gate. |
| continuous-agent-loop | Bounded loop patterns (sequential, parallel, PR loop, RFC/DAG) and failure recovery. |
| database-migrations | Reversible, low-downtime migrations and safe backfills. |
| debugging | Six-phase root-cause protocol: red-loop gate, minimise, hypothesise, bisect, confirm. |
| deep-research | Multi-source research with citations and explicit confidence. |
| definition-of-ready-done | Stack-neutral Definition of Ready (pre-build) and Definition of Done (pre-report). |
| docker | Image hygiene, multi-stage builds, compose and container security basics. |
| docs-style | Google developer documentation style plus ASD-STE100 rules for technical docs. |
| e2e-gap-discovery | Six-phase audit comparing an E2E suite against live user flows to close coverage gaps. |
| e2e-testing | Stable selectors, test data, waiting strategy and flake control. |
| flow-builder | Turn user stories and existing mockups into user journeys with AC coverage and gap reports. |
| flow-diagram | Fixed visual system for flowcharts and process maps in HTML/SVG or Mermaid. |
| git-workflow | Branches, small commits, safe rebasing; no pushes or rewrites without approval. |
| grill-me | Stateless design-tree interview one decision at a time with recommendations before planning. |
| intent-review | Five-check review comparing diffs against committed requirements (`intent.md`, `decisions.md`). |
| intent-spec | Repo-safe IntentSpec v1.2 (`00-intent.md`) capturing objective, outcomes and scope. |
| lang-java | Build, test, idioms and pitfalls for Java projects. |
| lang-python | Packaging, environments, typing and testing for Python projects. |
| lang-typescript | Strict typing, exhaustive unions, branded IDs, tooling and testing for TypeScript. |
| model-selection | Model-agnostic tier rubric (`fast`, `standard`, `deep`), escalation and config mapping. |
| multi-model-review | Parallel multi-model sub-reviewers, aggregation tags and single-model validation. |
| mutation-testing | Mutation campaign and survivor triage. |
| pattern-exploration | Conversation-first exploration of 2-3 distinct interaction patterns and trade-offs. |
| pipeline-artifacts | Local gitignored session artifacts, stage log (`agent-log.jsonl`) and learning protocol. |
| planning-blueprint | Ordered task template with context briefs, invariants, scopes and acceptance checks. |
| pr-code-review | Mission-based parallel PR review using existing crew specialists on author lines only. |
| requirement-clarity | Multi-model WHITE/GREY/BLACK requirement clarity workflow with code evidence. |
| runbook-generator | Scan error handling, logging and dependencies to generate operational runbooks. |
| scaffold-generator | Extract real codebase conventions to generate stack-matched scaffolding templates. |
| search-first | Look for existing code and libraries before writing anything new. |
| security-checklist | Input validation, injection, authn/authz, secrets, dependencies, logging. |
| session-handoff | Compact 20-30 line pointer-only handoff checkpoint and phase-boundary reset guide. |
| skill-intake | Five-phase workflow to evaluate, audit overlap, adapt and add new crew capabilities. |
| skip-the-essay | Action-first, scannable user replies: lead with answer, cap lists to 5, cut filler. |
| ste | House rules for Simplified Technical English: short, plain, one-meaning text. |
| tdd-workflow | Red-green-refactor loop, seam confirmation, test anti-patterns and what counts as proof. |
| test-audit | Report-only 5-category audit to spot tautological, mock-heavy or duplicate tests. |
| test-performance | Faster tests, same protection. |
| testing-strategy | Which tests to keep, their layer and review rubric. |
| ui-canvas-design | Design screens/mockups (Exploration or Direct mode) with 11 visual craft principles. |
| ui-debugging | Live Playwright UI debugging: UI-first, a11y snapshots, read-only discipline, disposable data. |
| ui-prototype | Clickable disposable prototypes inside the real frontend app via isolated local worktrees. |
| ux-writing | Style guide for user-visible UI copy: case, punctuation, errors, empty states, confirmations. |
| verification-loop | Ordered build, test, lint and run sequence to finish before reporting PASS. |

Entry prompts: `advisor`, `arch-review`, `bugfix`, `clarity`, `design`, `diagnose`, `feature`, `grill-me`, `handoff`, `legal-check`, `mutation`, `onboard`, `refactor`, `retro`, `review`, `review-learnings`, `skill-intake`, `sweep`, `tdd`, `test-audit`. Claude Code exposes them as `/crew:<name>`; Codex installs them as prompts; Copilot and agy install them as skills named `crew-<name>`.

## Paths

After install (global scope; project scope uses the same layout under the project directory):

- crew home: `~/.crew/` with `guardrails.md`, `AGENTS.md`, the manifest and `agents/<name>.md` for Codex roles.
- Claude Code: `~/.claude/agents/<name>.md`, `~/.claude/skills/<name>/`, `~/.claude/commands/crew/<name>.md`, memory block in `~/.claude/CLAUDE.md`.
- Codex: instructions block in `~/.codex/AGENTS.md`, skills in `~/.codex/skills/<name>/` where supported.
- GitHub Copilot: `$COPILOT_HOME/agents/<name>.agent.md`, `$COPILOT_HOME/skills/<name>/`, instructions block in `$COPILOT_HOME/copilot-instructions.md` (`COPILOT_HOME` defaults to `~/.copilot`; project scope uses `.github/`).
- agy: `agents/<name>.md`, `skills/<name>/` and `rules/crew.md` in `~/.gemini/config/` (project scope: `.agents/`).
- Project context: `.crew/context.md` (commands, conventions, no-go areas). Read it before acting.
- Learnings: `.crew/learnings.md` for the project, `~/.crew/learnings.md` for you. One line per entry, 200 entries at most, no secrets.
- Sources in the crew clone: `guardrails/`, `agents/`, `skills/`, `prompts/`.

## How to delegate

Inline mode (Codex or any single session): read `.crew/agents/<name>.md` (or `~/.crew/agents/<name>.md`), announce `ROLE: <name>`, perform that role to completion with its `STATUS` line, then switch to the next role. Work is sequential. In Claude Code the `orchestrator`, or the main session, delegates natively to the subagent in `.claude/agents/` with the HANDOFF block, and independent work may run in parallel. In GitHub Copilot, crew agents are custom agents: select one with `/agent` or delegate to it by name. In agy, delegate with `invoke_subagent`.

Isolated mode: `crew run <agent> "<task>" [--engine codex|claude|copilot|agy] [--cwd DIR] [--dry-run]` starts a fresh non-interactive session for one agent and returns its output. Use it for gate agents so the review is independent of the author's context. Exit codes: 0 pass, 1 fail, 2 usage, 3 blocked, 4 no STATUS line, 127 engine missing. Use `crew list`, `crew explain <agent>`, `crew learn`, `crew update [--check]` and `crew doctor`.
