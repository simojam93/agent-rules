# Other coding agents, and handoffs between agents

Use another coding agent for three things: the other side of the build and break loop when you want builder and breaker from different model families (section 1b of the skill), long autonomous jobs when your main agent's usage is running low, and more work in parallel. Every other agent follows exactly the same fixed rules and brief format as a side session, and you verify its results like any other delivery. They are optional: use them only if the owner has them.

## Running another agent

- **Same brief, same rules.** Give it the brief from `templates.md`, the project's common rules, the branch and worktree, the checks to run, and the path of the handoff note to write. An adversary from another family still writes only adversarial test files.
- **Its own account and key.** If it uses an API key, the owner creates the key with a spending limit, so its usage is tracked separately, and stores it in the keychain themselves. A launcher reads the key at run time, passes it only in the process's environment, and never prints it.
- **Headless with explicit permissions.** Prefer a non-interactive run with the permissions set up front: edits allowed inside its worktree; web fetches denied unless the job needs them; shell allowed except `git push`, `gh`, `git reset --hard`, `git rebase`, `git clean`, `git branch -D`, switching to `main`, `rm -rf`, `sudo`, keychain commands, `curl` and `wget`.
- **The permissions trap.** A headless run usually rejects anything set to "ask", so the agent gets an error and moves on. An interactive UI instead waits forever for an answer; one once sat for hours on a move to the Trash. Keep the progress file and every path the job needs **inside its worktree**, and tell it to move files to the Trash only within paths it may touch.
- **Your own launch may be refused**, because reading a keychain key from your shell is blocked. Then give the owner the single command to paste in their terminal.
- **Progress file:** the first line is exactly `STATUS: IN PROGRESS`, `STATUS: DONE` or `STATUS: BLOCKED: <question>`. Below it: the branch tip, commits, checks with outcomes, and what is not done. Watch it with a background loop that wakes you on DONE or BLOCKED.
- **A silent run:** read the agent's log. Search for the run id or the worktree path; the last lines show what it waits for.
- **A stuck run:** don't answer its prompt for it. Take its last commit (and copy unfinished files) into a new worktree on a new branch, and give the rest to a side session or sub-agent. Tell the owner to close the stuck window without approving.
- **Shared machine.** Another agent on the same machine can hold shared locks (a local stack), use the desktop and load the CPU. Check its processes before your own heavy runs, and never kill them.

## Handoffs between agents

When another agent (or another chat) hands work to you, for example with a `HANDOFF-*.txt` file:
1. Read the whole handoff and the evidence it points to.
2. **Recheck every pointer:** branch tips, counts of uncommitted files, patch hashes (`shasum -a 256`), worktree state. Note anything that differs.
3. Reproduce uncommitted work in an **isolated** worktree (apply the patch on the stated base, then compare file hashes with the manifest). Never edit, reset or clean the originals.
4. Treat its conclusions as claims to verify. Run your own review and checks before deciding anything.
5. Write the takeover in `STATUS.md`: what you verified, what you will do, what remains with whom.

When you hand work to another agent, write the same kind of file: the exact pointers (branches, commit hashes, worktrees), the state, the evidence, what is done, what is left in order, and the rules.
