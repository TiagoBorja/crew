---
name: mutation
description: Run a mutation campaign on changed or risky code, triage survivors and strengthen the tests.
agent: mutation-hunter
argument_hint: <files, module or ref range to mutate>
---

Run a mutation campaign on the target below.

Target (empty means the code changed on the current branch):

$ARGUMENTS

Follow skill:mutation-testing and skill:testing-strategy. Change no production code. Ask before you install a mutation tool or exclude a mutant.
