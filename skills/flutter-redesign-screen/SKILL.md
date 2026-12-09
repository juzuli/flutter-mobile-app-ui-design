---
name: flutter-redesign-screen
description: Audit-first redesign of ONE existing Flutter screen (or a tight 2-3 screen flow) - renders BEFORE screenshots, writes rated findings, then modernizes it lever by lever (theme tokens, type and spacing, color roles, structure and grouping, loading/empty/error states, interaction and forms) and renders AFTER screenshots, while keeping class names, constructor parameters, routes, and behavior intact. Use when asked to redesign, refresh, modernize, restyle, polish, clean up, or "make nicer / less ugly / more modern / more native / more professional" a specific Flutter screen, page, tab, form, or dialog. For the whole app use flutter-redesign-app; for a report without changes use flutter-design-review; for brand-new screens use flutter-mobile-app-ui-design.
---

# flutter-redesign-screen: One Screen, Audit First

Scope: one screen, or one flow of 2-3 screens sharing a job (e.g. list → add form). More
than that is `flutter-redesign-app`. Part of the flutter-mobile-app-ui-design suite.

Read in full first:
- `../_shared/references/redesign-protocol.md` - audit, never-change list, levers, fix
  loop, risk governor, before/after evidence
- `../_shared/references/review-rubric.md` - finding format and scoring
- `../_shared/references/screenshots.md` - the shot harness
- `../_shared/references/tells.md` - findings vocabulary

Build against `../flutter-mobile-app-ui-design/SKILL.md` (the redesigned screen must pass its Section 14
pre-flight), `../_shared/references/theming.md`, `../_shared/references/skeletons.md`,
and the matching block in `../_shared/blocks/` if the screen is an archetype (settings,
feed/list, empty state, sign-in form, onboarding, paywall). For content screens (lists
with people or media, conversations, profiles, grids, a home with a hero) also read
`../_shared/references/body-patterns.md`.

## Flow

1. **Stack sniff + audit.** Read the screen, its widgets, how it is reached, what it
   depends on (providers, models, callbacks), and the theme. Run
   `scan_tells.sh <root> --only <screen files>` and `flutter analyze` on them. Read
   `MOBILE-DESIGN.md` if present.
2. **BEFORE shots.** Copy the harness into `test/design_shots/`, write
   `<screen>_shot_test.dart` (the app's real theme, realistic fake data), and render
   the **shot budget** from screenshots.md (about 8 shots: in shell and scrolled on
   iPhone and Android, dark and large text on iPhone, plus small/keyboard/one
   interaction only when they apply) with `SHOT_PHASE=before`. Look at every image and
   `*.errors.txt`. Write a 2-4 sentence first impression.
3. **Mode.** Preserve (default) or overhaul; ask once only if genuinely ambiguous.
4. **Findings** for this screen only, rated high/medium/polish, numbered, with evidence.
   Score the screen (rubric math) so the close-out can show a delta.
5. **Plan the pass.** In one short message: which levers, which findings each closes,
   and what will NOT change (class names, constructor, route, data flow, behavior). If the
   user already said to go ahead ("just do it", "make the changes"), proceed without
   waiting; otherwise wait for approval.
6. **Fix loop** (redesign-protocol.md), levers in order:
   1. tokens/theme - if the app has no real theme, create the minimal `lib/theme/`
      (theming.md, light + dark) and wire it into `MaterialApp`; say this touches
      `main.dart` and that other screens will pick up the new theme roles (mention
      `flutter-design-system` to migrate them). **The seed is the app's current primary
      color, even when that is the template purple** (then flag tell 2 and offer
      `flutter-design-system` for a brand color). Never use the example seed from
      theming.md, and never introduce a new brand color in a screen redesign: the rest
      of the app would end up in two colors.
   2. type + spacing → 3. color roles → 4. structure/grouping (converge on the block),
   then character at the app's expression level: each removed flourish (gradient
   band, emoji tiles, colored cards) is replaced by an intentional one (hero block,
   photos or monograms in rows, tonal color on what matters, motion on state changes;
   `../_shared/references/body-patterns.md`) → 5. states → 6. interaction, forms,
   semantics, copy.
   After each lever: `flutter analyze` on touched files, rerun the scan on the screen,
   update the risk governor. Stop at > 20% risk or 20 fixes.
7. **AFTER shots** with the same test file and `SHOT_PHASE=after`. Compare pairs; any
   regression (new overflow, dark-mode problem) is fixed before closing. Re-render only
   the shots a fix touched, not the whole set, while iterating.
8. **Close out.** Report: findings closed vs remaining (with numbers), before → after
   score, the shot pairs (paths), files changed and why, what did not change, anything
   out of scope (with the skill that handles it), and what was not verified. Refresh
   `design-baseline.json` and `MOBILE-DESIGN.md` (create it if missing: App Read, dials,
   token decisions, changelog line). Clean up the harness (screenshots.md: pictures to
   `design-review/<screen>/`, `test/design_shots/` deleted). Write the reply for someone who has not read this
   skill: plain words, no skill file names or section numbers, and an accurate list of
   every file you changed outside the screen (main.dart, the shell, theme files).

## Hard boundaries

* **Never changes** without approval: the screen's class name, public constructor
  parameters, `Key`s used by tests, route name/path, deep links, its position in the nav
  tree, the app's brand color (theme seed / primary), form field semantics (what is collected, validation rules, autofill), data
  loading, persistence, and business logic. A finding that needs one of these is
  reported as OUT-OF-SCOPE with a pointer to `flutter-redesign-app`.
* **Shared bars get restyled, not restructured.** If the screen sits under a tab bar or
  app shell that looks dated (tell 54: an opaque M2 `BottomNavigationBar`, a FAB docked
  over a blank slot, a bar that ignores the theme), restyle it in the same pass with
  `../_shared/references/platform-chrome.md`: same destinations, same order, same
  labels, any center action kept in the same position (moved into the bar), colors from
  the app's current theme. The plan says this changes the bar on every tab, and the
  AFTER shots show the screen inside the shell on iPhone and Android. Adding, removing,
  renaming, or reordering destinations, or moving the action elsewhere, is a navigation
  change: propose it and ask first. The shell file counts as one extra file for risk.
* **Top bars count as part of the screen.** The screen's own header follows
  platform-chrome.md "Headers: sliver, minimal, fading": a `CustomScrollView` with
  `LargeTitleHeader` (tab root) or `MinimalSliverBar` (pushed screen) first and
  `ChromeScrollEnd` last, nothing behind the bar at rest, collapse and a soft fade on
  scroll, actions in glass on iOS, a search action as `HeaderSearchField` under the
  title. A gradient or greeting band used as a header is replaced, not restyled; its
  content (a summary, a count) moves into the first sliver below the header.
* **Blocks first.** For archetype screens, diff against the block and converge on it
  rather than inventing a third pattern.
* **No scope creep.** Widgets shared with other screens change only when the change is
  invisible elsewhere or the user approves; every extra file costs +5% risk on purpose.
  Theme files created in lever 1 count once.
* **Behavior parity.** Every action the old screen offered still exists and still calls
  the same callback/provider. If the old screen had a dead control (tell 51), do not
  silently delete it - report it and ask, or keep it and flag it.
* **Done means:** analyzer clean for touched files, scan hits triaged, AFTER shots
  rendered and inspected, flutter-mobile-app-ui-design Section 14 pre-flight passed, existing tests
  still pass (`flutter test`, excluding nothing but the design shots if they are slow).
