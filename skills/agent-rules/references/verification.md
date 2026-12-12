# Verification: how the coordinating session checks a delivery

Never trust a session's report: rerun, reread, recount. Write every result in `STATUS.md` with the command and the numbers.

The examples come from a macOS app built with Xcode and a Postgres backend. On another stack, use the equivalent command and keep the same checks.

## 1. Static checks (seconds)

Run inside the repository:

```bash
EXPECTED_AUTHOR="<Owner Name <email>>" bash <skill folder>/scripts/check-branch.sh <branch> <base>
```

It prints:
- the commit authors and committers (all must match `EXPECTED_AUTHOR`);
- lines in commit messages with co-author lines, trailers or AI-tool words, for you to compare with the repository's and the company's disclosure rules (a rule that requires them means they must be there; product names the software integrates are fine either way);
- `git diff --check`;
- the developers' files touched (files that exist on `origin/main`), with added and removed line counts;
- `merge-tree` against the base and against `origin/main` (after a fetch);
- whether the branch exists on the remote, and its pull request if any.

Then read the hooks in the developers' files. Each one should be small, additive, and gated by the switch.

## 2. Builds and tests

- Build the package and the app. For macOS apps, use build-for-testing with **the build folder outside `~/Documents`**: a test host under `~/Documents` hangs ("The test runner hung before establishing connection") because macOS waits on a privacy prompt.
- Run the package tests of every touched target.
- Run the new app suites and the regression suites listed in the handoff note, with `test-without-building -only-testing:…`.
- Run the full app suite **twice**: switches off, then everything on (with Xcode, `TEST_RUNNER_<PREFIX>_FEATURES=all`; the `TEST_RUNNER_` prefix passes the variable to the test host). The results must be identical. Read the totals from the result bundle, never from the last log line:

  ```sh
  xcrun xcresulttool get test-results summary --path <bundle>.xcresult
  ```

  It gives `totalTestCount`, `passedTests`, `failedTests`, `skippedTests` and `testFailures[].testName` / `failureText`. Other stacks have an equivalent report file (JUnit XML, a JSON reporter): read that.
- zsh: build `-only-testing` lists as arrays, `T+=("-only-testing:Target/$s")` then `"${T[@]}"`, or split a string with `${=LIST}`.

## 2b. The adversary loop

- The implementer never edits adversarial files. Check it on every implementer round:

  ```bash
  git diff --stat <adversary tip>..<implementer tip> -- '*AdversarialTests*' '*adversarial*'
  ```

  The output must be empty. A non-empty diff is a red, whatever the reason given.
- The adversary never edits production code: `git diff --stat <base>..<adversary tip>` lists only adversarial test files.
- Bring the adversary's tests into the implementer's branch by cherry-pick or merge, run them red, then green after the fix. Record the round in `STATUS.md`: adversary tip, number of red tests, your decision on each, implementer tip, counts.
- A round closes the piece when it finds nothing realistic. Very rare cases are recorded as known problems (note and delivery) and do not reopen it.

## 2c. Products with a UI: the main thread

- Test the screen's model against a service that never answers, a slow one (a single state change), and two views reading the same model at once. The screen must stay responsive and show a state that says what is happening.
- For a view that appears often, measure it (Instruments or the platform's profiler) and put the number and the test that covers it in the delivery.
- Network, disk and waiting stay in the service, off the main thread and outside the view's body. Views read state; they don't compute it.

## 3. Red and green (mutations)

For each important fix or rule:
1. Apply the mutation in the worktree (insert an early `return nil` or `return [:]`, remove a guard).
2. Rebuild for testing, run the specific suites, and check that the named tests fail.
3. Restore with `git checkout -- <file>`, rebuild, and confirm `git status` is clean.

Read the build log for errors: a mutation that fails to compile leaves the old binary in place, and you get a false green.

## 4. When something fails

- **Is it ours?** Run the same suite on `origin/main` (in a spare worktree), under the same conditions and one after the other. The same failures on `main` mean existing debt: list it in the delivery and leave it.
- **Load and flakiness.** Timing failures (deadlines, stale frames, closed memory) spike when several builds or another agent's tests run at once. Compare counts with `main` under the same load, then rerun the suspect suite alone 3 times on both.
- **Only with switches on.** Treat it as a real defect until proven otherwise; for example, a new popup width broke a developer test. Fix it on our side; don't edit their test.
- **Hangs or crashes in the test host.** `Crash: … XCTWaiter _synchronouslyWaitForTimeInterval` means a test waited forever. Look for state leaked from earlier suites: popovers or windows left open, stray key events, shared user defaults. Fix the source.
- **Focus.** Failures on "window.isKeyWindow" happen when a system alert is in front, or another app takes focus. Check `lsappinfo info -only name $(lsappinfo front)`. Rerun later, and don't touch system dialogs.

## 5. Merging

- Piece into umbrella: first `git merge <umbrella>` inside the piece (resolve there), then fast-forward or merge the umbrella. Never rebase.
- After every merge, run `git diff --check origin/main...HEAD` and `git merge-tree --write-tree origin/main HEAD` after a fresh fetch.
- Backend: after merging branches, check that migration versions are unique and that resetting the local database applies all of them.

## 6. Environment hygiene

- Check free disk space before heavy builds (macOS: `df -h /System/Volumes/Data`). Keep one build folder per piece, such as `$TMPDIR/builds/<repo>-<branch>`. Builds stay until the pull request closes; under the team's threshold (20 GB by default), delete the build folders of pieces already verified or merged without asking (literal absolute paths, only our own reproducible outputs); under the lower threshold (10 GB) start no build.
- Only one desktop test run at a time (desktop apps whose tests open the app). Before `test-without-building`, check `pgrep -f 'xcodebuild.*test-without-building'`. iOS: each agent tests on its own simulator (`xcrun simctl create <slug>-tests "<device>"`, boot it first, delete it at the end) and never touches the coordinating session's simulator.
- Restore `Package.resolved` and workspace files after builds (`git checkout -- <workspace>`).
- Shared local stacks use a lock (for example `mkdir <lock>`). Never remove another run's lock: wait for it, or ask the owner to close that run.
- Secrets in a new worktree: copy them from a checkout that has them, and check they are non-empty without printing them. A device build stops when a required key is missing, unless an explicit opt-out is set.

## 7. Device data checks

- Judge outcomes as well as errors: for everything that must arrive (an activity sent to a service, a reading taken overnight), the check confirms it arrived.
- Count every consent or permission prompt shown to the user. The same prompt more than once a day is red: ask once, then respect the answer.
- When the simulator and the device run different OS versions, behaviour that depends on the OS (permissions, background work, notifications) stays "not seen live" until the owner tries it, even with every test green.
- A fix must not break anything else. Compare live data with what arrived before the change (records, readings, numbers, syncs): anything that used to arrive and stops is red, and nothing is installed while it is red.
- For every regression, prove the cause and find the guilty commit first, then fix it test first, with a test that would have caught it. Without a proven cause the state is "claimed only".
- Parallel fixes only on different files, merged one at a time with the full suite after each merge. One install per round, with all fixes in, only with the full suite and the regression check green; check again after a night and a morning.
