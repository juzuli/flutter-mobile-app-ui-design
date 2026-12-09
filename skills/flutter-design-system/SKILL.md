---
name: flutter-design-system
description: Create or repair a Flutter app's design system - chooses a seed color and Material 3 scheme variant (with a SAFE vs RISK proposal), writes lib/theme/ (light and dark ColorScheme, TextTheme decisions, component themes, an AppColors ThemeExtension for success/warning, spacing/radius/motion tokens, a context extension), wires it into MaterialApp, migrates hardcoded colors, font sizes, radii, and shadows onto theme roles, and records the decisions in MOBILE-DESIGN.md. Use when a Flutter app has no real theme, still uses the flutter create deepPurple seed, has hex colors and Colors.grey[600] scattered through screens, lacks dark mode, needs a new brand palette, or when the user asks for a theme, design tokens, color scheme, typography scale, style guide, or brand colors in Flutter.
---

# flutter-design-system: Tokens + Theme

Gives the app one source of visual truth so screens stop drifting. Changes how things
are *colored, typed, and shaped*; does not restructure screens (that is the redesign
skills). Part of the flutter-mobile-app-ui-design suite.

Read in full first: `../_shared/references/theming.md` (the structure and reference
implementation you will adapt). Also `../flutter-mobile-app-ui-design/SKILL.md` sections 0-1 (App Read,
dials) and 6.1-6.3, and `../_shared/references/versions.md` for API currency.

## Flow

1. **Sniff and inventory.**
   - Existing theme: `ThemeData(`, `ColorScheme`, `lib/theme/`, `darkTheme`, `themeMode`,
     custom `ThemeExtension`s, fonts in `pubspec.yaml`, `google_fonts` usage.
   - Brand evidence: the color the app already uses for its primary actions, logo or
     launcher icon colors in assets, anything the user said.
   - Inline inventory: run `bash ../_shared/scripts/scan_tells.sh <root>` and record the
     counts for tells 2, 4, 5, 6, 11, 12, 14, 15, 16 - these are the before numbers.
2. **App Read + dials** (flutter-mobile-app-ui-design 0-1), briefly. Expression drives the scheme
   variant and how far typography/shape may go.
3. **Propose** (theming.md, SAFE / RISK): two directions, three lines each (seed +
   variant, type, shape) plus the one thing RISK does that SAFE does not. Render both if
   cheap (a shot of one key screen under each theme). Wait for a choice - unless the user
   already gave the brand color and asked you to proceed; then build SAFE from their
   color (variant `fidelity`, so the brand reads as itself) and mention RISK in one line
   at the end.
4. **Write `lib/theme/`** following theming.md: `tokens.dart`, `app_colors.dart`,
   `app_theme.dart` (light + dark from one seed, component themes, page transitions,
   extensions), `context_ext.dart`. Keep existing token or extension *names* that other
   code already uses; change their values freely.
5. **Wire it.** `MaterialApp(theme: AppTheme.light, darkTheme: AppTheme.dark, themeMode:
   ...)`. Use `ThemeMode.system`, or the app's existing theme setting if one exists and
   is actually read (if a "Dark mode" switch exists but is dead, wire it or flag it).
6. **Migrate** inline values to roles screen by screen, using the mapping table in
   theming.md. Judge each value by its job, not its hex. Snap font sizes to text roles,
   radii to `AppRadius`, paddings to `AppSpace`, hand-written shadows to tone or
   `elevation`. Do not change layout or structure; if a value has no sensible role
   (an illustration's colors, a chart palette), leave it and note it. Exception: a
   layout error the shots expose (an overflow stripe) that one widget fixes
   (`Expanded`/`Flexible`, `maxLines` + ellipsis) gets fixed and reported; anything
   bigger is reported for the redesign skills.
7. **Verify.**
   - `flutter analyze`: no new errors/warnings; no deprecated APIs in theme files.
   - Rerun the scan: report before → after counts for the tells in step 1.
   - Shots (screenshots.md) of 2-4 key screens in light and dark, before and after the
     migration. Look for contrast problems, unreadable text on tinted surfaces, and
     anything that changed meaning (an error color that became the accent).
   - Brand presence (theming.md): side by side with the before shots, does the light
     theme still read as the brand, and do cards separate from the page? If it looks
     paler and flatter than before, fix the variant or card roles first.
   - `flutter test` still passes.
8. **Record** the Tokens and Components sections of `MOBILE-DESIGN.md` (template in
   `../_shared/references/mobile-design-template.md`) and a changelog line. Clean up
   the shot harness (screenshots.md): pictures to `design-review/theme/`,
   `test/design_shots/` deleted.
9. **Report**: chosen direction and why, files written, counts before → after, shot
   pairs, what you checked in the dark shots (contrast figures for light **and** dark),
   values deliberately left inline (with reasons), and what the redesign skills could
   improve next. If the app's bars are dated (tell 54), say so and point to
   `flutter-redesign-screen` / platform-chrome.md; the theme pass recolors them but does
   not restyle them.

## Rules

- **Avoid the template defaults** as a seed: `Colors.deepPurple`, indigo/violet,
  `#6750A4` (tell 2), unless the brand truly is purple.
- **Dark mode is not optional**; both schemes from the same seed, both checked in shots.
- **Spacing/radius/motion are const classes**, not ThemeExtensions (theming.md explains
  why); colors that vary by brightness go in `AppColors`.
- **One accent.** Secondary and tertiary roles get a stated purpose (charts, categories)
  or are left alone.
- **No font churn by default.** Keep system fonts unless the brief or the RISK direction
  calls for a bundled family.
- **Risk governor** (redesign-protocol.md) applies to the migration: it touches many
  files by nature, so it is scoped by role, not by screen - stop and report if a
  migration step changes behavior, breaks tests, or needs layout changes.
