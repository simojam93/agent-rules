# Install agent-rules

agent-rules is one [Agent Skill](https://agentskills.io): a folder with a `SKILL.md`, its references and one script. It has been tested with Claude Code only.

## Requirements

- A coding agent that reads Agent Skills, with a shell and git.
- For parallel work, an agent that can start other sessions or sub-agents. Without that, run the roles one after another in fresh sessions.
- `bash` for `check-branch.sh`, and the `gh` CLI if you want it to list pull requests.

## With the skills installer

Run this in the project where you want to use it:

```bash
npx skills add simojam93/agent-rules
```

Files go to `.agents/skills/`, with links for the agents you choose, such as `.claude/skills/` for Claude Code.

| Option | What it does |
|---|---|
| `-g` | Installs for your user, in `~/.agents/skills/` and `~/.claude/skills/`, instead of the project |
| `-a claude-code codex` | Selects the agents to install for |
| `-y` | Skips the questions |

The installer collects anonymous usage data. Set `DISABLE_TELEMETRY=1` to turn it off.

## By hand

Copy [`skills/agent-rules`](../skills/agent-rules) into your agent's skills folder. Keep the folder intact: the skill points to its references and its script.

| Agent | For one project | For your user |
|---|---|---|
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| Codex | `.agents/skills/` | `~/.agents/skills/` |

## Make the agent use it

Add one line to your `CLAUDE.md` or `AGENTS.md`:

```text
For every change that goes to production, follow the agent-rules skill. Project folders live in <path>.
```

Call it directly with `/agent-rules <request>` in Claude Code, or `$agent-rules <request>` in Codex.

## Update or remove

`npx skills update` updates it. `npx skills remove agent-rules` removes it.
