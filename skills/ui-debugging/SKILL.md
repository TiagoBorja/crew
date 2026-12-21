---
name: ui-debugging
description: Live browser UI debugging playbook with Playwright: UI-first reproduction, accessibility snapshots over screenshots for facts, read-only investigation discipline, disposable test data and dev-server hygiene. Use when reproducing or investigating web UI bugs live.
tags: [debugging, frontend, playwright]
---

# Live UI debugging

Hands-on playbook for reproducing and diagnosing web UI defects in a real browser (for example via Playwright) before guessing from code or API payloads alone. Pair with `skill:debugging` for root-cause confirmation and `skill:e2e-gap-discovery` to lock permanent regression coverage afterwards.

## 1. UI-first, then network
Many frontend bugs only appear through rendered UI state (conditional visibility, form dirty/touched flags, stale client cache, focus traps, CSS clipping).
1. Navigate the real UI first to observe what the user actually saw.
2. Inspect network requests (`GET` payloads, status codes, timing) and browser console errors next to explain *why* the UI rendered that state — never as a replacement for viewing the UI.

## 2. Environment and auth discipline
- **Exact URL and host:** Reproduce on the exact environment and hostname reported (internal vs external domains, CDN/WAF rules and cookies can differ). If a bug does not reproduce on the reported host, record that as a finding rather than silently switching environments.
- **Verify the active environment:** Confirm the page's environment badge, origin or build marker before trusting results.
- **Never script or print credentials:** Let the user complete SSO/MFA logins manually, or use only named local test accounts without logging secrets.
- **Never mutate production:** Production access or writes require explicit user approval per guardrails.

## 3. Reliable browser interaction patterns
- **Prefer accessibility snapshots for exact facts:** Use the accessibility tree/snapshot to read exact text values, statuses, form values and clickable roles/refs regardless of scroll position. Use screenshots for visual confirmation (layout, colour, badges, overlap).
- **Avoid brittle deep-link reloads on local proxies:** If a local dev proxy returns 404/502 on deep SPA routes, load the app root once and navigate via UI clicks.
- **Hover-revealed controls:** Some action buttons or sub-tabs only mount or enter the accessibility tree after hovering their parent card or row.
- **Data grids:** Clicking a row-selection cell often selects rather than navigates; target the actual link/navigation cell by role and accessible name.
- **Modals and long drawers:** Capture the accessibility tree inside `dialog` overlays rather than fighting arbitrary scroll containers; close dialogs cleanly when finished.
- **Local dev servers:** Start detached when keeping a server alive across steps, wait for build-ready output before navigating, and check root `/` first if a 502 appears (a dead dev server needs restarting, not retry loops).

## 4. Read-only first, disposable data for mutations
- **Never mutate a shared ticket record** during initial reproduction (do not click Save, Submit, Delete or Approve on the record reported in a bug unless explicitly permitted). Open views, switch tabs and inspect `GET` responses read-only first.
- **When mutation is required to reproduce:** Use a separate, disposable test record in a local or dev environment, walk it into the reported state with clearly fake test data (never real personal data), and capture the exact UI error, console log and HTTP response.
- **Cross-reference code:** Search the codebase for the exact observed error message, status code or CSS/component selector to locate the owning handler or validator.
- **Clean up:** Remove temporary screenshots, HAR/JSON dumps and scratch scripts from the working tree when done.
