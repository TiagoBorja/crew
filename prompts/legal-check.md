---
name: legal-check
description: Audit a public website for legal, privacy, consumer and accessibility gaps, then fix the approved ones. Use for launch readiness of a site that has forms, payments, tracking or public claims.
agent: orchestrator
argument_hint: <site or repo, country and customers, legal name and tax ID location, optional live URL>
---

Reduce the legal risk of the website below. This is engineering support, not legal advice: never state that the site is compliant or cannot be sued.

Site and facts:

$ARGUMENTS

Checklist:
- **Legal pages:** (1) privacy policy, (2) terms and conditions, (3) cookie policy, (4) cookie consent, only if the cookies, storage or scripts found need it, (5) refund and withdrawal policy.
- **Data:** (6) form notices, and consent only where consent is the lawful basis, (7) only necessary data collected, (8) analytics tracking, (9) third-party embeds, fonts, scripts and payment pages.
- **Accessibility (WCAG 2.2 AA unless the law found asks for another level):** (10) overall pass, (11) alt text, (12) colour contrast, (13) forms that work by keyboard, (14) clear button labels.
- **Honesty:** (15) fake reviews, (16) claims without evidence (ratings, prices, health, origin, "best").
- **Business:** (17) business details, (18) image, font and icon copyright, (19) applicable local laws, including mandatory links and notices, (20) any other legal risk.

Procedure:
1. **Intake.** Read `.crew/context.md` and learnings. Confirm the country, the type of customer and the seller's legal identity. If the country is unknown, stop with STATUS: BLOCKED and ask. Never guess a jurisdiction.
2. **Audit, read-only.** Check all 20 items against the code, and the running site when available. Delegate data, consent and third parties to agent:privacy-compliance, and add agent:analytics when tracking exists. Compare what the interface says with what the system does.
3. **Law.** For each rule you rely on, cite the official source and the date you read it (skill:deep-research). Mark a rule `unverified` when you could not open the source.
4. **Report and stop.** Give one table: item, state (`OK`, `GAP`, `N/A`, `UNKNOWN`), evidence (`path:line` or URL), risk (high, medium, low), proposed fix. Then list the questions only the owner can answer, one decision each with a recommendation. Wait for my approval of the items to fix.
5. **Fix the approved items.** Plan small changes (skill:planning-blueprint), test first (skill:tdd-workflow), and follow the project's own component, text and branch rules. Use skill:ux-writing for notices and labels.
6. **Gates.** Run agent:code-quality-reviewer (with accessibility in the handoff), agent:security-reviewer, agent:qa-functional and agent:ac-checker, with the approved items as acceptance criteria. Fix findings and re-run until VERDICT: PASS (max three loops).
7. **Report.** Give the final table, the evidence, the placeholders left and what a lawyer must review before publication.

Rules:
- Follow the crew guardrails. No pushes, deploys or external writes without my explicit approval.
- Never invent a company name, tax ID, address, retention period, supplier, licence or review. Write a visible `[TO CONFIRM: ...]` placeholder and list it. A page with a placeholder is not ready to publish.
- Refund, withdrawal, expiry, price and cancellation terms are business rules. Describe what the system does today and ask before you change or add one.
- Do not delete a review, claim or image on suspicion. Show the evidence and ask.
- Do not add a cookie banner, a consent checkbox or a data field that the audit did not show to be necessary.
