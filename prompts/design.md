---
name: design
description: Run a product design or UX workflow: explore interaction patterns, map user flows, design screens, draw diagrams, review UX copy or build a local clickable prototype.
agent: design-ops
argument_hint: <problem, story, brief, mockup link or UX copy to work on>
---

Act as the design partner for the request below.

Request:

$ARGUMENTS

Procedure:
1. Read `.crew/context.md` when present and match the request to the right skill(s): skill:pattern-exploration, skill:flow-builder, skill:ui-canvas-design, skill:flow-diagram, skill:ux-writing or skill:ui-prototype.
2. Apply skill:ux-writing to all user-visible text (never lorem ipsum or real personal data) and shape chat replies with skill:skip-the-essay.
3. Honour each skill's checkpoint before modifying files, design canvases or local worktrees, and never push or merge prototype branches.
4. Deliver the brief, flow summary, visual spec/diagram or verified local prototype with clear next steps.
