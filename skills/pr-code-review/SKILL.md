---
name: pr-code-review
description: Mission-based parallel PR review that dispatches existing crew specialist agents by diff content, reviews only author-changed lines with a mandatory double-check pass, and merges findings into one report. Use for thorough PR reviews.
tags: [review, pr]
---

# Mission-based PR code review

Coordinates a structured, parallel pull-request review using crew's existing specialist agents — one focused mission per responsibility — so no single reviewer tries to check everything at once. Read-only; never post PR comments or submit reviews without explicit user approval.

## Options
The user may pass optional modifiers alongside a PR number, URL, branch or ref range:
- `missions=all` — run every applicable mission including opt-in ones.
- `missions=<list>` — run only named missions (for example `missions=security,bugs` or `missions=design`).
- `missions=none` — quick summary of the diff only, no specialist agents.
- `file=<path>` — restrict review to one file.
- `nits=on` — include `[minor]`/`[nit]` polish items (omitted by default to reduce noise).

## Step 1 — Build the review pack (lead only)
Before dispatching any mission agent, collect once and share with every mission:
1. **Diff and author lines:** exact diff (`git diff <base>...HEAD` or PR diff) with added/modified line numbers clearly identified. Missions review **only the lines the PR author wrote or changed**, using surrounding code solely for context.
2. **Intent and requirements:** PR title/description, linked ticket or `docs/requirements/<ID>/` (`skill:intent-review`) and `.crew/context.md`.
3. **Diff size:** count author-changed lines: `S` (< 100), `M` (100-400), `L` (> 400).
4. **Independent pass rule:** Do not feed existing PR review comments into Pass 1 so missions are not anchored by prior discussion.

## Step 2 — Select missions from the diff
| Mission | Crew agent | Auto-run condition |
|---|---|---|
| **Security** | `agent:security-reviewer` | Always |
| **Bugs & acceptance criteria** | `agent:code-reviewer` | Always (also runs `skill:intent-review` when requirements exist) |
| **Duplication** | `agent:refactor-cleaner` | Always |
| **Blast radius / breaks others** | `agent:analyser` | Always |
| **Test value** | `agent:tdd-guide` | Always (applies `skill:test-audit` criteria, read-only) |
| **Messy & dead code** | `agent:code-quality-reviewer` | `M`/`L` diffs, or when `missions=all` |
| **Silent failures** | `agent:silent-failure-hunter` | Author lines touch `catch`, fallback, retry, timeout, optional unwrap or default-on-error |
| **API / event contracts** | `agent:contract-testing` | Author lines touch HTTP endpoints, DTOs, OpenAPI, client models or message schemas |
| **Database & query performance** | `agent:database-reviewer` | Author lines touch SQL, migrations, ORM entities, repositories, transactions or loops over queries |
| **i18n & UI** | `agent:localization` | Author lines touch translation files, templates, styles or UI components |
| **Design challenge** | `agent:architect` | Opt-in (`missions=design` or `missions=all`) |

## Step 3 — Dispatch in parallel with mandatory two-pass check
Send each selected mission a complete HANDOFF block (`reads_only`, strict author-lines scope) in parallel when the harness supports parallel subagents (or via isolated `crew run <agent> -` calls). Instruct every mission to perform:
- **Pass 1 (Find):** Inspect author lines in full file context for its single responsibility only.
- **Pass 2 (Double-check):** Re-verify every candidate finding against actual code, callers and types. Drop speculative or out-of-scope claims before returning.

## Step 4 — Cross-check and emit one merged report
1. Deduplicate findings across missions (keep the most specific mission owner).
2. Confirm every blocking finding (`[critical]` or `[major]`) cites a real `path:line` inside the author's changed lines (or a direct broken caller verified by `agent:analyser`).
3. Present one clean report grouped by mission (`skill:skip-the-essay` for scannability, never dropping `[critical]` or `[major]` items), plus `## Intent conformance` when requirements exist and a clear overall `VERDICT: PASS | FAIL`.
4. Never post comments to GitHub or another code host unless the user explicitly approves the exact text.
