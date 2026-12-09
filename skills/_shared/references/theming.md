# Theming & Tokens (Flutter)

How a Flutter app's visual identity is encoded so screens cannot drift: Material 3
`ColorScheme` + `TextTheme` roles, component themes set once, app-specific roles in a
`ThemeExtension`, and const tokens for spacing, radius, and motion. Used by
`flutter-design-system` (writes these files), `flutter-mobile-app-ui-design` (consumes them), and the
redesign skills (migrate inline values onto them).

The code blocks marked `// file:` are a working reference implementation (compiled
against Flutter 3.47). Adapt names to the project; keep the structure.

## Contents
- [The three layers](#the-three-layers)
- [Choosing the seed and scheme variant](#choosing-the-seed-and-scheme-variant)
- [Color roles: what goes where](#color-roles-what-goes-where)
- [Custom semantic colors (ThemeExtension)](#custom-semantic-colors-themeextension)
- [Typography](#typography)
- [Spacing, radius, motion tokens](#spacing-radius-motion-tokens)
- [Surfaces and elevation](#surfaces-and-elevation)
- [The theme file](#the-theme-file)
- [Reading tokens in widgets](#reading-tokens-in-widgets)
- [Migrating inline values onto roles](#migrating-inline-values-onto-roles)
- [SAFE / RISK proposals](#safe--risk-proposals)

## The three layers

1. **Roles** - `ColorScheme` (generated from one seed) and `TextTheme`. Widgets ask for
   *roles* (`colorScheme.onSurfaceVariant`, `textTheme.titleMedium`), never for values.
2. **Component themes** - `filledButtonTheme`, `inputDecorationTheme`, `cardTheme`,
   `listTileTheme`, `navigationBarTheme`... set once in `ThemeData`, so a plain
   `FilledButton(...)` already looks right on every screen.
3. **App tokens** - things Material has no role for: success/warning colors (a
   `ThemeExtension`, because they differ between light and dark), and spacing, radius,
   and motion scales (plain `const` classes, because they do not change with the theme
   and `const` keeps widgets `const`).

Use a `ThemeExtension` for a token only when its value changes with brightness, brand
variant, or density. Spacing is the same in dark mode; making it a theme extension adds
lookups and lerp code and buys nothing.

Files: `lib/theme/tokens.dart`, `lib/theme/app_colors.dart`, `lib/theme/app_theme.dart`.
The scan script exempts `lib/theme/` from the inline-color and font-size checks, so raw
values live there and nowhere else.

## Choosing the seed and scheme variant

The seed comes from the brand. With no brand, derive it from the app kind and the App
Read, and avoid the template defaults (`Colors.deepPurple`, indigo, M3 baseline
`#6750A4`) (tell 2). Some starting points, not rules:

| App kind | Seed direction |
|---|---|
| Health, wellness, plants, outdoors | greens and teals with some gray in them |
| Finance, trust, B2B | deep blue, blue-green, or near-neutral |
| Food, social, energy | warm reds, oranges, corals |
| Productivity, tools | neutral or slate with one clear accent |
| Kids, playful brands | saturated primaries, `vibrant` or `expressive` variant |

`ColorScheme.fromSeed` takes a `dynamicSchemeVariant`, and it matters more than the seed:

- `tonalSpot` (default) - soft, low-chroma roles. Pleasant, but it is why so many
  Material 3 apps look alike, and **`primary` is not your brand color** - it is a tone
  of it.
- `fidelity` / `content` - keep the seed's chroma; `primary` stays recognizably the
  brand. Use when the brand color must read as itself.
- `neutral` / `monochrome` - calm, tool-like, very low color. High-density pro tools.
- `vibrant` / `expressive` - louder, more hue shift. Playful brands, kids, games.

Pick by `DESIGN_EXPRESSION`: 1-3 `tonalSpot` or `neutral`; 4-5 `tonalSpot` or
`fidelity`; 6-7 `fidelity` (or `vibrant` for a playful app), so the brand reads as
itself and the tonal containers carry real color; 8-10 `fidelity`, `vibrant`, or
`expressive`. **When the user names a brand
color, default to `fidelity`** (or `content`): with `tonalSpot` the brand turns into a
pale tint and the app looks washed out next to its own logo. Use `tonalSpot` with a
brand color only when the brand is meant to stay quiet, and say so. If the exact brand hex must
appear (a logo-matched CTA), override `primary` after generation and re-check that
`onPrimary` still has 4.5:1 contrast.

## Color roles: what goes where

| Use | Role |
|---|---|
| Screen background | `surface` |
| Grouped list / settings background, subtle panels | `surfaceContainerLow` |
| Cards that need separation | `surfaceContainerLowest` cards on a `surfaceContainerLow` page, or `surfaceContainerLow` cards with an `outlineVariant` hairline on a `surface` page. `surfaceContainerLow` on `surface` alone is too faint to see in light mode |
| Sheets | `surfaceContainerLow` / `surfaceContainer` |
| Inputs (filled), chips, highest emphasis containers | `surfaceContainerHighest` |
| Primary text | `onSurface` |
| Secondary text, leading icons, captions | `onSurfaceVariant` |
| Dividers, hairlines | `outlineVariant` |
| Input borders, focus-neutral outlines | `outline` |
| Primary action, selected state, links | `primary` / `onPrimary` |
| Tonal (secondary) action, selected nav indicator | `secondaryContainer` / `onSecondaryContainer` |
| Highlighted object (a chosen plan, an active item) | `primaryContainer` / `onPrimaryContainer` |
| Accent for categories or charts (sparingly) | `tertiary` / `tertiaryContainer` |
| Destructive, errors | `error` / `onError` / `errorContainer` |
| Snackbars, tooltips | `inverseSurface` / `onInverseSurface` |

One accent: `primary`, used identically everywhere (Color Consistency Lock, 6.2). If a
screen needs a second color, it needs a reason (status, category, chart series).

**Brand presence check.** After a theme change, the brand should still be visible on
every key screen: primary actions, selected states, and at most one deliberate brand
surface (a header band, a hero card in `primaryContainer`). Compare the light shots with
the before shots; if the new theme reads paler and flatter than the old one, the variant
is too quiet or the cards do not separate - fix that before calling it done. The usual
causes, each visible in a light shot:
- The screen's main action is a tonal or outlined button. Alone on a screen, a tonal
  button reads as disabled; the main action is a `FilledButton` in `primary`.
- Text on a `primary` band uses a pale tint of the brand instead of `onPrimary`
  (contrast drops toward 4.5:1 and the band looks washed out).
- White cards on a near-white page held apart only by a hairline. Use the
  `surfaceContainerLowest`-on-`surfaceContainerLow` pairing from the table above.
- Filled gray inputs inside a white card: they look like disabled blocks. Inside cards
  use outlined inputs (`outline` border) or a fill that differs from the card by a step.

## Custom semantic colors (ThemeExtension)

Success and warning are not in `ColorScheme`. Generate them the same way Material
generates its roles - from a seed per role - so they harmonize with the scheme and get
correct light/dark tones and on-colors for free.

```dart
// file: lib/theme/app_colors.dart
import 'package:flutter/material.dart';

/// App-specific color roles Material has no slot for. Values differ between light
/// and dark, which is why these live in a ThemeExtension (unlike spacing tokens).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  /// Derives each role from its own seed so tones match the main scheme.
  factory AppColors.from(Brightness brightness) {
    final success = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2E7D32),
      brightness: brightness,
    );
    final warning = ColorScheme.fromSeed(
      seedColor: const Color(0xFFB26A00),
      brightness: brightness,
    );
    return AppColors(
      success: success.primary,
      onSuccess: success.onPrimary,
      successContainer: success.primaryContainer,
      onSuccessContainer: success.onPrimaryContainer,
      warning: warning.primary,
      onWarning: warning.onPrimary,
      warningContainer: warning.primaryContainer,
      onWarningContainer: warning.onPrimaryContainer,
    );
  }

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return AppColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer: Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer: Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
    );
  }
}
```

## Typography

- **System fonts are a respectable default.** Material 3 typography already resolves to
  Roboto on Android and SF Pro on iOS. A custom family must come from the brief; avoid the
  convergence picks (Poppins, Nunito, Montserrat, Quicksand) (tell 13). If one is
  justified, bundle it as an asset (runtime-fetched `google_fonts` breaks offline first
  launch and screenshots) and apply it once via `ThemeData(fontFamily:)` or
  `textTheme: GoogleFonts.<x>TextTheme(base.textTheme)`.
- **Roles, not sizes.** A screen uses at most: one `headline*`/`title*` role for its
  title (usually owned by the `AppBar`), `titleMedium` for section and row titles,
  `bodyLarge`/`bodyMedium` for content, `bodySmall`/`labelMedium` for metadata,
  `labelLarge` for buttons (set by the button themes). `display*` is for one hero number
  or word, rarely.
- **Adjust weight and color with `copyWith`, not size.** If a role is the wrong size
  everywhere, fix it in the theme's `textTheme`, once.
- **Numbers that change** (prices, timers, counts, streaks) use tabular figures:
  `style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])`.
- **Text scaling stays on.** Never set `TextScaler.noScaling` or override `MediaQuery`
  for the whole app (tell 50). For a piece of custom chrome that truly cannot grow (a
  segmented control label), wrap that subtree in
  `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: ...)`. Body text is
  never clamped.

## Spacing, radius, motion tokens

```dart
// file: lib/theme/tokens.dart
import 'package:flutter/animation.dart';

/// 4pt spacing scale. Screen horizontal padding is chosen once per app
/// (AppSpace.screen) and never varies per screen.
abstract final class AppSpace {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Horizontal screen padding: 16 for dense/utility apps, 20 for airy consumer apps.
  static const double screen = 16;
}

/// One radius scale, applied by role (Shape Consistency Lock).
abstract final class AppRadius {
  static const double sm = 8; // inputs, chips, small controls
  static const double md = 12; // cards, tiles, buttons
  static const double lg = 16; // sheets, dialogs, large media
  static const double full = 999; // pills, avatars - deliberate only
}

/// Motion tokens. Durations short; emphasized curves for things entering.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 120); // press feedback
  static const Duration medium = Duration(milliseconds: 220); // state changes
  static const Duration slow = Duration(milliseconds: 350); // larger layout changes
  static const Curve standard = Curves.easeInOutCubic;
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
}
```

## Surfaces and elevation

Material 3 separates layers mostly with **tone**, not shadow: a card on `surface` is
`surfaceContainerLow`; a sheet is `surfaceContainerLow`; a filled input is
`surfaceContainerHighest`. Shadows are for things that truly float above content (FAB,
menus, a dragged item) and come from `elevation` on Material widgets, which renders
correctly on both platforms. Define at most three levels: 0 (flat), 1 (lifted cards,
when tone alone is not enough), 3 (floating). Hand-written `BoxShadow` in screen files
is tell 5.

Group with whitespace and `Divider(color: outlineVariant)` before reaching for a card.
A card is a discrete, tappable, self-contained object (a product, a post, a plant), not
a container for a settings row.

## The theme file

```dart
// file: lib/theme/app_theme.dart
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'tokens.dart';

/// Brand seed - the one place the brand color is written down.
// EXAMPLE VALUE ONLY. Replace with the app's own brand color (from the user, or the
// color the app already uses for primary actions). Never copy this green into an app.
const Color brandSeed = Color(0xFF2F6B4F);

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: brandSeed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final text = base.textTheme;

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text.copyWith(
        // Example of a deliberate, app-wide type decision (made once, here):
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      // No fixed backgroundColor: Material 3 bars are `surface` at rest and shift to
      // `surfaceContainer` when content scrolls under them. The shift is the only
      // separation; no shadow.
      appBarTheme: AppBarTheme(
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      // On a `surface` page a `surfaceContainerLow` card alone is nearly invisible in
      // light mode; the hairline gives it an edge without a shadow.
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
        iconColor: scheme.onSurfaceVariant,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      // Height and shape only. Never a full-width minimumSize here
      // (Size.fromHeight): a FilledButton inside a Row (dialog actions) would get
      // infinite width and throw. Screens opt into full width where they want it.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: scheme.surfaceContainerLow,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      extensions: [AppColors.from(brightness)],
    );
  }
}
```

Wire it once:

```dart
// file: lib/theme/app_root_example.dart
import 'package:flutter/material.dart';

import 'app_theme.dart';

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system, // or a persisted user choice that is actually read
      home: home,
    );
  }
}
```

## Reading tokens in widgets

A small extension keeps call sites short, which is what stops people reaching for
`Colors.grey[600]`:

```dart
// file: lib/theme/context_ext.dart
import 'package:flutter/material.dart';

import 'app_colors.dart';

extension ThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}

// Usage:
//   Text(plant.species, style: context.text.bodyMedium?.copyWith(
//       color: context.colors.onSurfaceVariant))
//   Padding(padding: const EdgeInsets.all(AppSpace.lg), ...)
```

## Migrating inline values onto roles

Starting map for the redesign and design-system skills. Judge each site by what the
color is *for*, not by its value:

| Inline value (typical) | Usually means | Role |
|---|---|---|
| `Colors.grey[50-100]`, `Color(0xFFF5F5F5)` page bg | screen / grouped background | `surface` or `surfaceContainerLow` |
| `Colors.white` card or input fill | raised surface | `surfaceContainerLow` / `surfaceContainerHighest` |
| `Colors.black`, `Colors.black87`, `0xFF1F2937` text | primary text | `onSurface` |
| `Colors.grey[500-700]`, `Colors.black54` text | secondary text | `onSurfaceVariant` |
| `Colors.grey[200-300]` lines | dividers | `outlineVariant` |
| `Colors.grey` icons | leading/meta icons | `onSurfaceVariant` |
| brand hex on buttons, links, selection | accent | `primary` (+ `onPrimary`) |
| `brand.withOpacity(0.1)` tint behind content | highlighted container | `primaryContainer` / `secondaryContainer` |
| `Colors.red` | error/destructive | `error` |
| `Colors.green` "done" | success | `AppColors.success` |
| `Colors.orange`/`amber` "due soon" | warning | `AppColors.warning` |
| `Colors.white` on brand fill | on-color | `onPrimary` |

Font sizes map to the nearest text role by *job* (screen title → owned by the AppBar or
`headlineSmall`; row title → `titleMedium`; body → `bodyLarge`/`bodyMedium`; meta →
`bodySmall`/`labelMedium`). Radii snap to `AppRadius` by role. Shadows become tone or
`elevation`.

## SAFE / RISK proposals

When proposing an identity (flutter-design-system), offer two directions and let the
user pick:

- **SAFE** - fits the app kind's conventions; `tonalSpot` or `fidelity`; system font;
  radius 8/12/16. Low regret.
- **RISK** - one deliberate departure that gives the app a voice (a stronger variant, a
  characterful brand font, a sharper or rounder shape language, a signature element)
  while every hard floor still holds.

Describe each in three lines (seed + variant, type, shape) and name the one thing RISK
does that SAFE does not.
