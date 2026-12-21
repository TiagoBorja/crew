---
name: scaffold-generator
description: Detects a repository's stack and conventions from existing code examples to generate matching scaffolding templates and project skills. Use when a project lacks boilerplate generators for components, endpoints, services or migrations.
tags: [authoring, productivity]
---

# Scaffold generator

Builds project-specific scaffolding templates derived from the repository's **real existing code**, never from generic training-data boilerplate. Skip if the framework already ships a built-in generator that the team uses (verify in `.crew/context.md` first).

## Workflow
### Step 1 — Detect the real stack
Inspect manifests and config files (`package.json`, `pom.xml`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `tsconfig.json`, test configs, linter configs) to confirm:
- language, runtime and framework versions,
- test runner and test file location conventions,
- styling, state management, ORM/migration tooling and API/schema style.

Never generate templates for tools or layers the repository does not actually use.

### Step 2 — Extract conventions from 2-3 existing examples
For each target artifact (component, endpoint, service, repository, migration):
- Pick 2-3 clean, recent files in the repo as reference examples.
- Note exact file naming, directory layout, export style, typing, DI/constructor pattern, error handling, logging and co-located test structure.
- Preserve local conventions even if you personally prefer another style.

### Step 3 — Generate templates
Write templates into the project's agreed location (for example `.crew/scaffolds/<thing>/` or `.github/skills/new-<thing>/` after user confirmation):
- Include both the implementation template and the matching test template.
- Mark placeholders clearly (`<EntityName>`, `<entity-slug>`).
- Document in a short `SKILL.md` or `README.md`: when to use, inputs needed, files created, wiring steps (routes, exports, registrations) and gotchas.
- Never add new dependencies or patterns that do not already exist in the project.

### Step 4 — Verify against real tooling
1. Compare every template line by line against the 2-3 reference examples.
2. Verify that instantiating the template passes the project's real build, type-check, lint and test commands (`skill:verification-loop`), or state what could not be run.
3. Report a summary table (template name, files generated, reference examples used, verification outcome).
