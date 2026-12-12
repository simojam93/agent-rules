# Tracking (product analytics)

General rules for any product. A product's own choices (the analytics tool, the event list, what counts as sensitive, properties sent with every event) go in `FACTS-<product>.md`.

## What to track
- **Question first.** Each event answers a product question. No question, no event.
- **Reuse before adding.** Another cut of the same question is a property on an existing event, never a new event.
- **Once per occurrence.** Something that happens many times becomes a counter.

## Privacy
- **Minimum data.** Only what the question needs: counts, durations, yes or no, words from closed lists.
- **No personal data or content** (what people type, see or own). Sensitive values only if the product decides so, written in its facts file.
- **Consent first:** if the person turns tracking off, nothing leaves.

## In the code
- **One place defines the events** and their properties; call sites never invent names as strings.
- **One documented list** of the events, kept in step with the code.
- **Stable names.** Renaming an event breaks the charts built on it.
- **Tracking never slows the product** or breaks it when it fails.
- **Test and debug data stay out** of the real numbers (not sent, or marked and filtered).

## Tests and live check
- The action sends the event once, with the right properties, on every path (success, error, undo).
- The adversary looks for double sends, missing sends and data that should not leave.
- Before a piece is "attacked": the events are seen arriving in the analytics tool.
