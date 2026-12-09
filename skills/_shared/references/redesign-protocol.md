# Redesign Protocol

The shared method for `flutter-redesign-screen` and `flutter-redesign-app`: audit
first, change in priority order, show before/after, and govern the blast radius
mechanically.

## Contents
- [Mode detection](#mode-detection)
- [The audit](#the-audit)
- [Never change silently](#never-change-silently)
- [Modernization levers (priority order)](#modernization-levers-priority-order)
- [The fix loop](#the-fix-loop)
- [The risk governor](#the-risk-governor)
- [Before/after evidence](#beforeafter-evidence)

## Mode detection

**Preserve** - modernize within the existing brand (default when the app has real
users or a visible brand color). **Overhaul** - new visual language, same information
architecture and content. If it is ambiguous, ask once: "Should this keep the current
brand feel, or start visually fresh?"

## The audit

Run the review-rubric.md static and visual passes BEFORE proposing anything (render the
BEFORE shots with `SHOT_PHASE=before`). Additionally record the starting state:

- **Theme** - is there a `ThemeData` beyond the template? Seed, `ColorScheme`, text
  theme, component themes, extensions, dark theme; where they live. "None: inline values
  throughout" is itself the first finding.
- **Navigation structure** - destinations, route names/paths, deep links, containers.
- **Dial reading of the existing app** - infer its current EXPRESSION / MOTION /
  DENSITY; that is the starting point, not the skill baseline. A generated app usually
  reads high on expression and low on quality (gradients, emoji, colored tiles): keep
  the level and change the means (flutter-mobile-app-ui-design section 1.F). A consumer app that ends
  a redesign at EXPRESSION 3 has lost its character, not just its slop.
- **Platform posture** - unified-brand vs per-platform, and whether it is consistent.
- **Signature interactions** - anything users have learned that must survive.
- **Accessibility wins** - semantics labels, tooltips, contrast, scaling support
  already correct: do not regress them.
- **Public surface** - widget class names, constructor parameters, keys used by tests,
  route names: these are other code's contract.

## Never change silently

Require explicit user approval before touching:
- Destinations, tab order, tab labels, route names or paths, deep links (a visual
  restyle of the bar that keeps all of these, per platform-chrome.md, is allowed and
  expected when the bar is dated)
- The app's brand color (theme seed / primary) during a screen redesign; brand changes
  go through `flutter-design-system`, and the example seed in theming.md is never a
  brand color
- Widget class names, public constructor parameters, `Key`s that tests or other files use
- Theme token *names* consumed elsewhere (values may change freely in overhaul mode)
- Form semantics: field order, `autofillHints`, validation rules, what gets saved
- Learned gestures, and anything the audit marked as a signature interaction
- State management, data loading, persistence, business logic

`flutter-redesign-app` is the only skill allowed to propose navigation restructuring,
and it ships only after approval. `flutter-redesign-screen` never does; it reports the
need as OUT-OF-SCOPE.

## Modernization levers (priority order)

Apply in order; stop when the brief is satisfied. Each lever is a separate batch of
changes (a separate commit when the project uses git and the user wants commits).

1. **Tokens and theme first** - if the app has no real theme, create the minimum
   (seed + scheme + dark theme + spacing/radius tokens, theming.md). Every later lever
   consumes it. In screen scope, add only what the screen needs and say so.
2. **Type scale + spacing rhythm** - text roles instead of inline sizes, the 4pt scale,
   one screen padding. Biggest visual lift per unit of risk.
3. **Color onto roles** - inline colors to `ColorScheme`/`AppColors` roles, one accent,
   dark mode working.
4. **Structure and grouping** - kill the card stack, group with sections and dividers,
   AppBar owns the title and insets, top-aligned content, footer CTA safe-area-aware.
   Then **character**: put back, on purpose, what the generated flourishes were trying
   to do: a focal point, identity in rows (photos, avatars, monograms), color with a
   job, motion with meaning (body-patterns.md).
5. **State completeness** - skeletons, empty, error with retry, refresh.
6. **Interaction** - real ripples, 48dp targets, semantics/tooltips, form fields with
   labels/keyboards/autofill, dialogs only for destructive confirms, motion with a job.
7. **Navigation restructure** - last, approval-gated, `flutter-redesign-app` only.

## The fix loop

Per finding, smallest first within the active lever:
1. Fix exactly one finding (or one tight group sharing a cause, e.g. all inline grays in
   one file).
2. `flutter analyze` on touched files: no new errors or warnings.
3. Re-run the relevant check (`scan_tells.sh --only <file>`) to confirm the finding is
   closed; mark it `fixed` in `design-baseline.json`.
4. If the project has tests, run them at the end of each lever; a redesign that breaks
   tests is not done.
5. Every 5 fixes, recompute the risk governor.

## The risk governor

Autonomous redesign must not run away. Track a running risk percentage:

- +15% for every fix that had to be reverted, or redone a second time
- +5% for a first correction prompted by the AFTER shots (catching a regression in the
  shots and fixing it is verification working, not churn)
- +5% for every file touched beyond the screen(s) in scope (theme files created for the
  redesign count once; a shared tab bar restyle per platform-chrome.md counts once)
- +20% the first time a change touches a file unrelated to any finding
- +10% for every test that newly fails
- -5% for every 5 consecutive clean fixes (floor 0%)

**STOP and report at > 20% risk.** Hard cap regardless of risk: **20 fixes per run**
(`flutter-redesign-screen`) / **40 per run** (`flutter-redesign-app`). Stopping is a
success state: report what was fixed, what remains, and the current risk math.

## Before/after evidence

Render AFTER shots with the same test file and `SHOT_PHASE=after` once the levers are
done. In the close-out, pair them (before → after) per variant and list which findings
each visible change closed. If a variant got worse (a new overflow, a dark-mode
regression), that is a finding to fix before calling the redesign done.
