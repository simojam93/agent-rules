# agent-rules

**A method for shipping production code with coding agents, where one agent builds each piece and another tries to break it.**

agent-rules is an [Agent Skill](https://agentskills.io) tested with Claude Code. It makes your coding agent the coordinator of a project. The coordinator plans the work, hands each piece to an implementer that writes its tests first, sends the finished piece to an adversary in a fresh session whose only job is to break it, reruns every check itself, and brings the owner one short decision at a time. What reaches the developers is switched off by default, touches their files only with small additive hooks, and merges without conflicts.

I'm [Simone Lovera](https://simonelovera.com/agent-rules), and these are the rules I use to build software with coding agents, published as Agent Skills. The sister project, [product-rules](https://github.com/simojam93/product-rules), has my rules for building products.

The rule I'd keep if I could keep only one came from my own iPhone app. On 28 November every test was green, and the build on my phone still froze, three times. Since then the phone is the last test: no build reaches it until it passes the tests, a walk through every screen in the simulator, a check of the data on the phone and a live run with every connected device on. The longer story is on the [Agent rules page](https://simonelovera.com/agent-rules).

[Get started](#get-started) · [The method](skills/agent-rules/SKILL.md) · [Templates](skills/agent-rules/references/templates.md) · [Install options](docs/install.md) · [Issues](https://github.com/simojam93/agent-rules/issues)

[![MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## Why

An agent that writes code and then reports on it is grading its own work. The report says the tests pass. Whether those tests can fail, whether the feature works in the running app, and whether it breaks a branch another developer is about to merge are questions nobody asked. When a team has to integrate the result, every unchecked claim turns into their work.

The method splits the job so nobody checks their own work. The implementer writes the code. A separate session that has never seen the conversation writes tests to break it, and the implementer has to make them pass without editing them. The coordinator reruns the builds and the tests, mutates the code to prove the tests catch the bug, and writes down the commands and the numbers. Anything nobody checked is labelled "claimed only".

It grew out of handing agent-built work to a small team of developers who had to integrate it. That's why the rules care so much about the developers' files and about the owner's time.

## How it works

| Role | What it does |
|---|---|
| Owner | Makes product and business decisions, logs in, clicks merge. Can be a non-developer. |
| Coordinating session | Plans, writes the briefs, decides technical matters, verifies, integrates, delivers. Writes no large code. |
| Implementer | Builds one piece in its own worktree and session, test first. |
| Adversary | A fresh session that only writes tests meant to break the piece. Never touches production code. |
| Outside tester | A fresh agent that gets a goal in the user's words and tries to reach it in the product. |

A project runs like this:

1. **Kickoff, no code.** The coordinator checks the build and tests on `main` and writes down the known failures, maps the code with paths and lines, lists the developers' active branches and the files they touch, reads the architecture decisions, and looks for someone who already solved the problem well. The plan splits the work into pieces that each have value on their own.
2. **Build.** Each piece goes to an implementer with a complete brief. It writes a failing test first, then the smallest code that makes it pass.
3. **Break.** An adversary reads the brief and the diff and writes tests that fail on defects a real user could meet. The red tests go back to the implementer as files. The loop repeats until a round finds nothing realistic.
4. **Verify.** The coordinator runs a static check on the branch, the full suite with every switch off and with every switch on, and a mutation on each important fix to see the test fail.
5. **Deliver.** One document with what changed, the exact commands and counts, what the adversaries found, the known problems and the deploy steps. Draft pull requests only when the owner says go.

## Builder and breaker from different model families

Today I run the whole method in Claude Code. Next I'm setting it up so the builder and the breaker come from different model families, for example Claude writes the code and Codex attacks it. I've noticed that agents from the same family tend to agree with each other, and the loop is only worth something when the two sides really disagree.

The skill recommends this setup as an option. It works inside one family too, as long as the adversary starts in a fresh session with no context.

## Get started

You need a coding agent with a shell and git, opened on your repository.

**1. Install the skill** in your project:

```bash
npx skills add simojam93/agent-rules
```

Add `-g` to install it for all your projects. See [installation options](docs/install.md) for agent selection and installing by hand.

**2. Choose a projects folder** outside your repositories. The coordination files live there: `STATUS.md` (where the project stands, so any new session can continue), `PLAN-<name>.md`, `REQUESTS.md` (what only the owner can do) and `FACTS-<product>.md` (what stays true across projects on one product). The [templates](skills/agent-rules/references/templates.md) have all four.

**3. Make the agent use it.** Add one line to your `CLAUDE.md` or `AGENTS.md`:

```text
For every change that goes to production, follow the agent-rules skill. Project folders live in <path>.
```

**4. Start a project:**

```text
Start a project with agent-rules: users should be able to export a session as a PDF. The strategy is in docs/pdf-export.md.
```

To call the skill directly, use `/agent-rules <request>` in Claude Code.

The first answer is a numbered list of what the coordinator needs before any code: the identity for commits, your language, a branch prefix, who is on the team, the projects folder, and your repository's and company's rules on disclosing AI tools. Then comes M0, the kickoff with no code.

## The fixed rules

Every session and sub-agent gets these:

1. Commit only the files you changed, by path, after reading the diff. Follow the repository's and the company's rules on disclosing AI tools.
2. Work only on our own branches, each piece in its own worktree. Never push to `main`, never rewrite published history. The merge click is the owner's.
3. A new feature is off by default and can be turned on from the server without a release. With every switch off, the product behaves exactly as before, and a test proves it.
4. The developers' files get only small additive hooks. Logic goes in new files. No new dependencies.
5. Secrets never appear in chat, files, logs or command arguments.
6. Ask before deleting anything, and use the Trash.
7. Talk to the owner in their language; write code and pull requests in the repository's language.
8. Never reinvent: find who already solved it and start from there, without copying their code, text or names.
9. Live behaviour is never inferred from unit tests.

## What it does

- **Labels every claim.** A piece is "attacked" when an adversary round passed, "claimed only" when someone says so and nobody checked, and "not seen live" when the tests are green but nobody has run it.
- **Asks the owner one thing at a time.** Decisions arrive as one numbered list, each with a recommendation first. Technical choices the coordinator makes alone go into a "Decisions to review" list with how to undo them.
- **Keeps working when the owner leaves.** Away mode collects what only the owner can do before they go, agrees what stops a step, and keeps going on the most prudent reversible option.
- **Checks the UI and the tracking.** Screens get a walk of every state, a defect list from screenshots and a cold run by an outside tester. Analytics events get tests on every call site and a live check.
- **Keeps the lessons in one place.** New rules go into the skill or the product's facts file, and every adversary brief cites the product's list of where defects hide.
- **Ships a branch check.** `scripts/check-branch.sh` lists authors, trailers, whitespace problems, the developers' files touched and merge conflicts against the base and `main`.

## Limits

- **It costs more.** Several sessions per piece and full test runs per round take more time and tokens than one agent working alone. For a throwaway script, it's too much.
- **Parallel sessions need support.** The coordinator starts implementers and adversaries as separate sessions. If your agent can't, run the roles one after another, each in a fresh session.
- **The examples lean on macOS and Xcode.** The checks are the same on other stacks; the commands change.
- **Instructions, not guarantees.** The skill tells the agent to verify, to keep switches off and to stay on its branches. It can't force it, which is why the coordinator reruns everything.

## License and contributing

[MIT](LICENSE) © [Simone Lovera](https://simonelovera.com). Propose a rule, report one that misfires, or share a lesson from your own runs through [CONTRIBUTING.md](CONTRIBUTING.md).
