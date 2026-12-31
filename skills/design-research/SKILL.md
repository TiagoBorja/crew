---
name: design-research
description: Adaptive, plain-language UI/UX direction discovery, external reference research, iterative HTML mockups and codebase feasibility mapping. Use when researching visual references, refining UI iteratively in throwaway HTML mockups, or mapping a design direction to an existing frontend stack.
tags: [design, ux, research, frontend]
---

# Design research

A structured, iterative workflow to clarify what a screen should feel like in plain language, research real visual and UX references, test ideas in disposable HTML mockups outside the codebase, and map the approved direction onto the existing frontend stack.

Crew guardrails (`STATUS`, `VERDICT`, approvals, honesty, secrets, verification) always override this skill.

## Hard rules
- **Never touch project source files during research or refinement.** Keep the repository strictly read-only until every decision is 100% clear, the HTML mockup is explicitly approved and the user gives explicit permission to implement.
- **Always validate visually in a disposable HTML mockup first.** Write standalone HTML mockups outside the project source tree (for example in a session artifacts or temp folder, never modifying tracked repo files).
- **Zero silent assumptions.** If anything about feel, compactness, priority, layout or states is still unclear, ask before moving forward.
- **Plain, friendly questions — no design jargon.** Assume the person answering is not a designer. Talk about feelings, everyday product comparisons and real tasks, not terms like "modular scale", "visual rhythm", "affordance" or "grid gutters".
- **Repeat the full loop for every part refined.** Whenever the user focuses on a specific part (cards, toolbar/filters, header, states, mobile view, modals), run the same loop again for that part: quick plain-language check -> focused reference research -> updated HTML mockup -> critique -> user feedback.

## Context intake
Before asking questions, read `.crew/context.md` and inspect the repository (and any attached screenshot) so you never ask for facts you can verify yourself. Capture:
- **Project / repository:** path or name.
- **Page / component / feature:** what is being built or improved.
- **Goal:** the user or product problem to solve.
- **Constraints:** brand, accessibility, browser, performance or timeline limits (optional).
- **Mode:** `ANALYSIS_ONLY` (default; strictly read-only on repo files) or `IMPLEMENT` (unlocked only after 100% clarity, HTML mockup approval and explicit user confirmation).

## Phase 1 — Adaptive direction interview (plain language)
Run a short, conversational interview (inspired by `skill:grill-me` and `skill:pattern-exploration`) that **adapts each question to the user's previous answer**.

### Interview rules
- Ask **1 to 2 short, casual questions per turn** — never dump a long formal questionnaire.
- Avoid design jargon completely. Ask about **feel, speed and everyday use**, for example:
  - *"When you open this screen, what should it feel like — a fast work tool where you scan lots of items at once, or a calmer, more visual showcase?"*
  - *"Do you want to see more items on screen at the same time (more compact), or fewer with extra breathing room?"*
  - *"When an item has no photo, would you rather hide the image area, show a small subtle icon, or keep a clean placeholder?"*
  - *"What is the action you do here ten times a day?"*
- Offer one clear `->` suggestion with each question in plain words, explaining the trade-off in one line.
- Branch the next question from what the user just answered (for example, if they choose "fast and compact", ask about quick inline actions and filters; if they choose "visual", ask how much space photos should take and how missing photos should behave).
- Stop asking once the desired feel, compactness, top priorities and edge-case preferences are settled. Summarise the confirmed answers in 3-5 short bullets before starting research.

## Phase 2 — Reference research
Gather **5 to 10 relevant references** (or 3 to 5 focused references when refining a single sub-part such as filters, cards or empty states) from quality sources:
- **Component & code galleries:** `21st.dev`, GitHub repositories and official framework/design-system docs.
- **Real production UX flows:** `Mobbin`, `Refero`.
- **Visual craft & web experiences:** `Awwwards`, `Godly`, `SiteInspire`, `Land-book`.
- **Concept & art direction:** `Dribbble`, `Pinterest`.
- Expand to domain-specific or niche sources when relevant.

### Research criteria
1. Target references directly tied to the problem and the feel the user chose.
2. Prioritise real production products when evaluating UX and usability.
3. Include isolated components, transitions and micro-interactions when relevant.
4. Never pick a reference for aesthetics alone.
5. Collect structurally different approaches to the same problem.
6. Compare alternatives and isolate patterns that add real user value.

### Required fields per reference
- **Name and original URL.**
- **Screenshot or visual evidence**, when available.
- **Why it is interesting.**
- **Reusable elements.**
- **How the experience and interactions work.**
- **Strengths and limitations.**
- **What to avoid copying.**

### Honesty rule
Never invent references, URLs, screenshots or features. Clearly mark what was **verified** (directly fetched or viewed) vs **assumed** (inferred or unverified). If web access or screenshots are unavailable, state that explicitly.

## Phase 3 — Comparative design analysis
Compare the collected references across **13 dimensions**:
1. Layout and composition
2. Visual hierarchy
3. Typography and scale
4. Colour and contrast
5. Spacing and proportions
6. Grid and alignment
7. Shapes, borders, shadows and depth
8. Icons and graphic elements
9. Animations and transitions
10. Interaction states and visual feedback
11. Responsiveness
12. Accessibility (keyboard, focus, contrast, ARIA, reduced motion)
13. Cross-component consistency

### Synthesis rules
- Never copy one reference wholesale.
- Combine the strongest ideas from different references when that yields a more coherent solution.
- Apply `skill:ui-canvas-design` visual principles and `skill:ux-writing` for user-visible copy.
- End Phase 3 with a clear **Design Direction** (or 2-3 distinct directions when exploring options) and a plain-language rationale for each major choice.

## Phase 4 — Technical repository investigation
Inspect the target repository before proposing any implementation (`skill:search-first`). Identify:
- Framework and exact version.
- Current frontend directory structure.
- Existing design system and design tokens (real colours, fonts, spacing, radii).
- Reusable components and primitives.
- Already-installed libraries.
- CSS and styling strategy.
- Project conventions and naming patterns.
- Similar components already built in the repo.
- Current responsive breakpoints and patterns.
- Test, lint and build commands.

### Technical constraints
- Do not add new dependencies when existing tools can achieve the result.
- Do not recreate components or utilities that already exist in the repo.
- Do not propose unnecessary architectural rewrites.
- Keep existing working behaviour intact.

## Phase 5 — Disposable HTML mockup & iterative refinement loop
Before touching a single file in the repository, build a **standalone, self-contained HTML mockup** (single HTML file or small temp folder outside the repo's source tree) so the user can see and click the real proposal in a browser.

### HTML mockup requirements
- Mirror the project's **real tokens** (colours, fonts, radii, surfaces) found in Phase 4 so the mockup feels native to the product.
- Use **realistic sample data** matching real edge cases (long titles, missing images, many tags/allergens, short items, active/inactive states — never lorem ipsum or real personal data).
- When exploring multiple directions (for example A / B / C), include a simple top switcher bar in the HTML so the user can flip between directions, viewport widths (Desktop / Mobile) and UI states (Default / Empty / Loading / Error) without hunting through files.
- Present the mockup path (or open a preview if a browser tool is available), summarise what changed in plain language and ask what feels right vs what feels off.

### Recursive per-part refinement loop
When the user asks to refine any specific part (for example *"let's tweak the card footer"*, *"now work on the filters"*, *"fix how missing photos look"*, *"check mobile"*):
1. Ask 1-2 short, plain-language follow-up questions if anything about that part is ambiguous.
2. Run focused **Design Research** (3-5 references) specifically for that sub-part.
3. Update the **standalone HTML mockup** (still zero edits to project source files).
4. Run a critical pass against `skill:ui-canvas-design` (and any independent critique/judge step active in the session).
5. Present the updated HTML mockup and repeat until the user explicitly confirms that every part matches what they want.

### Readiness gate (100% clarity before implementation)
Do not transition to project implementation until ALL four conditions hold:
- [ ] Every open question about feel, layout, compactness, states and responsive behaviour is resolved with the user.
- [ ] The latest HTML mockup reflects every agreed change with no unverified promises.
- [ ] The user explicitly approves the HTML mockup.
- [ ] The user explicitly confirms moving from mockup to `IMPLEMENT` in the real codebase.

## Phase 6 — Implementation mapping and execution plan
Link every major approved design decision directly to the codebase:

| Design element | Reference | Proposed implementation | Components / files | Complexity |
|---|---|---|---|---|
| Element name | Source name | Concrete solution in current stack | Target paths | Low / Medium / High |

Also specify:
- **Components to reuse** as-is.
- **New components** to create.
- **Existing components** to modify.
- **Candidate dependencies** (if any — require explicit user approval before installing).
- **Animations and interactions** to build.
- **Mobile and desktop behaviour.**
- **UI states:** loading, empty, error and success where applicable.
- **Technical risks and limitations.**
- **Cross-stack translation:** when a reference uses a different framework or library, explain how to reproduce the outcome cleanly with the project's existing stack.

Order the implementation into small, verifiable steps (`skill:planning-blueprint`):
1. Interface structure and hierarchy.
2. Components and layout composition.
3. Styles, typography and design tokens.
4. Interactions and micro-animations.
5. Responsiveness.
6. Accessibility and UI states (loading, empty, error, success).
7. Visual validation and refinement against the approved HTML mockup and Design Direction.

Define objective acceptance criteria before any code is written. In `IMPLEMENT` mode, never declare a task complete only because the code compiles: verify tests, lint, build (`skill:verification-loop`) and live visual alignment against the approved HTML mockup.

## Final report structure
Deliver one structured report covering all 9 points:
1. References found and their original URLs (verified vs assumed).
2. Comparison of references across key dimensions.
3. Chosen Design Direction, confirmed user preferences and rationale.
4. Existing frontend architecture analysis.
5. Technical implementation strategy (including mapping table and HTML mockup path).
6. Components and files involved (affected files in `ANALYSIS_ONLY`, modified files in `IMPLEMENT`).
7. Key decisions and justifications.
8. Tests and validations performed (with real command output in `IMPLEMENT`, or "not run — ANALYSIS_ONLY").
9. Limitations, risks and open items needing attention.

## Coexistence with other design skills
- **`skill:pattern-exploration`**: use first when the interaction model itself is still open; use `skill:design-research` when concrete external visual and UX references plus HTML mockups are needed.
- **`skill:ui-canvas-design`**: apply its 11 visual craft principles and 1:1 polish review when building HTML mockups or auditing rendered screens.
- **`skill:ui-prototype`**: use when the user wants a clickable prototype inside the real app via an isolated local `git worktree` instead of a standalone HTML mockup.
- **`skill:ux-writing`**: apply to all user-visible labels, errors, empty states and confirmations.

## Core principles
- Clarify the desired feel in plain words before researching; research before designing; validate in an HTML mockup before touching real code.
- Separate visual inspiration from technical feasibility.
- Never copy third-party interfaces blindly or invent features to make a design look richer.
- Prefer a simple, well-executed solution over a complex, effect-heavy one.
- Every material decision needs a clear rationale.

