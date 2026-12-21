---
name: runbook-generator
description: Scans a codebase for error handling, logging, external dependencies and infrastructure config to generate actionable debugging runbooks. Use when a project lacks operational runbooks, after an incident, or when onboarding engineers to on-call.
tags: [docs, operations]
---

# Runbook generator

Produces project-specific operational and debugging runbooks grounded in the real codebase — never guessed failure modes or invented commands. Skip if up-to-date runbooks already exist for the target service.

## Workflow
### Step 1 — Inspect the error and ops surface
Read `.crew/context.md` and scan the repository for:
1. **Error handling:** exception hierarchies, catch blocks, HTTP/RPC error mappings, UI error boundaries, retry/backoff settings.
2. **Logging and telemetry:** logger framework, log levels, structured correlation fields (request ID, trace ID), metrics and health endpoints.
3. **External dependencies:** databases, caches, queues, third-party APIs, connection pools and timeouts.
4. **Infrastructure:** Dockerfiles, Compose files, Kubernetes/deployment manifests, CI pipelines and required environment variables (names only, never values).

### Step 2 — Map verified symptoms to causes
Build a quick-diagnosis table using only failure modes that have actually occurred or are directly observable in the code:

| Symptom | First check | Likely cause | Escalation |
|---|---|---|---|
| `503` on `/health` | Check DB pool metrics and logs | Connection pool exhausted | Restart instance / review slow queries |
| Timeout on search | Check cache health endpoint | Cache unavailable | Verify fallback path |

### Step 3 — Write the runbook
Follow `skill:docs-style` and `skill:ste` (one imperative action per step, warnings before the step, placeholders in `<ANGLE_BRACKETS>`):

```markdown
# Runbook: <Service name>

## Quick diagnosis
<symptom -> first check -> escalation table>

## Dependencies
<list or compact diagram of databases, queues, downstream services>

## Common failure modes
### <Failure name>
- **Symptom:** <observable alert, HTTP status or log pattern>
- **Likely cause:** <grounded in code or past incident>
- **Investigation:**
  1. <exact read-only check command>
  2. <what to look for in output>
- **Resolution:** <numbered recovery steps; mark destructive actions with Caution/Warning>
- **Verification:** <command or health check confirming recovery>
- **Rollback / Escalation:** <how to undo or who owns the dependency>
```

### Step 4 — Verify before handoff
- Confirm every command, endpoint path, env var name and log pattern exists in the repo (or mark `(unverified)`).
- Never include real secrets, credentials, personal data or private hostnames; use placeholders like `<service-host>` and `example.com`.
- Regenerate or prune runbooks after major architecture changes so they do not rot.
