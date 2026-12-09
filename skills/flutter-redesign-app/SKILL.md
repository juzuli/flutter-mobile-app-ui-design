---
name: flutter-redesign-app
description: Phased redesign of an entire Flutter app - a full design review baseline with BEFORE screenshots, then a design-system pass (theme, tokens, dark mode, inline values migrated), then screen-by-screen redesign in priority order, with navigation restructuring only after explicit approval, AFTER screenshots for every screen, re-scoring, and a risk governor that stops runaway changes. Use when asked to modernize, rebrand, overhaul, re-skin, or redesign a whole Flutter app, "all the screens", "the entire UI", or to make an app "look professional / not AI-generated" end to end. For a single screen use flutter-redesign-screen; for a report only use flutter-design-review.
---

# flutter-redesign-app: The Whole App, in Phases

Orchestrates the other skills of the flutter-mobile-app-ui-design suite over a whole app. It is the
only skill allowed to propose navigation restructuring, and it ships that only after
approval.

Read in full first: `../_shared/references/redesign-protocol.md` and
`../_shared/references/review-rubric.md`. Each phase below follows the named skill's
SKILL.md (`../flutter-design-review/`, `../flutter-design-system/`,
`../flutter-nav-plan/`, `../flutter-redesign-screen/`) - read each when its phase starts.

## Phases

**Phase 0 - Baseline (flutter-design-review).** Scope = every tab root and the primary
flow from each. Full static + visual pass with `SHOT_PHASE=before` for every screen in
scope, findings, scores, `design-baseline.json`. Then present the plan: phases, screen
order, what each phase changes, and what needs approval. **Checkpoint:** wait for the
user, unless they already asked for an autonomous run; even then, navigation changes
still wait.

**Phase 1 - Identity (flutter-design-system).** Theme, tokens, dark mode, inline values
migrated onto roles across the app. This lifts every screen at once and makes the later
phases smaller. Shots of key screens light/dark after.

**Phase 2 - Navigation (only if findings require it).** Use flutter-nav-plan to write
the current and proposed Nav Reads and the diff. **Requires explicit approval** of the
diff; then implement it, keeping deep links working (redirects for moved paths) and
every flow's back behavior as planned. Skip the phase when navigation findings are only
local (a manual back button, a custom route), which phase 3 fixes per screen.

**Phase 3 - Screens.** Order: shared components first when they appear on many screens
(the tab bar and tab-root headers per `../_shared/references/platform-chrome.md`, a row
widget, an empty state), then screens by traffic and finding count
(tab roots, then their primary flows). Each screen follows the flutter-redesign-screen
flow and boundaries, converging on the blocks for archetype screens. After each screen:
analyzer clean, scan triaged, AFTER shots inspected.

**Phase 4 - Close-out.** AFTER shots for everything in scope (`SHOT_PHASE=after`),
re-score with the rubric, report the baseline delta (category letters, findings closed
vs open), refresh `design-baseline.json` and `MOBILE-DESIGN.md`, move the pictures to
`design-review/` and delete `test/design_shots/` (screenshots.md), list what was not
verified and what remains. Use the shot budget from screenshots.md per tab root.

## Governance

- **Risk governor** (redesign-protocol.md) runs across the whole run: stop and report at
  > 20% risk; hard cap 40 fixes per run. Stopping is success; the report says where to
  resume (the next phase/screen) and the user can start another run.
- **Never change silently** (redesign-protocol.md list) applies everywhere; phase 2 is the
  only place structural navigation changes happen, and only after approval.
- **Behavior parity**: every feature, action, and data flow survives. Dead controls
  (tell 51) are reported, not silently deleted.
- **Tests**: run `flutter test` at the end of every phase. A phase that breaks tests is
  not done.
- **Commits**: if the project is a git repo and the user wants commits, one commit series
  per phase/lever with messages like `style(design): FINDING-012 plant list states`.
  Never push.
- **Progress reports** at each phase boundary: what changed, score movement, shots, risk
  figure, what is next.
