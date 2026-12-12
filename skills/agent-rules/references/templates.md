# Templates

Contents: STATUS.md · PLAN · REQUESTS · FACTS-<product> · Common rules · Implementer brief · Adversary brief · Outside tester brief · Switch contract · Handoff note · Delivery · Draft pull request body · Message for the developers · Design handoff README

The coordination files (STATUS, PLAN, REQUESTS, FACTS) are written in the owner's language; translate the headings below when the owner uses another language. The delivery document and everything that goes to the developers' repository use the repository's language.

---

## STATUS.md (the project's source of truth)

```markdown
# Status: <project>

## Owner's details
- Identity for commits: <Owner Name <email>>
- Language: <language>
- Branch prefix: <prefix>
- Team: <who integrates>, <who designs>, <who owns which areas>
- Projects folder: <path>
- Rules on disclosing AI tools: <the repository's and the company's rules, or "none found">

## Owner's decisions
1. **<title>** (<date>), <name>: "<their exact words>". <what follows from it, in one line>.

## Milestones
| # | Piece | Branch | Tip | State | Notes |
|---|---|---|---|---|---|

## Environment
- Machine, OS, tools, build and test times; reference commands.
- Known failures on main (the baseline).

## Checks run
- <date, who>: `<command>` gives <outcome with the numbers>.

## Open requests to the owner
(see REQUESTS.md)

## Rules for the absence
(filled in when the owner leaves: what you decide alone, what stops you, use of the screen, usage limits, other agents)

## Notes between sessions
## Decisions to review
- <date>: <prudent choice made without the owner> because <reason>; how to undo it.

## <Dated work sections, at the bottom, one per day or phase>
```

Rules: every session updates it at the end of every delivery. Decisions are append-only. Every check names the exact command and its numbers.

---

## PLAN-<NAME>.md

Thesis · What exists and what is missing (with paths) · External facts (URL and date) · Decisions D1 to Dn · Milestones · Checks per delivery · Questions for the maintainers · Risks. See `kickoff.md`.

---

## REQUESTS.md

```markdown
# Requests to the owner: numbered steps

## <Letter>. <What> (<when it is needed>, <whether it blocks>)
1. <exact step, with the button's name as it appears>
2. …
What to tell me at the end: "…".

## When you're back
1. …

## Summary
| What | When | State |
|---|---|---|
```

---

## FACTS-<product>.md (product facts, shared by every project on that product)

````markdown
# <Product>: project facts

True as of <date>. Recheck the pointers before using them.

## People
| Who | Area |
|---|---|

## Repositories and folders
| Folder | Repository or role |
|---|---|

## Product rules
(from the repository's CLAUDE.md or AGENTS.md; what applies to the interface and what doesn't; copy rules)

## Where defects hide
(from the adversary rounds of earlier projects: every adversary brief cites it)
- <kind of defect>: <example, project and date>.

## Owner's visual decisions
- <date>: "<exact words>". <what applies to the whole product>.

## Build and test
```sh
<exact commands>
```
- Known failures on main (not ours): …
- Suites sensitive to timing or to the screen: …

## Switches
- Where they exist (branch or pull request, if not yet on main): …
- Keys, server flag, debug override, the app's API: …
- Isolated run: …

## Backend
```sh
<exact commands>
```
- Local stack and shared lock: …
- Migrations, allowlists: …

## Secrets (names only)
- `<service>`: what it is for.

## Commits
Identity: <Owner Name <email>>. Message conventions: … Rules on disclosing AI tools: …

## Before production
- …

## State as of <date>
- Draft deliveries: …
````

---

## Common rules for a project (`briefs/rules-<project>.md`)

Write them once per project and point every brief at them, so you don't repeat them:

```
Context: <product in two lines>. Read the repository's rules first (<files>) and <FACTS-product.md>.

1. Worktree and branch: <given in the brief>, cut from <umbrella> @ <sha>. Verify `git rev-parse HEAD` first.
2. Work only in your area (listed in the brief). A defect elsewhere goes in your note under
   "For other areas" with file:line and an idea for a failing test.
3. Test first: a failing test first, seen failing for the right reason, committed before or with the fix
   (test commit, then fix commit). Minimal code. Tests mirror the source tree.
4. Additive: logic in new files; small hooks in existing files; no reformatting; no new dependencies.
5. Switch: new features off by default (see <contract>); bug fixes need none. New behaviour nobody asked
   for is an open question with a recommendation, never code.
6. UI: follow references/ux-review.md section 1 (design system only, every state has a next step, copy rules,
   screenshots of every state touched).
7. Commits: author and committer exactly <Owner Name <email>>; AI disclosure as the repository and the
   company require: <rule>; <repository language>; commit only your files, by path.
   Never commit <project files that editors rewrite>.
8. No push, pull request or gh writes; no --force, rebase or amend; never delete permanently (Trash);
   never print secrets.
9. Builds in $TMPDIR/builds/<repo>-<slug>; one build folder; check free disk space first, no build under
   the lower threshold. <Mobile: your own simulator, created and deleted by you | Desktop: no app tests,
   the coordinating session runs them>. Never launch the app's UI.
10. Checks before handing over: every suite that reads what you changed (say which you did not run),
    the build, `git diff --check <base>...HEAD`, `git merge-tree --write-tree` against <base> and origin/main.
    One full suite run per round.
11. Note in <notes folder>/<piece>.md: tip and commits; each defect (file:line, what a user would see,
    fixed or not, test name); checks with exact commands and counts; "For other areas"; open questions
    with recommendations; what you did not cover. Reply with the tip and a 5 line summary.
    Never message the owner: the coordinating session does.
```

---

## Implementer brief

Every brief is the session's only context, so it must stand alone. Start the session with a background paragraph (goal, decisions, constraints), the brief as its first message, and the model chosen for the job:

```
# Piece <n>-<slug>, round <r> (<date>)

<Goal, in one sentence, in what a user would see.>

Worktree and branch: <path>, <prefix>/agent/<n>-<slug>, from <sha>. Rules: <briefs/rules-project.md>.
Your area: <files and folders>. Do NOT touch: <areas of the sessions running in parallel>.
Read first: <notes, contracts, the previous round's note, the adversary's note>.

To do:
1. <item, what a user would see, where it lives>
2. …
Adversary's red tests to make pass (round > 1): <files>. Never edit them.
Decisions that apply: <numbered, with source>.

Note: <notes folder>/<piece>.md. Reply with the tip and a short summary.
```

---

## Adversary brief

When you can, run the adversary on a different model family from the implementer (section 1b of the skill).

```
# Adversary round <r> for piece <n>-<slug> (<date>)

Worktree <path>, branch <prefix>/agent/<n>-<slug>-adversary[-r], cut from the implementer's tip <sha>.
Verify HEAD. You are a fresh adversary: never touch production code; only test files named
*AdversarialTests* (or *adversarial* where the language names files differently).

Read: the ticket <brief of the piece>, the rules <rules-project.md>, the implementer's note,
`git log -p <base>..<tip>`, and "Where defects hide" in <FACTS-product.md>.
Look first at: the same value shown two ways, a rule computed in two places, <the product's list>.

Jobs before attacking (if any): <rewrite earlier adversarial tests that a decision changed, with the decision>.

Attack: <what changed, and the properties it must hold>. Report a failure only for a defect a real user
could meet; very rare cases go in your note under "Known, not pinned", with how rare.
If the piece shows something, also follow references/ux-review.md section 2.

Run <the suites>, once. Commit your tests. Note: <notes folder>/<piece>-adversary[-r].md.
Reply with the tip and the failing tests, or say plainly that none fail.
```

---

## Outside tester brief

```
You are trying <product> for the first time. You know nothing about how it is built.
Goal: <one goal in the user's words>.
You have: <isolated build in the simulator / browser URL / isolated desktop run>. Act only inside the product.
Report: whether you reached the goal and in how many steps; where you hesitated or got stuck and what you
expected; every label or message you didn't understand, quoted; screenshots of the moments you got stuck.
```

---

## Switch contract (`contract-<area>-features.md`)

```markdown
# Contract: every new <area> feature is a switchable plug-in

<Owner>, <date>: "<their sentence>".

| Feature | Key | When off |
|---|---|---|

Default: off. A missing key, or a value that is not a boolean, is off.

Where the switches come from:
1. Server: a public flag `<name>`, a JSON object of booleans, seeded `{}`, returned whether the main feature is on or off.
2. Local override, debug builds only: env `<PREFIX>_FEATURES=<keys>|all`. Release builds ignore it.

App API: <file>; `isOn(.key)`; inject it in tests (never mutate the shared instance); in models, read the switch once per turn.

Rules: one check at the entry point; no user data lost when off; each feature has a test that the old behaviour holds with it off.
```

**Features reserved to a plan** (for example "only for paid plans"):
- The server decides. Put the entitlement in what it already returns per account (for example `features` or `limits` in the entitlements) and enforce it on the server wherever it costs money.
- The app only reads it and shows the locked state: visible with a lock that opens the plans, or hidden. Which of the two is the owner's choice.
- With the plans switch off, only the feature switch decides.
- Never hard-code plan names or prices in the app: they are pending decisions with the team. Use entitlement keys.

---

## Handoff note (`<piece>.md`, written by each side session)

Tip and commits · design · provider or variant matrix if any · the developers' files touched (lines added and removed, what each hook does) · each defect (file:line, what a user would see, fixed or not, test name) · checks (exact commands, counts) and the suites not run · mutations · screenshots of every state touched (UI pieces) · "For other areas" · known, not pinned (adversary) · open questions, each with a recommendation · not done, and why · state word ("attacked", "claimed only", "not seen live").

---

## Delivery (`DELIVERY-<date>.md`)

```markdown
# <Project>: delivery for review

<One paragraph: ready for review and integration, not released; what is and isn't published.>

## 1. The candidates
| | App | Backend |
|---|---|---|
| Branch | | |
| Tip | <full sha> | <full sha> |
| Base | | |
| Merge with current main | clean at <date> | |

## 2. What the app candidate contains
| Piece | Branch inside the candidate | Switch | Developer note |
Not built, on purpose: …   Defaults: …

## 3. What the backend candidate contains
## 4. Behaviour changed (what a user sees, piece by piece)
## 5. Switches and flags (removed, with the empty grep, or confirmation there were none)
## 6. ADRs and guides read, each with its verdict
## 7. Checks (exact commands, outcomes and counts: off and on, focused suites, package, mutations, backend, against the baseline on main)
## 8. Main thread (measures, and the tests that cover them)
## 9. What the adversaries found, round by round, and how it was fixed
## 10. Known problems (known, not pinned)
## 11. Live tests and UI walk (date, build, what was done, evidence from the database or store, screenshot board, outside tester)
## 12. Limits and human actions required
## 13. What <integrator> runs to deploy (numbered, with verification queries)
## 14. Where to read more

"All green" without commands and numbers doesn't count.
```

---

## Draft pull request body

The delivery without local paths, written as the owner. The first paragraph says it is the single place to review, points to the companion pull request, and says that nothing is deployed and the switches are off. It includes a Checks section with the counts, and names the adversary rounds (or says "Adversary: not needed" with the reason, for a minimal fix). Disclose AI tools as the repository's and the company's rules require.

When you supersede old drafts: `gh pr close <n> --comment "Superseded by #<new>, which …"` (branches kept). Check containment first: `git merge-base --is-ancestor <old head> <new branch>`.

---

## Message for the developers (in the owner's language, sent by the owner)

```
Hi <names>,
the work on <…> is ready for your review. It is in <n> draft pull requests:
- App: <link> (branch …)
- Backend: <link> (branch …)
The description of <…> is the single delivery document. I closed the old drafts <…>.

**What's inside**: <short points; switches and defaults>
**Tests**: <numbers, baseline>

**<Integrator>, to put it all together**
1. Backend first: … (migrations, checks)
2. Then the app: … (what users see with everything off)
3. To try it locally: …
4. To decide together: …
5. Turning the features on: …

**<Designer>, for design**: it is a working proposal; I'm sending you the folder <…>; the open points: …

Nothing is in production.
<Owner>
```

---

## Design handoff README (`design-handoff-<area>/README.md`)

For the designer, from the owner. One table per feature: switch, what it adds, developer note. Screenshots with synthetic data, switches on and off, with what each one shows. Note artefacts of offscreen rendering (for example translucent materials drawn white). List the placement decisions to review, and the references used (for example screenshots of other products the owner liked).
