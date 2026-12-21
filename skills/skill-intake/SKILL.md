---
name: skill-intake
description: Five-phase workflow to evaluate, audit overlap, adapt and add a new skill, agent or prompt without duplicating capabilities or exceeding limits. Use when importing an external skill or designing a new capability for crew.
tags: [process, authoring]
---

# Skill and agent intake

Repeatable workflow for evaluating, adapting and adding a new skill, agent or entry prompt without bloating the roster or duplicating existing capabilities.

## Phase 1 — Objective discovery
Clarify up to five points before designing files (skip any already answered):
1. **Problem and outcome:** What exact gap does this solve and what observable behaviour changes?
2. **Right home:** Does it apply across projects (belongs in crew), only one repo (belongs in `.crew/context.md`), or only one person (belongs in personal notes)?
3. **External source (if porting):** Repository URL, licence and which parts are wanted vs out of scope.
4. **Activation:** On-demand skill (`skills/`), user-invoked prompt (`prompts/`), or distinct specialist role (`agents/`)?
5. **Before -> After example:** One concrete scenario proving the addition helps.

If the capability belongs in a single project's `.crew/context.md` rather than crew, stop and recommend that instead.

## Phase 2 — Overlap audit (read-only)
1. Inspect `AGENTS.md`, `agents/`, `skills/` and `prompts/` for name collisions and overlapping domains.
2. Read any existing skill or agent covering adjacent ground.
3. Classify honestly before writing:
   - **Already covered:** Point to the existing skill/agent and stop unless a real gap remains.
   - **Extend existing:** Add a focused section to an existing skill or agent instead of creating a duplicate.
   - **Coexists:** Define explicit boundaries so both skills work standalone and together without clashing.
   - **Net-new:** Proceed to Phase 3 and 4 with the leanest slot.

## Phase 3 — External adaptation checklist
When adapting open-source material:
1. **Licence and attribution:** Verify a permissive licence (MIT, Apache-2.0, CC BY 4.0) and record the source URL and licence near the top. Never copy unlicensed or proprietary text.
2. **Strip harness lock-in:** Remove tool-specific hooks, hardcoded model IDs, editor plugins and shell installers.
3. **Keep stack-neutral:** Map to crew's abstract tiers (`fast`, `standard`, `deep`) and capabilities (`read`, `search`, `edit`, `shell`, `web`, `mcp`). Remove company, client or product names.
4. **Guardrail precedence:** State that crew guardrails (`STATUS`, `VERDICT`, approvals, verification, secrets) always outrank imported rules.
5. **Secret hygiene:** Zero tokens, internal URLs or personal data.

## Phase 4 — Slot selection and size budget
Pick the leanest slot:
- Repeated procedure or checklist -> `skills/<name>/SKILL.md` (body <= 20,480 bytes).
- User-triggered entry workflow -> `prompts/<name>.md`.
- Distinct role with its own tool/gate boundaries -> `agents/<name>.md` (body <= 12,288 bytes, exact 6 sections).

Check `AGENTS.md` size: `scripts/lint.sh` enforces `AGENTS.md < 16384` bytes (L09) and 1:1 Roster and Skills table sync (L08).

## Phase 5 — Author, verify and confirm
1. Write the source files following crew frontmatter and section rules (single-line YAML, flow lists, `Use when`/`Use for` descriptions <= 300 chars, LF endings, no tabs).
2. Update `AGENTS.md` (Roster/Skills tables and prompt list), `README.md` and `CHANGELOG.md`.
3. Add explicit compatibility notes to any overlapping skill.
4. Run the full verification sequence:
   - `./scripts/lint.sh` (0 errors)
   - `./scripts/check-terms.sh --all` (0 hits)
   - `./tests/run.sh` (all green)
5. Ask for explicit user approval before committing, pushing or opening a PR (`skill:git-workflow`).
