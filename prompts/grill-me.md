---
name: grill-me
description: Run a stateless design-tree interview one decision at a time to settle scope and trade-offs before planning or writing stories.
agent: planner
argument_hint: <idea, feature, ticket or design to stress-test>
---

Interview the user to settle every open decision before any plan or code is written. Stay strictly read-only.

Topic:

$ARGUMENTS

Procedure:
1. Follow skill:grill-me and shape user-facing replies with skill:skip-the-essay.
2. Read `.crew/context.md` and inspect relevant files to verify facts yourself; never ask the user for a fact you can check in the repository.
3. Map the decision tree in dependency order and ask one prerequisite decision at a time, each with a concrete `->` recommendation (switch to numbered frontier rounds only if the user asks for batch mode).
4. Stop when all branches are settled, present a concise Confirmed decisions summary and ask for confirmation before handing off to planning or work-item creation.
