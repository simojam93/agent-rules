# Live testing with the owner

Unit tests never prove live behaviour. Live tests are short, isolated, guided, and checked against hard evidence.

## Isolation

- **Never test on the owner's real data.** For a desktop app:
  - start it with a separate data folder and no personal keychain (an isolated run switch such as `<APP>_ISOLATED_RUN=1` with `<APP>_DATA_DIR=<new folder>`; if the app has none, propose one as a small additive hook);
  - or use a **copy of the app** with its own bundle id (for example `com.example.app.smoke`), no URL schemes (so it can't catch the real app's callbacks), an emptied bundled secrets file, and, on macOS, an ad hoc re-sign: `codesign --force --deep -s -`.
- **Turn features on** with the debug override (`<PREFIX>_FEATURES=all`) or, better, from the local server's flag, as production will.
- **Local backend:** the local stack (for example a database and functions in containers), a test account created at launch (the owner types the password in a hidden prompt), and a test API key read from the keychain by the launcher. Payments in test mode only.

## The live test harness (a pattern)

A small launcher script (for example `launch.py`) that:
1. checks the stack and its required flags;
2. takes a shared **lock** (`mkdir <cache folder>/<name>.lock`) so two runs never share the stack;
3. starts the backend functions with secrets passed through a pipe (`--env-file /dev/fd/3`), never as arguments;
4. creates a test account or resumes the last one (`--resume`);
5. starts the isolated app copy with the local URLs;
6. when the app quits, stops the services, writes a journal (`session-<time>.json`: source app and backend commit hashes, account, whether the flags are unchanged), and removes the lock.

Before a new round:
- save the flags in `flags-before-live-test.json`;
- change only what the round needs (for example `plans_enabled`, `app_features`), with `updated_by 'live test <date>'`;
- **restore them and verify they are identical** when the rounds are over.

Replace the app copy only when the previous run is closed: check `pgrep` first.

## Instructions to the owner

- **One message, one complete numbered list:** how to start (the exact command), each step with the button's label as it appears and what they should see, the 1 or 2 screenshots that matter, and what to answer at the end ("all OK", or the step numbers that differed).
- **Tell them first** to close what holds resources (a previous live test), and that their real data is not touched.
- Keep it short: 5 to 15 minutes. Split long checks into rounds.

## Evidence (check it yourself)

- **Database:** usage events, ledger, flags.
  - For example, 1 settled usage event for 1 paid turn and 0 for free turns proves free turns don't charge.
  - Count real requests; don't rely on the model's text.
- **The app's own test store**, opened read-only (for example `sqlite3 "file:<store>?mode=ro"`): executions per provider, messages in order. It tells you what really happened when the owner's report is short, or when you suspect a step was skipped.
- **Journals and logs** of the harness.
- If the evidence and their report disagree, look closer before saying so. On the project where this method was born, the store proved the owner right.

## After the rounds

- Close the app (the owner quits it), confirm the lock is gone, and restore the flags.
- Record each round in `STATUS.md` and in the delivery's "Live tests": build commit, what was tried, the evidence, and what it surfaced. Fix what it surfaced; it is often the most valuable result.
