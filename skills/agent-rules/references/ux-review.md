# UI and UX review

Function first, then look. Every piece that shows something to a person goes through four passes: the implementer builds it simple, the adversary attacks it, an outside tester uses it cold, and the coordinating session walks it and brings the owner a screenshot board. Coherence is the coordinating session's to confirm; taste is the owner's.

The checklists start from established usability heuristics (Nielsen's ten: visible system status, the user's language, user control and undo, consistency, error prevention, recognition over recall, efficiency, minimal design, helpful errors, help where needed). Don't invent another framework; apply these to the product in front of you.

## 1. Implementer: solid and simple

Before building:
- Find how the product already does the same kind of thing (a list, a sheet, an error, a setting) and reuse that pattern. When the product has nothing similar, find how a good competitor does it (rule 8: never reinvent, never copy).
- Choose the shortest path for the user's task. Count the steps; fewer is better unless a step prevents a real mistake.

While building:
- No new concepts, screens, modes or settings unless the task needs them. Anything that would make the product more complicated becomes an open question in the note, with a recommendation, never code.
- Only the product's design system: its colours, sizes, fonts, spacing and components. No new tokens.
- Every state has a next step: empty (what to do to fill it), loading (what is happening, and for how long when it is long), error (what happened in the user's words, and a control to retry or go on), offline, no permission.
- Text follows the product's copy rules (in `FACTS-<product>.md` or the repository's rules). Each thing is said once, where it is needed; no filler that repeats what another screen already says.
- Formats come from the product's formatters (numbers, dates, sizes, durations), never written by hand.
- Controls are where a user looks for them, and look like what they do.

Hand over:
- Screenshots of every state touched: normal, empty, loading, error, long text, large text size, light and dark, the smallest supported screen.
- In the note: the user's task, its steps before and after, and the patterns reused (with paths).

## 2. Adversary: does it work, and does it hold together

Automated tests where the platform allows them (adversarial files only):
- Text: truncation and wrapping with long values and large text sizes; the same value written the same way on every screen that shows it; formats (decimal separator, units, plural forms).
- Layout: views that overlap or leave the screen at the smallest size; empty and error states that render a control.
- Behaviour: every control does something; every task can be completed and undone; no state without a way out.

From the screenshots and the build (a defect list in the note, each with screenshot, screen and why it matters):
- overlaps, misalignment, inconsistent spacing or sizes between screens;
- the same thing named or shown two ways in two places;
- repeated or filler copy;
- dead ends, controls that don't respond, two ways to do the same action;
- things placed where a user wouldn't look for them;
- anything that made the product more complicated than the task needs.

Only report what a real user would meet. Taste is not a defect: write it as an observation.

## 3. Outside tester: is it simple for someone new

A fresh agent with no context, no code and no plan. It gets:
- a goal in the user's words ("connect your watch", "export the song"), never the steps;
- a fresh install or isolated run of the build (simulator, browser, or an isolated desktop run the coordinating session prepares);
- permission to look and act only inside the product.

It reports:
- whether it reached the goal, and how many steps it took;
- where it hesitated or got stuck, and what it expected to find;
- every label or message it didn't understand, quoted;
- screenshots of the moments it got stuck.

Run it for every new flow and after big changes to an existing one. One or two goals per run.

## 4. Coordinating session: the walk and the board

- Walk every new state yourself on the build that will be delivered (switches on and off), from the user's real data where possible.
- Merge your findings, the adversary's list and the outside tester's report into **one** reasoned brief for the implementer. Drop taste; keep what a user would feel.
- Bring the owner a **before and after board**: one row per screen or state, the screenshots side by side, one line on what changed and why. Ask for few screenshots back, and only for real evidence.
- Record what was seen live and what was not, with the state words ("attacked", "claimed only", "not seen live"). Look, colours, sizes and voice are confirmed only live or on a screenshot.
- The owner decides taste. Their visual decisions go under "Owner's decisions" in their words, and into `FACTS-<product>.md` when they hold for the whole product.
