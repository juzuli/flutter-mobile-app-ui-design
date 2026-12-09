# Flutter Mobile App UI Design

**Mobile app UI design for Flutter apps built with AI.** A suite of Claude Code skills that stops
agents from generating the Flutter UI everyone can spot from across the room: the
`flutter create` deep-purple seed, indigo gradient headers, "Welcome back, Sarah! 👋",
three stat tiles, gray pages of white rounded cards, a center-docked FAB, emoji icons,
and a centered spinner.

## The skills

| Skill | Owns | Use when |
|---|---|---|
| `flutter-mobile-app-ui-design` | **Building** new screens, features, apps | "build me a...", any new Flutter UI |
| `flutter-nav-plan` | **Navigation structure** (Nav Read, route table, back behavior) | planning or restructuring navigation, before code |
| `flutter-design-system` | **Theme + tokens** (ColorScheme light/dark, text roles, component themes, ThemeExtension, spacing/radius/motion) and migrating inline values | no real theme, template purple, hardcoded colors everywhere, no dark mode |
| `flutter-design-review` | **Auditing**: findings, Design Score + AI Slop Score, baseline file | "review / audit / critique my app's design" |
| `flutter-redesign-screen` | **Redesigning one screen** (or a 2-3 screen flow), audit first, before/after shots | "make this screen nicer" |
| `flutter-redesign-app` | **Whole-app redesign** in phases; the only skill that may propose nav restructuring (approval-gated) | "modernize / rebrand the whole app" |

**Which one?**
- Nothing exists yet → `flutter-nav-plan`, then `flutter-design-system`, then
  `flutter-mobile-app-ui-design`. Or just `flutter-mobile-app-ui-design`, which does light versions of both inline.
- App exists, want to know what's wrong → `flutter-design-review`.
- App exists, want it improved → `flutter-redesign-screen` (one screen) or
  `flutter-redesign-app` (all of it).

## How it works

- **Commit before code.** Every skill starts with a stack sniff and an App Read (app kind,
  audience, vibe, platform posture) and sets three dials (`DESIGN_EXPRESSION`,
  `MOTION_INTENSITY`, `VISUAL_DENSITY`) with hard floors: 48dp targets, text scaling
  never disabled, reduced motion honored, contrast, labels on icon-only controls.
- **Theme, not values.** Screens ask for Material 3 roles (`onSurfaceVariant`,
  `surfaceContainerLow`, `titleMedium`) and const tokens (`AppSpace`, `AppRadius`,
  `AppMotion`), never `Colors.grey[600]` or `fontSize: 28`.
- **Current platform chrome.** Sliver headers that are minimal at rest, collapse and
  snap on scroll, and on iOS let content dissolve into a soft fade under glass buttons
  (checked against WhatsApp, Telegram and Instagram recordings); the title moves into
  the button row when there are few buttons; an iOS 26/27-style
  floating glass tab bar; the short Material 3 navigation bar; all built from Flutter
  built-ins (`platform-chrome.md`).
- **Expressive, not generated.** Consumer apps default to a livelier expression level;
  a redesign replaces each generated flourish (gradient banner, emoji tiles, card stack)
  with an intentional one (a hero figure, photos and monograms in rows, color with a
  job, motion on state changes) instead of stripping the screen bare
  (`body-patterns.md`, patterns taken from WhatsApp, Telegram and Instagram).
- **55 numbered tells** with a scan script (`scan_tells.sh`) that greps a project and
  prints leads grouped by tell.
- **Real pixels.** `design_shots.dart` renders actual screens headlessly with
  `flutter test`: real fonts, real shadows, simulated notch and home indicator, light /
  dark / 1.3x text / keyboard-open variants, and layout overflow errors written next to
  each PNG. No simulator needed. Before/after pairs for every redesign.
- **Durable decisions.** `MOBILE-DESIGN.md` at the project root records the reads, dials,
  Nav Read, and tokens so later sessions stay consistent; `design-baseline.json` tracks
  scores and findings across runs.

```
skills/
  _shared/
    references/
      tells.md              the AI-UI tell catalog (append-only numbering)
      review-rubric.md      passes, Trunk Test, finding format, scoring math, baseline
      redesign-protocol.md  audit, never-change list, levers, fix loop, risk governor
      theming.md            ColorScheme roles, seed + variant, ThemeExtension, tokens, theme file
      skeletons.md          Pressable, skeleton loading, state cycle, keyboard-safe form, large titles
      navigation.md         Nav Read, container decision tree, go_router / Navigator, back behavior
      platform-chrome.md    tab bars, sliver headers, glass bar buttons (iOS 26/27, Material 3)
      body-patterns.md      content with character: avatars, chat rows, bubbles, profile, media, hero
      screenshots.md        the headless screenshot harness and its limits
      versions.md           version-sensitive APIs (the analyzer wins)
      mobile-design-template.md
    blocks/                 settings, feed, empty-state, auth-form, onboarding, paywall
    scripts/scan_tells.sh   mechanical tell scan
    assets/design_shots.dart  screenshot harness (copied into the app's test/ folder)
  flutter-mobile-app-ui-design/  flutter-nav-plan/  flutter-design-system/
  flutter-design-review/  flutter-redesign-screen/  flutter-redesign-app/
```

All Dart code in the references and blocks compiles against Flutter 3.47 (checked with
`flutter analyze`).

## Install

### For all your projects (personal skills)

```bash
mkdir -p ~/.claude/skills
cp -R skills/* ~/.claude/skills/
```

This copies the six skills and `_shared/` side by side; every skill reads its references
from `../_shared/`, so always install them together.

### For one project

```bash
mkdir -p /path/to/flutter_app/.claude/skills
cp -R skills/* /path/to/flutter_app/.claude/skills/
```

### As a Claude Code plugin

The repo includes `.claude-plugin/plugin.json` and `marketplace.json`, so once it is on
GitHub it installs with:

```bash
claude plugin marketplace add juzuli/flutter-mobile-app-ui-design
claude plugin install flutter-mobile-app-ui-design
```

## Requirements

- Flutter SDK on the PATH (for `flutter analyze` and the screenshot harness).
- `bash`, `grep`, `perl` (present on macOS and Linux) for the scan script.

## License

MIT. See [LICENSE](./LICENSE).
