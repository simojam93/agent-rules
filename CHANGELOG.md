# Changelog

## 0.1.0 (unreleased)

First release.

- **The method as one skill.** `agent-rules` covers the roles (owner, coordinating session, implementer, adversary, outside tester), the fixed rules, the build and break loop with test first development, independent verification, UI and tracking checks, running the work across sessions, builds and cleanup, working with the owner, away mode, delivery and the lessons learned.
- **Builder and breaker from different model families**, as a recommended option.
- **Templates** for the coordination files (`STATUS.md`, `PLAN-<name>.md`, `REQUESTS.md`, `FACTS-<product>.md`), the briefs for implementer, adversary and outside tester, the switch contract, the handoff note, the delivery, the pull request body, the message for the developers and the design handoff.
- **`check-branch.sh`**, static checks on a delivered branch: authors, trailers and AI-tool mentions, whitespace, the developers' files touched, merges against the base and `main`, and whether the branch was pushed.
