---
name: flow-diagram
description: Fixed visual system for flowcharts, user journeys, process maps and decision trees in self-contained HTML/SVG or Mermaid. Use when asked to draw, diagram, map or visualise a business or technical process.
tags: [design, docs, diagrams]
---

# Flow diagram

Produces clear, consistent flow diagrams for engineering and product documentation. Apply these visual and content rules whether outputting self-contained HTML/SVG or Mermaid in chat.

## Output medium
- **Default in chat or read-only sessions:** Mermaid `flowchart TD`, one fenced block per flow.
- **Standalone documentation artifact (when file editing is requested):** One self-contained HTML file with CSS and SVG right-angled connectors (no external CDN dependencies). Verify at narrow (~530px) and desktop (~1200px) widths when a browser runner is available.

## Workflow
1. **Understand before drawing.** Read the spec, code or user notes first. Ask about genuinely ambiguous steps; mark inferred steps explicitly as **Assumed**.
2. **Split complex flows.** One card or block per flow. When a step hides substantial branching, give it an overview flow plus lettered sub-flows (`3`, `3A`, `3B`) linked with `See flow 3A ->`.
3. **Keep text scannable.** Step titles start with a verb ("Look up the order"). Keep branch answer labels to 1-2 words (`Yes`, `No`, `Retry`, `Cancel`).
4. **Verify layout.** Check that every edge connects existing nodes, no label overlaps a box, branches are balanced and there is no horizontal overflow.

## Visual rules
### Layout
- **One centred spine** for linear steps at a uniform max width (~360px).
- **Centred binary decisions:** Prefer binary decisions (`Yes` / `No`, `Valid` / `Invalid`). For three or more outcomes, chain binary decisions or group into one node with bullets. Never insert a filler step solely to connect two decisions.
- **Branch consistently:** Put the main or positive path on the left and the alternative, cancel or error path on the right. Merge branches cleanly above the next shared step.
- **Return paths (loops):** Use dashed lines (`-.->` in Mermaid, dashed SVG in HTML) returning to the earlier step. Explain the retry condition inside the source node rather than cluttering the return arrow.

### Node types (consistent vocabulary)
| Type | Meaning |
|---|---|
| **Start / End** | Entry trigger or handoff (`Next: ...`), pill shape |
| **Step** | Concrete action starting with a verb, rectangular card |
| **Decision** | Question ending in `?`, diamond or distinct decision box |
| **Error / exception** | Failure or rejection path, highlighted in light red |
| **Assumed** | Unconfirmed behaviour: dashed outline + explicit **Assumed** label |

### Restraint
- **No source badges** ("Confirmed", "From code"). The only badge allowed is **Assumed**.
- Quote exact user-facing error or UI messages verbatim.
- Remove resolved open questions instead of leaving stale notes on the diagram.
