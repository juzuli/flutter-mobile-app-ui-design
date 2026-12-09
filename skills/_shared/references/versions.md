# Version-sensitive facts (dated)

Everything in this suite that depends on a Flutter or package version lives here, with
the version it applies from. **The project's analyzer is the final authority:** run
`flutter --version` during the stack sniff, and when `flutter analyze` disagrees with
this file, the analyzer wins and this file is out of date.

Last checked: 2026-12-08 against Flutter 3.47.3 (Dart 3.13): every API named here exists in
that SDK. The "Since" column is approximate (from release notes, not re-verified); use
it to recognize old code, and trust the analyzer for the project's actual version.

## Material 3 and theming

| Fact | Since (approx.) |
|---|---|
| Material 3 is the default (`useMaterial3: true`); M2 needs an explicit opt-out | 3.16 |
| `ColorScheme.surfaceContainerLowest/Low/surfaceContainer/High/Highest`, `surfaceBright`, `surfaceDim` | 3.22 |
| `ColorScheme.background`, `onBackground`, `surfaceVariant` deprecated (use `surface`, `onSurface`, `surfaceContainerHighest`) | 3.22 |
| `ColorScheme.fromSeed(dynamicSchemeVariant:)` with `tonalSpot`, `fidelity`, `content`, `neutral`, `monochrome`, `vibrant`, `expressive`, `rainbow`, `fruitSalad` | 3.22-3.24 |
| `MaterialStateProperty`/`MaterialState` renamed `WidgetStateProperty`/`WidgetState` | 3.22 |
| `Color.withOpacity` deprecated; use `withValues(alpha:)` | 3.27 |
| `ThemeData.cardTheme` takes `CardThemeData`; `dialogTheme` takes `DialogThemeData`; `tabBarTheme` takes `TabBarThemeData` | 3.27-3.29 |
| `Switch.activeColor` deprecated; use `activeThumbColor` (and `activeTrackColor`) | 3.31 |
| `CupertinoPageTransitionsBuilder` is not exported by `material.dart`; import it from `package:flutter/cupertino.dart` | by 3.47 |

## Navigation and back

| Fact | Since (approx.) |
|---|---|
| `WillPopScope` deprecated; use `PopScope` | 3.12 |
| `PopScope.onPopInvoked` replaced by `onPopInvokedWithResult` | 3.24 |
| `PredictiveBackPageTransitionsBuilder` for Android predictive back | 3.22 (Android 14+ devices; manifest flag `android:enableOnBackInvokedCallback="true"`) |
| Android 15 (targetSdk 35) enforces edge-to-edge: content draws behind system bars | Android 15 |
| go_router `StatefulShellRoute.indexedStack` for tabs with preserved stacks | go_router 7+ (current: 16.x) |

## Text and media query

| Fact | Since (approx.) |
|---|---|
| `textScaleFactor` deprecated; use `TextScaler` / `MediaQuery.textScalerOf` | 3.16 |
| `MediaQuery.withClampedTextScaling` for bounding scale on a subtree | 3.16 |
| `MediaQuery.sizeOf`, `paddingOf`, `viewInsetsOf`, `disableAnimationsOf` (fine-grained rebuilds) | 3.10 |

## Widgets worth knowing

| Widget / API | Notes |
|---|---|
| `NavigationBar`, `NavigationRail`, `NavigationDrawer` | M3 navigation; `BottomNavigationBar` is M2 |
| `FilledButton`, `FilledButton.tonal` | M3 primary / secondary actions |
| `SliverAppBar.medium` / `.large` | M3 collapsing large titles |
| `SearchAnchor`, `SearchBar` | M3 search |
| `SegmentedButton` | 2-5 options, M3 |
| `Badge` | counts and dots on icons |
| `Switch.adaptive`, `SwitchListTile.adaptive`, `Checkbox.adaptive`, `Slider.adaptive`, `CircularProgressIndicator.adaptive`, `RefreshIndicator.adaptive` | Cupertino look on iOS/macOS |
| `showAdaptiveDialog` + `AlertDialog.adaptive` | Cupertino dialog on iOS |
| `CupertinoListSection.insetGrouped`, `CupertinoListTile` | iOS settings style |
| `CupertinoSheetRoute` / `showCupertinoSheet` | iOS-style stacked sheet (recent; check the analyzer) |
| `CupertinoSliverNavigationBar` | iOS large title; its scrolled background is a hard-edged band, so the chrome's `LargeTitleHeader` replaces it (platform-chrome.md) |
| `BackdropGroup` + `BackdropFilter.grouped` | 3.29+: several blurs share one read of the backdrop (the scroll-edge fade); on an older SDK use plain `BackdropFilter` |
| `Icons.adaptive.*` (`arrow_back`, `share`, `more`) | platform-correct glyphs |
| `SliverList.builder` / `.separated` | sliver lists without delegates |
| Widget previews (`@Preview`) | experimental, 3.35+; optional complement to the shot harness |

## Packages

| Package | Notes |
|---|---|
| `google_fonts` | Runtime fetching by default; bundle fonts as assets for offline first launch and for screenshots (`GoogleFonts.config.allowRuntimeFetching = false`) |
| `flutter_animate` | Fine for deliberate motion; its chainable entrance effects are the usual source of tell 49 |
| `shimmer` | Not needed; `SkeletonPulse` in skeletons.md covers loading placeholders |
