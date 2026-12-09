# MOBILE-DESIGN.md template

`MOBILE-DESIGN.md` at the project root is the design source of truth: later sessions
and other agents read it before any UI decision, so screen 5 does not drift into a
different app from screen 1. Skills in this suite create it when missing and refresh it
(never fork it) when it exists, appending a changelog line each time.

Ownership: `flutter-mobile-app-ui-design` and `flutter-redesign-*` write the reads and dials;
`flutter-nav-plan` writes the Nav Read; `flutter-design-system` writes the tokens and
component decisions. Every skill may append to "Do / Don't" and the changelog.

Keep it short and concrete. It records decisions, not explanations of Flutter.

```markdown
# MOBILE-DESIGN.md

## App Read
APP READ: <app kind> for <audience>, <vibe> language, leaning <Material 3 / Cupertino / branded>.
platforms: iOS <first-class|best-effort> · Android <first-class|best-effort> · web/desktop <none|best-effort>
posture: <unified-brand | iOS-first | Android-first | per-platform-native>
offline: <N/A local-first | cached reads | full offline>

## Dials
DESIGN_EXPRESSION: <1-10>  MOTION_INTENSITY: <1-10>  VISUAL_DENSITY: <1-10>
Signature element: <the one bold move, and where it lives>

## Nav Read
<paste the Nav Read block (navigation.md format)>

## Tokens
- Seed: <hex> (<why>) · scheme variant: <tonalSpot|fidelity|...> · dark mode: <system|user setting>
- Accent: primary only. Secondary/tertiary used for: <charts | categories | none>
- Custom roles (AppColors): <success, warning, ...>
- Type: <system | family + where bundled>. Screen title: <LargeTitleHeader | MinimalSliverBar | AppBar>. Row title: titleMedium. Body: bodyLarge. Meta: bodySmall.
- Spacing: 4pt scale, screen padding <16|20>
- Radius: sm 8 inputs/chips · md 12 cards/buttons · lg 16 sheets/dialogs · full: <where, if anywhere>
- Elevation: tone first; shadow only on <FAB, menus>
- Motion: fast 120ms press · medium 220ms state · slow 350ms layout; reduced motion honored

## Components
- Primary action: <FilledButton, full width in footers only>
- Lists: <ListTile + dividers | cards for discrete objects only>
- Settings: <grouped ListTile sections | CupertinoListSection.insetGrouped>
- Inputs: <filled, labelText, radius sm>
- Empty states: <icon + title + one line + action>
- Feedback: <SnackBar for undoable changes; dialogs only for destructive confirms>

## Do / Don't (this app)
- Do: <...>
- Don't: <...>

## Changelog
- <YYYY-MM-DD> <skill>: <what was decided or changed>
```
