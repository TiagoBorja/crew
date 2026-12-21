---
name: flow-builder
description: Organises user stories and existing screens or mockups into complete user journeys with happy, alternate and error paths, acceptance-criteria coverage checks and gap reports. Use when mapping user journeys or preparing mockups for dev handoff.
tags: [design, ux, flows]
---

# Flow builder

Turns user stories and existing UI screens or mockups into clear, developer-ready user flows: one journey per actor goal, left to right for the happy path, alternate and error branches below the step they branch from, and every step traced back to its story and acceptance criterion. **Organises what exists** — never invents new screens to hide gaps.

## Rules
- **Organise, do not design:** Report missing screens or states in the gap list instead of drawing placeholder UI (use `skill:ui-canvas-design` if the user asks to design the missing screens).
- **Every rule accounted for:** Each acceptance criterion maps to a concrete step, branch or UI state — or appears explicitly in the gap list.
- **Not only the happy path:** Include every alternate, empty, loading, permission and error path that the stories or rules require, and only those.
- **Non-destructive on design tools:** Duplicate existing frames into new journey sections; never edit, move or delete original screens or existing connectors without explicit confirmation.

## Workflow
### 1. Turn stories into journeys
List one journey per actor goal. For each journey, record ordered steps, decision points and edge cases. Map every acceptance-criteria rule so developers can see the happy path plus every branch a rule creates.

### 2. Inventory existing screens
Inspect every page or folder of the mockup set before narrowing down:
- Record one line per screen: screen name, state (default, filled, empty, loading, error, read-only), and target user role.
- Trace existing connectors and wiring first when similarly named frames appear across pages; prefer the frame already wired into the flow.

### 3. Check coverage and gaps
Classify each journey step and rule as:
- **Covered:** screen and required state exist.
- **Partial:** screen exists, required state (for example error, empty or disabled) is missing.
- **Missing:** no screen exists yet.

Record system waits, cross-role handoffs and retry loops only where the stories mention them; list uncertain triggers as open questions.

### 4. Flow plan checkpoint
Present the proposed flow plan and wait for confirmation before writing to a canvas or doc:
- Each journey's ordered frames (left to right) and branches beneath their parent step.
- Step annotations (`<story-id>` + `<AC-ids>`).
- Coverage table, gap list and open questions.

### 5. Build and summarise
After confirmation, assemble the flows (on the design canvas when a design tool is available, or as structured journey docs + `skill:flow-diagram` diagrams), apply `skill:ux-writing` to any new screen copy, verify each section visually, and return a Flow Summary listing journeys, coverage/gaps, dev-handoff test scenarios and open questions.
