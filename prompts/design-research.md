---
name: design-research
description: Run an iterative Design Research -> HTML Mockup -> Refinement -> Implementation workflow with plain-language direction discovery and a strict 100%-clarity gate before touching project code.
agent: orchestrator
argument_hint: <page/component/feature, goal, constraints, mode: ANALYSIS_ONLY | IMPLEMENT>
---

Run a multidisciplinary, iterative Design Research -> HTML Mockup -> Implementation workflow for the request below.

Request:

$ARGUMENTS

### Hard rules
- **Never edit project source files during research or refinement.** Keep the repository read-only until every decision is 100% clear, the standalone HTML mockup is approved, and the user explicitly authorises `IMPLEMENT`.
- **Ask in plain, casual language — zero design jargon.** Assume the user is not a designer. Talk about feelings, compactness vs breathing room, everyday tools and real tasks, adapting each next question to what they just answered.
- **Always show a standalone HTML mockup first** (written outside the project source tree, styled with the project's real tokens and realistic data) and keep refining it with the user.
- **Run the same mini-loop for every part refined** (cards, filters, header, states, mobile): short plain-language check -> focused reference research -> updated HTML mockup -> critical review -> user feedback.

### Context fields to confirm
Extract from the request or verify directly in the repository before asking:
- **Project / repository:** current repo (or named path)
- **Page / component / feature:** target surface
- **Goal:** problem to solve
- **Additional constraints:** optional
- **Mode:** `ANALYSIS_ONLY` (default) or `IMPLEMENT` (only unlocked after 100% clarity and HTML mockup approval)

### Workflow stages
Coordinate without spawning redundant agents. Use full `HANDOFF` blocks for every delegation and state which stage you are in:

1. **Intake & plain-language direction discovery.** Read `.crew/context.md`, `.crew/learnings.md` and inspect the repo (and any attached screenshot). Then run an adaptive, friendly conversation (1-2 short, jargon-free questions per turn, each with a simple `->` suggestion) to understand the desired feel, compactness, visual vs operational priority and edge cases. Branch each question from the previous answer. Stop asking once the direction is clear and summarise the confirmed preferences.
2. **Design research and comparative analysis.** Delegate to `agent:design-ops` using `skill:design-research` (paired with `skill:ui-canvas-design` and `skill:ux-writing`). Gather 5-10 real references aligned with the user's desired feel, compare across all 13 design dimensions and propose a justified Design Direction (or 2-3 distinct options) without copying one reference wholesale. Never fabricate URLs, screenshots or features.
3. **Technical investigation (read-only).** Delegate to `agent:planner` (and `agent:architect` only if a structural boundary or dependency decision arises) using `skill:design-research` and `skill:search-first`. Inspect the real frontend stack, design tokens, reusable components and CSS conventions so the mockup matches the actual product.
4. **Disposable HTML mockup & per-part refinement loop.** Have `agent:design-ops` build a standalone, self-contained HTML mockup outside the project's source tree (using the project's real tokens, realistic data, direction/state/viewport switchers). Present it to the user and iterate. For **every part the user wants to refine**, run the same loop: quick plain-language clarification -> focused design research (3-5 references) -> updated HTML mockup -> critical check -> user feedback. Do not touch any project file during this loop.
5. **100%-clarity & mode gate.**
   - **`ANALYSIS_ONLY` (or while anything is still uncertain):** Never edit repository files. Deliver the 9-section report from `skill:design-research` (including the mapping table, 7-step plan, HTML mockup path and list of files that would be affected) and stop with `STATUS: PASS`.
   - **`IMPLEMENT`:** Only proceed when (a) zero open design questions remain, (b) the user explicitly approves the latest HTML mockup, (c) the implementation mapping table and 7-step plan (`skill:planning-blueprint`) are presented, and (d) the user explicitly confirms editing the codebase.
6. **Implementation (`IMPLEMENT` only).** Delegate test-first to `agent:tdd-guide` and `agent:implementer` following the 7-step order (structure -> components -> styles/tokens -> interactions -> responsiveness -> accessibility/states -> visual refinement against the approved HTML mockup). Reuse existing components and tokens; never sacrifice accessibility, responsiveness or maintainability for visual effects. Run tests, lint and build (`skill:verification-loop`) and fix any issues introduced.
7. **Review and live verification gates (`IMPLEMENT` only).** Run `agent:code-reviewer` and `agent:ac-checker` (walking the running UI to compare live against the approved HTML mockup, states, responsiveness and accessibility). Both gates must return `VERDICT: PASS` (at most 3 fix loops, then `STATUS: BLOCKED`).
8. **Final report.** Deliver the 9-section report defined in `skill:design-research`, plus the stage log, verified command outcomes and gate verdicts.

Rules: follow the crew guardrails. Do not install dependencies, edit repo files before mockup approval, push, deploy or write outside the agreed scope without explicit user approval. Never declare the task done only because the code compiles — the delivered UI must match the approved HTML mockup and Design Direction.

