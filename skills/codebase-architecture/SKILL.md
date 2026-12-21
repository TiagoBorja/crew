---
name: codebase-architecture
description: YAGNI-scoped architectural debt audit and deep-module design review using git hot-spots, Ousterhout criteria, optional Design It Twice exploration and a three-part ADR gate. Use when auditing structural friction or designing module boundaries.
tags: [architecture, review]
---

# Codebase architecture audit

Adapted from [mattpocock/skills](https://github.com/mattpocock/skills) (`improve-codebase-architecture` and `codebase-design`, MIT License).

Strictly read-only until the user approves a refactor plan or ADR.

## Scope and boundaries
- **Use for:** Finding structural friction (shallow pass-through wrappers, leaky abstractions, untestable seams, shotgun surgery) in active modules.
- **Not for:** Simple dead-code deletion (`agent:refactor-cleaner`) or task decomposition for one feature (`agent:planner`).

## Step 1 — YAGNI-scoped hot-spot survey
Do not audit cold, untouched code. Scope to the user's named module or the highest-churn files from recent git history:

```sh
git --no-pager log -n 40 --name-only --pretty=format: | sort | uniq -c | sort -rn | head -n 20
```

Read `.crew/context.md` first so module names and constraints match the repository.

## Step 2 — Deep-module analysis (Ousterhout criteria)
Test each hot-spot module against four concrete questions:
1. **Depth as leverage:** Does a small, clear interface hide real complexity (state transitions, validation, retries, mapping), or is it a shallow pass-through layer?
2. **The deletion test:** If this wrapper or layer were deleted and callers used the underlying contract directly, what real invariant would break? If none, it is speculative indirection.
3. **The 1-vs-2-adapter seam rule:** One adapter is a hypothetical seam; two real adapters prove a real seam. Do not invent interfaces for a single implementation unless isolating one of the boundary categories below.
4. **Four dependency categories and test seams:**
   - *In-process pure logic:* test directly, never mock.
   - *Local-substitutable* (database, queue via local container or in-memory fake): prefer a real test seam over mocks.
   - *Remote-but-owned* (internal services/contracts): typed port-and-adapter seam.
   - *True external* (third-party APIs): typed boundary mock aligned to real contracts.

## Step 3 — Ranked architecture report (read-only)
Present a scannable table with strength badges (`Strong`, `Worth exploring`, `Speculative`) and one **Top recommendation**:

| # | Area (`path` / module) | Friction signal | Proposed deepening | Strength | Blast radius |
|---|---|---|---|---|---|
| 1 | `src/orders/` | Pass-through layers / shotgun surgery | Collapse into `OrderService` with 3 entry points | Strong | Medium (2 modules) |

Include a compact before-vs-after ASCII or Mermaid dependency diagram for the top candidate. If the diagram needs a paragraph to explain it, simplify the diagram.

## Step 4 — Optional Design It Twice and ADR gate
- **Design It Twice:** For a `Strong` candidate the user picks, explore 2-3 opposing designs in parallel:
  1. *Minimise entry points* (deepest interface)
  2. *Optimise the common caller* (ergonomics and locality)
  3. *Strict ports and adapters* (testability and isolation)
  Compare side by side and make one opinionated recommendation.
- **Three-part ADR gate:** Offer an ADR (`skill:adr`) only when the decision is (1) hard to reverse, (2) surprising to a future maintainer without context and (3) the result of a real trade-off. Write it only after user approval.
