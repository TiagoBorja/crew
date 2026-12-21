---
name: e2e-gap-discovery
description: Six-phase audit comparing an existing E2E test suite against a live business flow to find untested states, boundary rules and error paths. Use when hardening E2E coverage for a flow or closing regression gaps.
tags: [testing, e2e]
---

# E2E gap discovery

Systematic method for finding what an existing E2E suite does **not** cover for a real user flow, then closing those gaps with convention-matching specs. Not for initial E2E framework setup (use `skill:e2e-testing`) or unit-level red-green work (use `skill:tdd-workflow`).

## Six-phase workflow
### Phase 1 — Map current coverage
1. Locate the spec directory for the target flow.
2. List every test suite and test title to establish the *asserted* coverage baseline, grouped by sub-feature.
3. Note existing fixture factories and page objects so you reuse and extend them instead of duplicating setup.

### Phase 2 — Walk the real flow live
4. Run against a real local or test instance with realistic test data (never production without explicit approval).
5. Walk every screen, tab, modal and state transition a user can reach: forms, validation messages, conditional fields, role-gated controls and recovery buttons.
6. Record every data-driven state or branch encountered (record status, entity type, feature flags), not just simple navigation.

### Phase 3 — Diff and prioritise
7. Compare observed live states against Phase 1's asserted baseline; anything observed but unasserted is a gap.
8. Cross-check source code (templates, form validators, route guards, state machines) for rare error paths or boundary conditions missed in a manual walk.
9. Rank gaps by risk: data-correctness and security/permission gaps first, then user-facing validation, then layout/cosmetic.

### Phase 4 — Close gaps
10. Add focused tests inside the existing spec file that owns that sub-feature before creating a new file.
11. Extend existing fixture/mock factories with an `overrides` parameter rather than duplicating literal objects.
12. Match the surrounding file's conventions (naming, AAA structure, selectors, assertion style). Local consistency beats introducing a second style.

### Phase 5 — Verify
13. Run each new or modified spec individually first, then the affected regression suite. Only an actual passing execution counts as closing a gap (`skill:verification-loop`).
14. Confirm `git diff --name-only` contains only the intended spec and fixture files.

### Phase 6 — Quality pass
15. Re-read the diff against project coding standards (no unnecessary `any`, no fixed sleeps, no leftover debug code).
16. Run the repository's real lint and type-check commands and quote the outcomes.

## Seven common gap categories
- **Validation boundaries:** min/max length, exact numeric limits, required fields, format errors.
- **State-dependent UI:** controls shown, hidden or disabled by record status, entity variant or feature flag.
- **Multi-entity / union variants:** assert every variant, not only the default one.
- **Recovery / resubmission flows:** retrying after network failure, validation rejection or partial error.
- **Cross-field side effects:** editing one field updates dependent sections, totals or timeline entries.
- **Confirmation and destructive actions:** cover both "confirm" and "cancel without losing data".
- **Persistence reflection:** confirm a saved change appears on summary, overview or reloaded views, not only in the form toast.
