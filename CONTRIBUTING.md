# Contributing

Useful contributions are lessons from real runs: a defect the adversary kept missing, a check that would have caught a broken delivery, a step that wasted a session, a rule that misfires on your stack. Include what happened and what the rule would have changed.

## How the repository is laid out

| Folder | What it holds |
|---|---|
| `skills/agent-rules/SKILL.md` | The method: roles, fixed rules, the build and break loop, verification, delivery, lessons learned |
| `skills/agent-rules/references/` | The details the skill points to: kickoff, templates, verification, UI review, tracking, live testing, away mode, other agents |
| `skills/agent-rules/scripts/` | `check-branch.sh`, the static checks on a delivered branch |
| `docs/` | Installation |

There is no build step. The skill folder is what gets installed.

## Before you open a pull request

- **Check the script** if you changed it: `bash -n skills/agent-rules/scripts/check-branch.sh`, and run it on a branch of a real repository.
- **Check the skill's front matter.** `name` stays `agent-rules`, and `description` stays under 1,024 characters ([Agent Skills specification](https://agentskills.io)).
- **Keep one home per rule.** A rule lives in `SKILL.md` or in one reference, and the other places point to it.

## Writing a rule

- **Start from an incident.** Say what went wrong without the rule. A rule nobody needed yet is a guess.
- **Say what to do instead.** The lessons table has two columns for this reason: the trap, and what to do.
- **Keep it general.** No personal paths, names, products or company rules. Use placeholders such as `<prefix>`, `<product>` and `<Owner Name <email>>`.
- **Use plain English.** Short sentences, active verbs, no long dashes.
