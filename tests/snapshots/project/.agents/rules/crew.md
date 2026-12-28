---
trigger: always_on
---
# crew fixture

A tiny tree used to test the linter.

## Rules
- Be careful.

## Roster

| agent | tier | gate | use when |
|---|---|---|---|
| `alpha-worker` | fast | no | work is needed |
| `beta-gate` | standard | yes | a verdict is needed |

## Skills

| skill | purpose |
|---|---|
| `sample-skill` | a sample |

## Paths
Somewhere.

# Approval

Ask before any irreversible action.

# Secrets

Never print secrets.

- Project context: `.crew/context.md` (read first when present)
- Project learnings: `.crew/learnings.md`
- Personal learnings: `~/.crew/learnings.md`
- Agent definitions: `.crew/agents/` (project) or `~/.crew/agents/`
- Antigravity CLI: crew agents are custom subagents (delegate with `invoke_subagent`); entry prompts are the `crew-<name>` skills
