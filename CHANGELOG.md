# Changelog

All notable changes to this project are recorded here.
The format follows Keep a Changelog; versions follow semantic versioning.

## [Unreleased]

### Added
- Antigravity CLI target (`install.sh --target agy`, also part of `all`): custom agents, skills, entry prompts as `crew-<name>` skills and an always-on rule file `rules/crew.md`, under `~/.gemini/config/` or the project `.agents/`.
- `crew run --engine agy`, an `agy` check in `crew doctor` and an `agy` line in `crew explain`.
- Config keys `AGY_MODEL_FAST|STANDARD|DEEP` (agent files: `inherit`, `flash` or `pro`) and `AGY_RUN_MODEL_FAST|STANDARD|DEEP` (`crew run`: a name from `agy models`). Old config files work without them.
- agy 1.6.4 was checked with a temporary `HOME`: `agy agents` lists all 45 agents, and `agy plugin validate` shows no errors for the rendered agents, skills and rule. Not checked: a live `crew run --engine agy` and its deny rules, because they need a login.
- Testing intelligence: agent `mutation-hunter`, prompt `mutation` and skills `testing-strategy`, `mutation-testing` and `test-performance`.
- `mutant.sh` in `mutation-testing`: runs mutants in a disposable git worktree with a timeout, restore and dirty checks, and verifies that the original repository did not change.
- Mutation tiers (Normal, Targeted, Deep) in `testing-strategy`.
- `mutant.sh run` reports `KILLED` only with a green baseline and a matching assertion, gives `ERROR` for failures it cannot attribute, and passes a minimal environment to the test command.
- Behaviour coverage map, E2E curation, redundancy check and removal workflow in `test-audit`.
- Prompt `legal-check`: 20-point legal, privacy, consumer and accessibility audit of a public site. It is read-only until the user approves the fixes.

### Changed
- CI runs on Linux only. The hosted macOS runner often did not start the job.
- `tdd-guide`, `tdd-workflow` and the `tdd` prompt add a test only where existing tests do not protect the behaviour.
- `tdd-workflow`, `test-audit`, `tdd-guide`, `code-quality-reviewer`, `qa-functional` and `test-automation` point to the new testing skills.
- `e2e-testing` says which E2E tests are worth keeping, how to move or remove one safely and how to keep mocks true to the backend.
- The approval guardrail covers changes to business rules. `code-quality-reviewer` reports a behaviour change that the user did not approve.
- `testing-strategy` keeps one test of a production component that test configuration replaces. `test-audit` keeps every covered input when you merge tests.
- `orchestrator` gives each parallel agent its own temporary folder and keeps the branch under test still while a gate runs.

## [0.2.0] - 2026-12-21

### Added
- Front-door router and model-agnostic orchestrator agent `captain`: checks crew freshness (`crew update --check`), loads `.crew/context.md` and learnings (`crew learn list`), classifies intent via the full intent matrix, runs Stage 0 `clarity-panel` on direct ticket intake, routes with cost-aware tiering (`fast`/`standard`/`deep` via `model-selection`), delegates multi-file/gate-based delivery to `orchestrator`, and closes the learnings loop after committed runs.
- Cross-harness per-tier routing in `bin/crew` and `~/.crew/config`: optional `RUN_ENGINE_FAST|STANDARD|DEEP` keys let one session mix `claude`, `codex` and `copilot` by tier automatically, plus `--model` and optional `engine:` / `model:` keys in HANDOFF blocks.
- CLI commands in `bin/crew`:
  - `crew explain <agent> [--cwd DIR]`: inspects tier, effective engine/model route, per-engine models from `~/.crew/config`, capabilities, skills and project overrides.
  - `crew learn list|search|add|stats`: manages `.crew/learnings.md` and `~/.crew/learnings.md` with tag filtering, deduplication, secret/denylist checks and the 200-entry cap.
  - `crew update [--global|--project [DIR]] [--target T] [--dry-run] [--check]`: read-only freshness/drift check for both global and project installs, and safe `--update` wrapper around `install.sh`.
- Product design and UX agent `design-ops` (with entry prompt `design`) plus 6 Design/UI/UX skills: `pattern-exploration`, `flow-builder`, `ui-canvas-design` (Exploration/Direct modes, 11 visual craft principles and 1:1 polish review), `ux-writing`, `ui-prototype` (local isolated `git worktree` prototypes) and `ui-debugging` (live Playwright UI debugging).
- `model-selection` skill: vendor- and model-agnostic tier rubric (`fast`/`standard`/`deep`), gate floor and escalation rules.
- Requirement clarity panel agents: `clarity-panel`, `clarity-reader`, and `clarity-code-evidence` (multi-model WHITE / GREY / BLACK ratings with code-evidence verification).
- Verification guardrail (`guardrails/60-verification.md`): honest test execution state labels (`EXECUTED-PASS`, `EXECUTED-FAIL`, `WRITTEN`, `NOT-RUN`, `NOT-EXECUTABLE`) and build provenance checks.
- 22 new engineering and workflow skills:
  - Output and workflow: `skip-the-essay` (fast-scan action-first replies, adapted from MIT `ayghri/i-have-adhd`), `grill-me` (stateless design-tree pre-plan interview, adapted from MIT `mattpocock/skills`), `skill-intake` (5-phase capability intake and overlap audit), `session-handoff` (20-30 line pointer-only checkpoints and phase-boundary guide), `agent-retro` (7-category AI-environment retrospective).
  - Requirements and intent: `requirement-clarity`, `intent-spec` (repo-safe IntentSpec v1.2 `00-intent.md`), `intent-review` (5-check intent conformance review), `definition-of-ready-done`, `pipeline-artifacts`.
  - Review, architecture and testing: `multi-model-review`, `pr-code-review` (mission-based parallel PR review using existing crew specialists), `advisor-checkpoint` (read-only deep-tier second opinion), `codebase-architecture` (YAGNI hot-spot and Ousterhout deep-module audit), `test-audit` (report-only 5-category test value audit), `e2e-gap-discovery`.
  - Orchestration, docs and generators: `continuous-agent-loop` (including RFC/DAG loops), `agentic-engineering`, `docs-style` (Google developer documentation style + ASD-STE100), `flow-diagram`, `runbook-generator`, `scaffold-generator`.
- 11 new entry prompts: `advisor`, `arch-review`, `clarity`, `design`, `diagnose`, `grill-me`, `handoff`, `retro`, `review-learnings`, `skill-intake`, `test-audit`.
- `ste` skill: house rules for Simplified Technical English; the docs, code-reviewer and session-reporter agents use it.
- Cost routing: the orchestrator sends each stage to the cheapest tier that fits, escalates one tier on a weak result and never lowers a gate.
- `crew run --tier fast|standard|deep` and an optional `tier:` key in the HANDOFF block.
- GitHub Copilot target (`install.sh --target copilot`, also part of `all`): custom agents (`<name>.agent.md`), skills, entry prompts as `crew-<name>` skills and a managed block in `copilot-instructions.md`, under `$COPILOT_HOME` (default `~/.copilot`) or the project `.github/`.
- `crew run --engine copilot`, `COPILOT_MODEL_FAST|STANDARD|DEEP` config keys and a `copilot` check in `crew doctor`.

### Changed
- Upgraded `planner` and `planning-blueprint` with per-unit `Context brief` (invariants + commands for cold execution), DoR checks, outcome tracing and rewrite-not-overlay discipline.
- Upgraded `code-reviewer`, `code-quality-reviewer`, `security-reviewer` and `code-review-checklist` with independent pass first, Spec vs Standards split, 4 mandatory regression checks, `multi-model-review`, `intent-review` and surgical-diff checks (`security-reviewer` retains single-model `[critical]`/`[major]` findings unless disproved).
- Upgraded `tdd-workflow` with seam confirmation and four named anti-patterns (implementation-coupled, tautological, mock drift, horizontal slicing).
- Upgraded `debugging` and `debugger` with the six-phase protocol (red-loop hard gate, input minimisation, ranked falsifiable hypotheses, `[DEBUG-<id>]` cleanup, seam-level regression tests).
- Upgraded `lang-typescript` with top-level imports, exhaustive `switch` (`assertNever`), and branded ID guidance.
- Upgraded `ac-checker` with a 7-row visual equivalence rubric (`VERIFIED` / `NOT VERIFIED` / `INCONCLUSIVE`), `docs` with `docs-style` and `runbook-generator`, `implementer` with surgical-diff and orphan cleanup checks, and user-facing agents with `skip-the-essay`.

### Known limitations
- Copilot CLI 1.0.99 was checked by hand with a separate `COPILOT_HOME`: it loads the rendered agents and `crew-<name>` skills, `--agent <name>` works, and `crew run --engine copilot` ran a worker (STATUS PASS, tests green) and a read-only gate (VERDICT, no file written). Not yet checked: whether text typed after `/crew-<name>` reaches the skill, and the Copilot app.
- The manifest tracks one global Copilot home; installing again with another `COPILOT_HOME` removes the files from the old home.

### Fixed
- `ac-checker`: proves a merge in another repository with `origin/main`, not with a working tree or `git branch --contains`.

## [0.1.0]

### Added
- 39 stack-neutral agents in four groups: pipeline, engineering, domain, setup.
- 17 skills and 6 entry prompts (`feature`, `bugfix`, `review`, `refactor`, `tdd`, `onboard`).
- Seven guardrails and the STATUS / VERDICT output contract with the HANDOFF block.
- `AGENTS.md` source with roster, delegation rules and paths.
- `install.sh` with `--global`, `--project`, `--target`, `--dry-run`, `--update`, `--uninstall`, `--link`; manifest, edited-file protection, managed blocks and exit codes 0-5.
- Renderers for Claude Code (subagents, skills, `/crew:<name>` commands, memory block) and Codex (instructions block, skills, prompts, profiles).
- `bin/crew` with `run`, `list`, `doctor`, `version`, `help`; inline and isolated (`crew run`) delegation.
- `~/.crew/config` tier-to-model overrides, `.crew/context.md` project context and `learnings.md` files.
- Source linter `scripts/lint.sh` (rules L01-L13, W01), secret and forbidden-term scanner `scripts/check-terms.sh`, commit hooks, test suite with fixtures and snapshots, optional smoke test, and CI on Linux and macOS.
- Repository skeleton: license, version file, ignore rules, readme.

### Known limitations
- The Claude Code and Codex CLI integrations are not yet verified against the real tools: Codex skills and prompts paths, `config.toml` profiles, `codex exec --profile --sandbox`, `claude -p --model --allowedTools --append-system-prompt`, `/crew:<name>` commands, and the Codex project-doc size limit.
- Smoke tests (`tests/smoke.sh`) only run with `CREW_SMOKE=1` and a real engine on `PATH`.
