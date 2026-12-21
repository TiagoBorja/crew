---
name: definition-of-ready-done
description: Stack-neutral Definition of Ready (checked before implementation) and Definition of Done (checked before merge, deploy or final report). Use when scoping work or confirming a pipeline run is complete.
tags: [process, quality]
---

# Definition of Ready and Definition of Done

The `agent:orchestrator` enforces both checklists at the ends of a pipeline run. When `.crew/context.md` sets stricter project rules (for example a higher coverage floor or mandatory integration suite), the project rules win.

## Definition of Ready (before implementation)
Confirm before dispatching implementation agents:
- [ ] Work is independent, negotiable, valuable, estimable, small and testable (INVEST).
- [ ] Description states who, what and why.
- [ ] Acceptance criteria exist and are concrete and testable.
- [ ] Dependencies and no-go areas (`.crew/context.md`) are identified and unblocked.
- [ ] Design or contract specs (UI mockups, API schemas) are available where relevant.
- [ ] For non-trivial or ticket-driven work: open ambiguities were resolved via `skill:grill-me` or `agent:clarity-panel`, and `00-intent.md` (`skill:intent-spec`) has no blocking `OPEN QUESTION:` left.

If not Ready, stop `STATUS: BLOCKED` or route to `agent:analyser` / `agent:planner` to close the gap. Do not build around silent guesses.

## Definition of Done (before merge, deploy or final report)
Confirm before reporting `STATUS: PASS`:
- [ ] Build, type-check and lint pass with quoted real command output (`skill:verification-loop`).
- [ ] Relevant test suites pass, with failing-then-passing proof for new behaviour and bug fixes (`skill:tdd-workflow`).
- [ ] Coverage meets the project floor in `.crew/context.md` (default guidance: >= 80% line / >= 70% branch on new or changed logic when coverage tooling exists).
- [ ] Every acceptance criterion and `00-intent.md` outcome is verified with concrete evidence (`agent:qa-functional`, `agent:ac-checker`).
- [ ] Zero `[critical]` or `[major]` findings remain open across required review gates (`agent:code-quality-reviewer`, `agent:security-reviewer`, `agent:database-reviewer`, `agent:contract-testing`).
- [ ] Code diff is minimal, dead code left by the change is removed and no secrets or personal data appear anywhere.
- [ ] User-visible changes have updated docs and changelog entries (`agent:docs`, `skill:docs-style`).
- [ ] Any external write, push, PR or deploy has explicit user approval.
