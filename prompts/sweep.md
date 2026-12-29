---
name: sweep
description: Repo-wide best-practices sweep executed directly in fast/low-effort module batches with targeted tests, followed by one full verification and one final crew review gate pass at the end. Use for large mechanical audits across many files or modules.
agent: refactor-cleaner
argument_hint: <target modules or repo scope, and the docs or standards to apply>
---

Run a repo-wide best-practices sweep without changing business rules.

Scope and standards:

$ARGUMENTS

Procedure:
1. **Inventory.** Read `AGENTS.md`, `.crew/context.md`, `.crew/learnings.md` and the target engineering docs. Group the repository into ordered module or feature batches.
2. **Execute directly in batches (no per-batch gates).** Work through one module or feature batch at a time at `fast` / low reasoning effort:
   - Focus on real improvements (dead code removal, simplification, repeated logic above 3 uses, missing safety checks, readable idioms). Skip already-clean files instead of making style churn.
   - Run only targeted tests for the batch you touched.
   - Do not spawn review subagents or full-suite runs between batches.
   - Never alter applied database migrations, weaken architecture tests, add dependencies or change business rules without asking.
3. **Final verification.** After all batches finish, run the full build, lint and test suite (`skill:verification-loop`) and quote the real results.
4. **One final review gate pass.** Run `agent:code-quality-reviewer` and `agent:security-reviewer` once over the full diff. Fix any `[critical]` or `[major]` finding and re-verify.
5. **Report.** Summarise changes per module, dead code removed, verification output, gate verdicts and any proposed learnings. Do not commit or push until approved.
