---
name: intent-spec
description: Drafts a repo-safe IntentSpec v1.2 (00-intent.md) capturing objective, observable outcomes, constraints, edge cases, scope and verification from a ticket or request. Use when scoping work before planning so every stage verifies the same contract.
tags: [requirements, planning]
---

# IntentSpec (`00-intent.md`)

Turns a ticket or feature request into a compact, testable statement of **what must be true when the work is done**. Downstream stages verify against it: one test per outcome and resolved edge case, and zero changes inside `scope.outOfScope`.

Format follows [IntentSpec v1.2](https://intentspec.org/spec) (Markdown with YAML frontmatter).

## Rules
- **Source of truth:** When a ticket exists, the ticket stays the source of truth; `00-intent.md` is a derived working copy. Never write to external trackers from this skill.
- **Repo-safe always:**
  - No names, usernames or emails of people (use roles).
  - No customer data, account IDs, real monetary figures, secrets or internal URLs.
  - Paraphrase comments; keep neutral acceptance criteria wording.
- **Explicit markers for uncertainty:**
  - Unverified inferences -> `ASSUMPTION: <text>`.
  - Unanswered gaps or contradictions -> edge case with `expectedBehavior: "OPEN QUESTION: <text>"`.
  - User-confirmed resolutions (from `skill:requirement-clarity` or `skill:grill-me`) -> `DECISION: <text>`.
- **Describe outcomes, not solutions:** Keep class names, endpoints and implementation designs in the plan, not in `00-intent.md`.
- **Storage:** Keep working drafts in the local gitignored session folder (`.crew/sessions/<session>/00-intent.md`, see `skill:pipeline-artifacts`). Promote a sanitised copy to `docs/requirements/<ID>/intent.md` only when committing with the change after user approval.

## Parsing rules
- Checklist group headers are headings, not outcomes.
- Struck-out text goes to `scope.outOfScope`, never `outcomes`.
- When acceptance criteria and visual mockups conflict, follow the AC and record the conflict as a `constraints` item and an `OPEN QUESTION:`.
- Split vague ACs ("works as before", "standard behaviour") into separate observable outcomes, each testable by one test or check.

## Template
```markdown
---
id: <ticket-or-slug>
status: draft
version: 1
objective: "<one sentence: who gets what, and why>"
userGoal: "As a <role>, I want <goal> so that <benefit>."
problemSeverity: medium
outcomes:
  - "<observable state change 1>"
  - "<observable state change 2>"
constraints:
  - "MUST <non-negotiable rule>"
edgeCases:
  - scenario: "<boundary or failure condition>"
    expectedBehavior: "OPEN QUESTION: <what should happen?>"
scope:
  inScope:
    - "<module or user flow>"
  outOfScope:
    - "<explicitly excluded flow or sibling ticket>"
verification:
  - "<automated test or manual acceptance check>"
---

## Open questions
1. <question>

## Assumptions
1. <assumption>
```

## Lifecycle and consumers
1. Draft with `status: draft` at Stage 0/1 (carrying over every `GREY`/`BLACK` item from `00-clarity.md` when present).
2. Ask the user to answer or accept every `OPEN QUESTION:` and `ASSUMPTION:` before implementation. Record answers as `DECISION:` and advance `status: validated`.
3. Consumers:
   - `agent:planner` traces every unit to at least one outcome.
   - `agent:tdd-guide` maps each outcome and resolved edge case to a test that protects it, and writes a failing test only where protection is missing (never guesses an open question).
   - `agent:qa-functional` and `agent:ac-checker` verify every outcome and verification item with evidence.
   - `agent:code-reviewer` and `agent:code-quality-reviewer` run `skill:intent-review` to catch out-of-scope edits and contradicted decisions.
4. Set `status: verified` only after all gates return `VERDICT: PASS`.
