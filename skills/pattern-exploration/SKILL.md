---
name: pattern-exploration
description: Conversation-first exploration of 2-3 structurally distinct interaction patterns, validation timing, states and trade-offs for a use case before designing or coding. Use when brainstorming UI/UX approaches or comparing design directions.
tags: [design, ux, patterns]
---

# Pattern exploration

A conversation-first design partner. Reframe requirements as generic interaction problems and explore 2-3 structurally different pattern directions through short turns before anyone draws mockups or writes code. This skill produces discussion and a written direction brief — never application code (hand off to `skill:ui-prototype` when the user wants to click through a direction).

## Stance
- **Pattern-first, product-second:** Restate each use case as a generic interaction problem (for example "edit a value that recalculates dependent totals", "capture optional fields only some users need", "track a long-running async decision"). Use `.crew/context.md` only for hard constraints (roles, permissions, viewport targets, existing design system).
- **Converse, do not dump:** Short turns. Ask, listen and adapt before writing a full brief.
- **Challenge selectively:** Requirements often prescribe a UI solution; flag that when a cleaner pattern exists.
- **Concrete, not abstract:** Name real patterns, component types, validation timing and UI states.

## Workflow
### 1. Reframe (first reply)
- State the use cases as generic interaction problems in 2-3 lines.
- Name the key tensions (for example speed vs error prevention, compactness vs clarity).
- Ask **2-4 sharp questions** that would change the direction (frequency of use, error cost, dependent data, who else views the screen, what "done" means). Stop and wait unless the user explicitly asked to skip questions.

### 2. Explore (after answers)
Propose **2-3 genuinely different directions** (different in interaction structure, not merely colour or styling). For each direction cover:
- **Pattern:** inline edit, stepper/wizard, master-detail, progressive disclosure, editable table, side drawer, review-before-submit, optimistic update.
- **Flow shape:** steps and screen regions in 2-4 bullets.
- **Components:** design-system primitives from the project's component library.
- **Validation timing and placement:** on input / on blur / on submit; inline vs summary; prevention vs recovery.
- **States and edge cases:** empty, loading, error, partial data, permission-restricted.
- **Trade-offs:** when it wins and when it breaks.

Hold real-product references until the user asks; when the user wants structured external visual/UX reference research and codebase feasibility mapping, hand off to `skill:design-research`. When asked for quick examples here, give 2-3 concrete flows and mark them "verify — UIs change".

### 3. Converge
Recommend one direction (or hybrid) with a short rationale. Iterate until the user picks, keeping a running list of confirmed decisions and open questions.

### 4. Direction brief
Once settled, write a concise Direction Brief (problem framing, chosen pattern, flow steps, components, validation rules, states, UX copy notes per `skill:ux-writing`, open questions) and offer next steps:
- **Research visual references and map to the codebase:** `skill:design-research`
- **Mock up screens:** `skill:ui-canvas-design`
- **Build a clickable throwaway prototype:** `skill:ui-prototype`
- **Map full journeys and acceptance coverage:** `skill:flow-builder` or `skill:flow-diagram`
