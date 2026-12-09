# Screenshots: seeing the screen

Design work on Flutter is judged on rendered pixels, not on code read top to bottom.
This suite renders screens headlessly with `assets/design_shots.dart`: real widgets,
real theme, real fonts, a simulated phone (size, notch, home indicator), in light, dark,
large-text, and keyboard variants. No simulator, emulator, or device needed.

## Contents
- [Set up (once per project)](#set-up-once-per-project)
- [Write a shot test per screen](#write-a-shot-test-per-screen)
- [Run before and after](#run-before-and-after)
- [Read the results](#read-the-results)
- [What the harness cannot show](#what-the-harness-cannot-show)
- [Live device (optional)](#live-device-optional)
- [Troubleshooting](#troubleshooting)

## Set up (once per project)

```bash
mkdir -p test/design_shots
cp <suite>/skills/_shared/assets/design_shots.dart test/design_shots/design_shots.dart
```

Requirements: `flutter_test` in `dev_dependencies` (every `flutter create` project has
it). Nothing else.

**Clean up when the work is done.** The harness is scaffolding, not part of the app.
At close-out, move the PNGs the user should look at to
`design-review/<screen>/before/` and `design-review/<screen>/after/` at the project
root (skip `*.errors.txt` files that were fixed), then delete `test/design_shots/`
entirely. Keep it only if the user asked to. The reply says in one line where the
pictures are and that the harness was removed (any later redesign copies it in again).

**Report-only work (reviews)** never adds test files to the user's project: copy the
project to a temporary folder (`cp -R`, skipping `build/` and `.dart_tool/`), set the
harness up there, render, copy out only the PNGs the report cites, and delete the copy.

## Write a shot test per screen

One file per screen or flow: `test/design_shots/<screen>_shot_test.dart`.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';
import 'package:my_app/screens/add_plant_screen.dart';
import 'package:my_app/theme/app_theme.dart';

import 'design_shots.dart';

void main() {
  // A screen on its own, with the app's real themes.
  designShot(
    'add-plant',
    build: () => shotApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const AddPlantScreen(),
    ),
    devices: const [ShotDevice.iphone, ShotDevice.small],
    variants: const [ShotVariant.light, ShotVariant.dark, ShotVariant.keyboard],
    interact: (tester) async => tester.tap(find.byType(TextField).first),
  );

  // A tab inside the real app shell (keeps the app's own MaterialApp, theme, providers),
  // on both platforms so the tab bar and top bar get judged too (tell 54).
  designShot(
    'settings-in-shell',
    build: () => const MyApp(),
    devices: const [ShotDevice.iphone, ShotDevice.android],
    interact: (tester) async => tester.tap(find.text('Settings')),
  );

  // Scrolled: what slides under the status bar and the bars?
  designShot(
    'settings-scrolled',
    build: () => const MyApp(),
    devices: const [ShotDevice.iphone, ShotDevice.android],
    variants: const [ShotVariant.light, ShotVariant.dark],
    interact: (tester) async {
      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    },
  );
}
```

**Shot budget.** Every PNG costs render time and a look. A one-screen redesign needs
about 8 per phase, not every device x variant:

| Shot | iPhone | Android | Why |
|---|---|---|---|
| in shell, light | yes | yes | the screen as users meet it, with both bars |
| scrolled, light | yes | yes | collapsing titles, what slides under the bars |
| in shell, dark | yes | - | dark parity (add Android only if it differs) |
| large text (1.3x) | yes | - | wrapping and clipping |
| small phone, light | only for rows of text, forms, horizontal layouts | | overflow |
| keyboard | only for screens with text input | | covered buttons |
| one interaction state | only when the redesign changed it (a dialog, a sheet) | | |

Use the same set BEFORE and AFTER so every after shot has its pair. A whole-app run uses
this set per tab root and the light pair only for pushed screens.

Guidance:
- **Use the app's real theme.** If the theme is inline in `main.dart`'s `MaterialApp`,
  shoot the app root (`const MyApp()`) and navigate with `interact`, or extract the
  theme first. A screen wrapped in a bare `MaterialApp()` photographs Flutter's defaults,
  not the app.
- **Fake the data, not the UI.** If the screen needs providers, a repository, or a
  `Bloc`, wrap it in `build` with test doubles that return realistic data (realistic
  names and counts, some long strings, one empty optional field). Shoot important
  states separately: loaded, empty, error, loading.
- **Keep the BEFORE test file unchanged for AFTER**, except where a constructor or
  provider legitimately changed; then change only that wiring.
- Pass `devices:` and `variants:` explicitly to stay inside the shot budget; the
  defaults (iPhone x light, dark, large text) are a starting point, not a requirement.
  Add `ShotVariant.keyboard` for any screen with text input and focus a field in
  `interact` so the layout reacts.
- `interact` can tap, scroll (`tester.drag(find.byType(ListView), Offset(0, -400))`),
  enter text (`tester.enterText`), or open a sheet. Shoot a scrolled state when the
  important part of the screen is below the fold.

## Run before and after

```bash
flutter test test/design_shots --dart-define=SHOT_PHASE=before   # before any change
flutter test test/design_shots --dart-define=SHOT_PHASE=after    # after the redesign
```

Output: `test/design_shots/shots/<phase>/<name>-<device>-<variant>.png`, plus
`<same>.errors.txt` whenever Flutter reported a layout error (overflow, unbounded
constraints) while rendering that shot. The test passes either way; the error file is
the signal. Run only one screen with
`flutter test test/design_shots/<screen>_shot_test.dart --dart-define=...`.

## Read the results

Open the PNGs (the Read tool displays images) and judge them like a designer, in this
order: the first-impression narration and Trunk Test (review-rubric.md), hierarchy,
spacing rhythm, alignment, contrast, dark mode parity, what happens at 1.3x text, what
the keyboard covers, what sits under the notch or home indicator. Every `*.errors.txt`
is a high-impact finding (tell 31) until fixed.

When presenting results to the user, show before/after pairs and say which findings
each visible change closed.

## What the harness cannot show

Say these out loud in reports instead of guessing:
- **Emoji** render in color everywhere Material text styles reach, including whole-app
  shots (`const MyApp()`): the harness adds the Apple or Noto emoji font to every Theme
  in the tree before each capture. Text styled only by `CupertinoTheme` (Cupertino nav
  bar titles, `CupertinoListTile`) and hosts with neither emoji font still show boxes:
  a harness artifact, not an app bug. Before showing shots to the user, look for
  striped boxes; if any appear, say why in one line next to the shot.
- **iOS fonts** - on a Mac, iOS-platform shots use the real SF Pro from
  `/System/Library/Fonts`; elsewhere Roboto stands in (`shotIosFont` says which). SF is
  loaded as a variable font, so weights below 600 all render Regular and 600+ render
  Bold: a Medium label looks slightly lighter than on a device.
- **Network images** do not load (HTTP is stubbed in tests); asset images do.
- **google_fonts runtime fetching** does not work; bundled font assets do.
- **Platform views** (maps, web views, video) render blank.
- **Real keyboard, scrolling physics, haptics, and animation feel** need a device.

## Live device (optional)

When the user wants to see it running, or the review needs scrolling/keyboard/haptic
truth: `flutter run` on an iOS simulator or Android emulator, and take screenshots
there (the iOS Simulator tooling, `xcrun simctl io booted screenshot <file>.png`, or
`adb exec-out screencap -p > <file>.png`). Use the same names as the harness output so
before/after pairs line up.

## Troubleshooting

- **All text is boxes** - the harness could not find the Flutter SDK's `material_fonts`
  folder. Run `flutter precache` once, or set `FLUTTER_ROOT`.
- **Test times out** - something animates forever and pumps never end (a spinner is
  fine; a `Future` that never completes is not). Lower `settle`, or fake the data source
  so it resolves.
- **"No MediaQuery/Material ancestor"** - the widget was shot without an app around it;
  use `shotApp(...)` or the app root.
- **Missing provider** - wrap the screen in its providers inside `build`.
- **Images missing** - they are network images; acceptable, or swap to an asset in the
  shot's fake data.
