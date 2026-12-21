---
name: ui-canvas-design
description: Designs UI screens and mockups from a brief in Exploration or Direct mode using 11 checkable visual design principles and a 1:1 polish review checklist. Use when designing screens, exploring layout options or auditing visual craft in mockups.
tags: [design, ui, visual]
---

# UI canvas design

Designs finished, review-ready UI screens and mockups from a brief, using the project's own design system tokens and components. Works in **Exploration mode** (multiple structurally distinct options) or **Direct mode** (one concrete solution built straight away).

## Choose the mode
- **Exploration mode:** User asks for options, variations, directions or alternatives ("give me 3 variations", "explore approaches"). Build 3 distinct options by default; show an HTML preview first only if the user asks to approve options before canvas build.
- **Direct mode:** User knows the target screen/state and asks for one design ("design the empty state", "mock up this summary page").
- **Unclear intent:** Ask the user once whether they want (a) several options straight on canvas, (b) a preview of options first, or (c) one solution straight away.
- **Brief is source of truth:** Never invent extra screens or features outside the brief. Never overwrite existing frames or master components; build on a new page or section.

## Visual system (decide before building)
Write these seven decisions down once per screen before creating any component:

| Decision | Define up front |
|---|---|
| **Focal point** | Single element the eye lands on first, plus 2-3 hierarchy levels below |
| **Spacing** | One gap inside groups, one gap between groups, one container padding |
| **Radius** | One radius for outer containers, one smaller radius for controls inside |
| **Grouping** | Filled surfaces or divider lines, chosen once |
| **Typography** | At most 3 sizes per area; weight and contrast mark emphasis first |
| **Primary action** | The one filled, highest-contrast action per view |
| **Budgets** | Max borders, icons and accent colours allowed on the screen |

## Eleven visual design principles
1. **Group with surfaces, not lines:** Use subtle filled panels to group items; use lines only to separate rows inside a group. Never nest a bordered card inside another bordered card.
2. **One radius family, nested:** At most 2 radius tokens (outer container + inner control) plus circle radius for pills/tags/avatars. For tight even insets (padding <= 24px), derive `outerRadius = innerRadius + padding + borderWidth`.
3. **Rhythm from a few repeated gaps:** One gap inside groups, one larger gap between groups, container padding roughly equal to the inter-group gap. Never exceed 3 distinct gap values in one area.
4. **Hierarchy through weight and contrast before size:** At most 3 text sizes per region. Emphasise key values with weight (semibold) and full-contrast colour first, muting secondary text.
5. **One primary action, unmistakable:** Exactly one filled primary button per view. Secondary actions use ghost, outline or text variants; never place two equal-weight filled buttons side by side.
6. **Show selection with one shift:** Change at most 2 properties on selection — one surface/ring shift plus one non-colour cue (radio dot, check or weight) for accessibility.
7. **Show calculated results apart from inputs:** Display system-calculated values as aligned label-value summary rows (strong total, quiet divider above) — never as read-only or disabled inputs.
8. **Generous padding, few icons:** Give containers comfortable padding and use icons only where they aid recognition, at one uniform muted size. Apply the remove test: if removing an icon loses nothing, delete it.
9. **Fill the grid, leave no dead space:** Align panel edges to whole grid columns and to the page title; leave large empty space only with intent.
10. **Copy that leads the action:** Follow `skill:ux-writing`. Reading only the screen title and primary button should explain what the screen does.
11. **Helpful empty states:** Keep the "nothing here" notice quiet and use the space for useful next actions or starter templates.

## When a design system limits a principle
Try another token or variant from the project's design system first. If none fits, keep the design system intact and log the limitation under **Open points** instead of hard-coding rogue values without agreement.

## Mandatory 1:1 polish review (before finishing)
Verify against a 1:1 screenshot of every frame:
- **Counts:** <= 2 radius tokens (plus pills/derived outer); <= 3 distinct gaps per area; <= 3 text sizes per area; exactly 1 filled primary button; <= 2 property changes on selected states; 0 bordered boxes inside bordered boxes; 0 calculated values rendered as inputs.
- **Judgement:** Squint test confirms the chosen focal point; grid edges align with no unexplained dead space; remove test confirms every icon, border and colour earns its place; if a reference image exists, compare side by side at 1:1 and name every difference.
