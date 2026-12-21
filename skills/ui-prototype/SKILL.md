---
name: ui-prototype
description: Builds disposable, clickable interactive prototypes inside the real frontend codebase using isolated local git worktrees so directions can be tested side by side. Use when validating a UX direction hands-on before final mockup polish or real implementation.
tags: [design, frontend, prototyping]
---

# UI prototype

Turns chosen design directions (typically from `skill:pattern-exploration`) into **working, clickable prototypes** inside the real frontend application — using the real component library, real styling tokens and realistic fake data — without ever polluting active branches or production navigation.

## Hard rules
- **Always confirm before:** creating worktrees/branches, starting local dev servers, or removing any worktree/branch.
- **Never push** any playground branch and **never open a PR** or merge it into a real branch. A prototype is a disposable reference; the real feature is built afterwards through normal TDD and review gates.
- **Never edit** production navigation, shared core services or main checkouts outside the isolated playground worktree.
- **Never use real customer or personal data:** use realistic, clearly made-up sample data and copy following `skill:ux-writing` (no lorem ipsum).

## Workflow
### 1. Ground in the real app
Read `.crew/context.md`, `package.json` scripts and the real target screen's components and data types first so sample data, columns and design-system components match reality.

### 2. Isolate one copy per direction
1. Agree a short kebab-case topic name with the user (for example `inline-edit-totals`).
2. Create one local `git worktree` per direction on a local-only branch `playground/<topic>-<direction>` (for example `../<repo>-playground-<topic>-<direction>`).
3. Confirm the worktree paths, branches and local ports once up front before creating them.

### 3. Scaffold safely
- **Standalone apps:** add a self-contained playground route (for example `src/_playground/<topic>/`) with working local state, realistic interactions and loading/empty/error toggles. Keep it out of production nav menus.
- **Micro-frontend / federated remotes:** if the app only runs inside a host shell (check bundler federation config and shell environment ports), mount the prototype cleanly inside the target screen in the isolated worktree without modifying shell routes or exposed module tables. Serve the shell unmodified and point the remote's expected local port at one direction worktree at a time.

### 4. Run and verify
- Start each standalone worktree's dev server on its own local port (for example `:4210`, `:4211`) so the user can compare directions side by side in browser tabs.
- Verify the app compiles without errors and the target screen renders cleanly with zero console errors before handing the URLs to the user.

### 5. Iterate and wrap up
- Iterate inside the direction's own worktree based on feedback.
- When a direction is chosen, leave that worktree in place as a local reference for engineering and offer (requiring explicit confirmation) to remove the unchosen worktrees and playground branches.
- Record the chosen prototype details (branch, worktree path, port, key takeaways) in the Direction Brief or session handoff (`skill:session-handoff`).
