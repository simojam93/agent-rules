# Kickoff and M0: before any code

Close each phase with a written file. Phases 1 to 4 deserve the strongest model available; the owner often writes the strategy with that model in a separate chat and hands over the document.

## 1. The ground

1. **Environment.** Run the repository's build and full tests on `main`, and write the result in `STATUS.md` under "Environment", with the machine, OS, toolchain and timings. Known failures on `main` go there too: they are the baseline you'll compare against later.
2. **Remotes and branches.** `git fetch` every remote. List the developers' active branches (author, date, commits ahead of `main`). Recent ones will land first, and our work must coexist with them.
3. **Hot files.** Find the files every active branch touches. Every line we change there is a probable conflict.
4. **Roadmap.** Read the developers' declared plans, and `git grep` all branches to see whether someone is already building our thing. If so, coordinate; if not, say it is free space.
5. **Map the code** we need, with paths and lines:
   - what exists and what is missing;
   - extension points (protocols, roles, composition points);
   - closed lists (enums, switches, schema CHECKs). Touching those is the maintainers' decision.
6. **Unwritten rules** read from the code: dependencies, one type per file, error modelling, which parts belong to which maintainer.
7. **ADRs and guides** that touch the component (architecture decision records, style and implementation guides): read each and mark it "compatible" or "in conflict" with the plan. A conflict stops the work until the owner or the maintainer decides.
8. **Who already solved it.** Look for the same problem solved well: elsewhere in the repository, in a sibling product, in a competitor, in a library or an established practice. Study the real solution, not your idea of it. Write what you take from them (behaviour only, never code, texts, assets or names) and what is ours, and why ours is better where it differs. If you don't know how others do it, say so.

Output: "What exists and what is missing", where every claim has a path, plus the baseline of known failures and the list of ADRs with their verdict.

## 2. External facts, checked today

Vendor specs, prices, limits and platform rules are read **today** on the official pages, with the URL and the date, never from memory. Anything you can't verify is marked "to verify" and is not used to decide. You reread the decisive facts yourself, even when a sub-agent found them.

## 3. Decisions D1 to Dn

A numbered list, each with its reason and the code path that motivates it:

- **Where the code goes:** inside an existing layer, never a new top-level layer.
- **Names**, checked with `git grep` for collisions.
- **Built by addition**, with one entry point and small hooks.
- **What belongs to a maintainer stays theirs:** write a proposal and use a reversible side solution meanwhile.
- **No new dependencies:** no third-party packages. The platform's own system frameworks are fine.
- **Language of new UI labels:** the product's own language. Copy is reviewed with the owner.
- **Security:** secrets in the keychain, external input treated as data, no irreversible action without confirmation.
- **The switch:** server-side, off by default, with a debug override (see the switch contract template).

Every decision that touches a boundary becomes a question for the maintainers in the first issue or message. Without an answer, take the most conservative option and say so.

## 4. The plan (`PLAN-<NAME>.md`)

1. The thesis, in a paragraph.
2. What exists and what is missing.
3. External facts.
4. Decisions D1 to Dn.
5. **Milestones:** each is a branch `<prefix>/agent/<n>-<slug>` (and a draft pull request only if the owner wants them at that stage). Each has value on its own and can be integrated on its own. Order them by value and dependencies. M0 is always "preparation and proposal". Estimates are declared uncertain.
6. The checks for every delivery (`verification.md`).
7. Questions for the maintainers.
8. Risks.

## 5. The owner's decisions

Business and product choices are the owner's. Bring each with:
- a recommendation;
- a clickable or visual mock-up when it is about UI;
- the numbers.

Record the answer word for word, in quotes, as a numbered entry under "Owner's decisions" in `STATUS.md`. The owner may change their mind later. Record that as a new decision; don't edit the old one.

## 6. Product facts (`FACTS-<product>.md`)

At the end of M0, write or update `<projects folder>/FACTS-<product>.md` from the template in `templates.md`. It holds what stays true across projects on the same product: repositories and folders, people and areas, build and test commands, switches and where they exist, the backend's commands, known failures on `main`, secret names (names only, never values), commit conventions, open items before production. Date it: a new project rechecks every pointer before using it.
