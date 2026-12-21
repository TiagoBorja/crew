# Changelog

All notable changes to this project are recorded here.
The format follows Keep a Changelog; versions follow semantic versioning.

## [0.2.0] - 2026-12-21

### Added
- Requirement clarity panel agents: `clarity-panel`, `clarity-reader`, and `clarity-code-evidence` (multi-model WHITE / GREY / BLACK ratings with code-evidence verification).
- 22 new skills:
  - Output and workflow: `skip-the-essay` (fast-scan action-first replies, adapted from MIT `ayghri/i-have-adhd`), `grill-me` (stateless design-tree pre-plan interview, adapted from MIT `mattpocock/skills`), `skill-intake` (5-phase capability intake and overlap audit), `session-handoff` (20-30 line pointer-only checkpoints and phase-boundary guide), `agent-retro` (7-category AI-environment retrospective).
  - Requirements and intent: `requirement-clarity`, `intent-spec` (repo-safe IntentSpec v1.2 `00-intent.md`), `intent-review` (5-check intent conformance review), `definition-of-ready-done`, `pipeline-artifacts`.
  - Review, architecture and testing: `multi-model-review`, `pr-code-review` (mission-based parallel PR review using existing crew specialists), `advisor-checkpoint` (read-only deep-tier second opinion), `codebase-architecture` (YAGNI hot-spot and Ousterhout deep-module audit), `test-audit` (report-only 5-category test value audit), `e2e-gap-discovery`.
  - Orchestration, docs and generators: `continuous-agent-loop` (including RFC/DAG loops), `agentic-engineering`, `docs-style` (Google developer documentation style + ASD-STE100), `flow-diagram`, `runbook-generator`, `scaffold-generator`.
- 10 new entry prompts: `grill-me`, `clarity`, `diagnose`, `test-audit`, `advisor`, `arch-review`, `retro`, `handoff`, `skill-intake`, `review-learnings`.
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
