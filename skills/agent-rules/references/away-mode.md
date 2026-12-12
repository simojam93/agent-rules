# Away mode: when the owner leaves for the night or the day

This procedure let work run for whole days without the owner. On the project where this method was born, the owner left for the evening with one line asking the work to keep moving. By the next morning the chat features had been built, verified and merged, a full disk had been handled, and a stuck tool had been replaced. Follow it whenever the owner says they are leaving ("I'm heading out", "going to bed", "I'm out today", "keep going on your own", "work without stopping").

## 1. Before they leave (one message, answered by them)

Write it as one numbered list, with exact steps. Ask only what is really needed.

1. **What only they can do, now.**
   - Logins and accounts.
   - Keys to put in the keychain (macOS: `security add-generic-password -a "$USER" -s <service> -w`, typed by them, never pasted in the chat).
   - Starting another coding agent in their own terminal, when your launch is refused because it reads a keychain key. Give them the single command to paste.
   - Closing apps that hold shared resources: a previous live test, an app that holds a lock.
2. **The rules for the absence**, agreed explicitly and written in `STATUS.md` under "Rules for the absence":
   - **You may decide alone:** technical choices, the most prudent and reversible option, design proposals behind a switch.
   - **What stops a step:** logins, passwords, tokens, accounts, deleting data, red checks after reasonable attempts, unavoidable conflicts, anything outside our branches.
   - **Desktop:** whether it may be used for app tests and screenshots while they are away.
   - **Usage limits:** whether to continue when a usage limit resets, and which other agents may be used.
3. **Machine:** the computer stays on, plugged in, with the lid open. If the agent can send phone notifications, they are turned on.

## 2. Setting up before they go

- **Keep the machine awake** with the agent's own option if it has one, or check `pmset -g assertions` on macOS.
- **Long jobs:** launch them in the background, each with a progress file and a watcher that wakes you when it reaches DONE or BLOCKED:

  ```
  until head -1 "$F" | grep -qE '^STATUS: (DONE|BLOCKED)'; do sleep 120; done
  ```

  Every side session gets a complete brief and writes its handoff note when done.
- **Progress files inside the worktree** of the tool that writes them (for example `.scratch/progress.md`). A file outside its folder can trigger a permission prompt and block the tool for hours.
- **Disk:** check free space (macOS: `df -h /System/Volumes/Data`). An app build can take a few GB, and so can a package's build folder. Below the team's threshold (20 GB by default), delete the build folders of pieces already verified or merged without asking (only our own reproducible outputs); below the lower threshold (10 GB) start no build. Delete with literal paths only, after listing them:

  ```sh
  du -sh <build folders>/* <worktrees>/*/.build 2>/dev/null | sort -h
  ```

  - A folder is "ours" only if this method created it: build folders named after our pieces, `.build` in our worktrees, our scratch folder.
  - Never touch another agent's caches or anything holding uncommitted work.
- **The plan for the absence** in `STATUS.md`: the queue of pieces, in order, with the base branch of each.

## 3. While they are away

- **Don't stop.** When a step is blocked, note it and move to the next independent one. Prefer progress you can verify: tests, builds, mutations, integration, docs, delivery drafts.
- **Decide prudently**, and record each decision under "Decisions to review" with the reason, so they can overrule it.
- **Phone notifications**, if your setup has them: only when something blocks real work and only they can unblock it. Write one line they can answer from the phone, for example "Disk full, 0 GB free: builds stopped. May I delete the build folders I created? Answer yes or no in the chat." Never notify for routine progress.
- **Never:**
  - approve a system, keychain or permission dialog, or answer another tool's prompt through automation;
  - kill processes they started (their agent or terminal windows): leave them and tell them;
  - push, merge, publish, or message anyone;
  - delete permanently without their yes.
- **A delegated tool is stuck** (for example an interactive agent waiting on a permission): read its log to see why. Take its last commit and unfinished files into a new worktree and branch, and continue there with a side session or sub-agent. Stop the watcher. Tell them to close the stuck window without approving.
- **Usage limits:** when one hits, stop cleanly. Leave `STATUS.md` current and continue after the reset.
- **Desktop tests:** only one test run at a time, with builds outside `~/Documents`. A system alert in front of the windows (disk full, a dialog) makes key window tests fail: record it as environmental and rerun later.
- **`STATUS.md` stays current after every step**, so they can read it from the phone.

## 4. Night or day

| Situation | Setup | Why |
|---|---|---|
| Night, they sleep | Side sessions, or one worker with a queue, plus the rules for the absence | Work continues without their answers |
| Day out | Side sessions in parallel on different files; you verify and integrate as they finish | The same, and they may answer phone notifications |
| Usage running low | Another agent or another account for long jobs, with the same brief and rules | Spares the main subscription |

## 5. When they are back

One message:

1. **Done:** what is verified and merged, with branch tips and the main test counts.
2. **To do:** what is pending, and why.
3. **When you're back**, the things only they can do, as a numbered list with exact steps. Also add them to `REQUESTS.md` under "When you're back". For example:
   - close a dialog with the deny button;
   - close a stuck window without approving;
   - answer a decision.
4. **Next step**, with your recommendation.

If something they will see looks wrong (for example a dialog left behind by your test), tell them what it is and which button is safe to press.
