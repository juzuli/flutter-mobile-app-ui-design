// design_shots.dart - headless before/after screenshots for Flutter design work.
//
// Part of the flutter-mobile-app-ui-design skill suite. Copy this file to
// `test/design_shots/design_shots.dart` in the app being designed, then write one
// `test/design_shots/<screen>_shot_test.dart` per screen (see screenshots.md).
//
// Run:   flutter test test/design_shots --dart-define=SHOT_PHASE=before
// Output: test/design_shots/shots/<phase>/<name>-<device>-<variant>.png
//
// What it does that a plain golden test does not:
//  * loads real fonts (Roboto + Material Icons from the Flutter SDK, plus every font in
//    the app's FontManifest), so text renders as text instead of test boxes. iOS system
//    font families use SF Pro from macOS (/System/Library/Fonts/SFNS.ttf) when the host
//    has it, else Roboto as a stand-in. SF is a variable font: weights below 600 all
//    render as Regular, 600 and up as Bold.
//  * color emoji (Apple Color Emoji on macOS, else an Android Studio Noto copy).
//    `flutter test` has no system font fallback, so the harness adds the emoji font as
//    a fallback to every Material Theme in the tree, including the one inside the app's
//    own MaterialApp when a test pumps the whole app (`const MyApp()`). The app keeps
//    its state; the patch is re-applied right before each capture.
//  * simulates a real phone: logical size, pixel ratio, notch/home-indicator insets,
//    target platform - so SafeArea mistakes and magic paddings show up in the picture.
//  * renders light, dark, and large-text variants of the same screen.
//  * always writes the PNG (no --update-goldens needed) and never fails on a diff:
//    these are pictures for a human/agent to look at, not regression goldens.
//
// Known limits: emoji in text styled only by CupertinoTheme (Cupertino nav bar titles,
// CupertinoListTile) render as boxes, network images do not load
// (HTTP is stubbed), google_fonts runtime fetching does not work
// (bundle the font as an asset or accept the fallback), and platform views (maps,
// webviews) render blank. None of these are bugs in the app - say so in reports.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Folder name under shots/ - pass with --dart-define=SHOT_PHASE=before|after|...
const String shotPhase = String.fromEnvironment('SHOT_PHASE', defaultValue: 'current');

/// A simulated device. Sizes are logical pixels; insets mimic the notch and the
/// home indicator / gesture bar so SafeArea bugs are visible.
class ShotDevice {
  const ShotDevice({
    required this.name,
    required this.size,
    required this.safeArea,
    required this.platform,
    this.pixelRatio = 2.0,
  });

  final String name;
  final Size size;
  final EdgeInsets safeArea;
  final TargetPlatform platform;
  final double pixelRatio;

  /// iPhone 15/16-class phone (393x852, Dynamic Island, home indicator).
  static const iphone = ShotDevice(
    name: 'iphone',
    size: Size(393, 852),
    safeArea: EdgeInsets.only(top: 59, bottom: 34),
    platform: TargetPlatform.iOS,
  );

  /// Pixel-class Android phone with gesture navigation (edge-to-edge).
  static const android = ShotDevice(
    name: 'android',
    size: Size(412, 915),
    safeArea: EdgeInsets.only(top: 32, bottom: 24),
    platform: TargetPlatform.android,
  );

  /// Small phone (iPhone SE size) - catches fixed widths and overflow.
  static const small = ShotDevice(
    name: 'small',
    size: Size(320, 568),
    safeArea: EdgeInsets.only(top: 20),
    platform: TargetPlatform.iOS,
  );
}

/// Appearance variant rendered for each device.
class ShotVariant {
  const ShotVariant(
    this.name, {
    this.brightness = Brightness.light,
    this.textScale = 1.0,
    this.keyboardHeight = 0,
  });

  final String name;
  final Brightness brightness;
  final double textScale;

  /// Logical height of a simulated on-screen keyboard. The app receives it as
  /// viewInsets.bottom (exactly like a real keyboard) and a gray block is painted where
  /// the keyboard would be, so a submit button hidden behind it is visible in the shot.
  final double keyboardHeight;

  static const light = ShotVariant('light');
  static const dark = ShotVariant('dark', brightness: Brightness.dark);
  static const largeText = ShotVariant('large-text', textScale: 1.3);

  /// For form screens: focus a field in `interact` so the layout reacts as it would.
  static const keyboard = ShotVariant('keyboard', keyboardHeight: 336);

  static const all = [light, dark, largeText];
}

/// Wraps a bare screen in a MaterialApp so it can be shot on its own.
/// Pass the app's real themes; without them you are photographing Flutter's defaults.
Widget shotApp({required Widget home, ThemeData? theme, ThemeData? darkTheme}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: shotTheme(theme ?? ThemeData()),
    darkTheme: shotTheme(darkTheme ?? ThemeData(brightness: Brightness.dark)),
    themeMode: ThemeMode.system,
    home: home,
  );
}

/// Adds the color-emoji fallback font to [theme]'s text themes. The harness applies it
/// to every Theme it finds before a capture, so tests rarely need to call it.
ThemeData shotTheme(ThemeData theme) {
  if (_emojiFamilies.isEmpty) return theme;
  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamilyFallback: _emojiFamilies),
    primaryTextTheme: theme.primaryTextTheme.apply(fontFamilyFallback: _emojiFamilies),
  );
}

/// Registers one screenshot test per device x variant.
///
/// [build] returns the widget to pump: usually `shotApp(home: MyScreen(), theme: ...)`,
/// or the app's own root widget (e.g. `const MyApp()`) when the screen needs the app's
/// providers or theme wiring. Wrap in providers / fake repositories here as needed.
///
/// [interact] runs after the first frames: tap a tab, open a sheet, enter text, scroll.
/// [settle] is how much fake time to let pass so futures and entrance animations finish
/// (an infinite spinner never "settles", so this is a fixed budget, not pumpAndSettle).
void designShot(
  String name, {
  required Widget Function() build,
  Future<void> Function(WidgetTester tester)? interact,
  List<ShotDevice> devices = const [ShotDevice.iphone],
  List<ShotVariant> variants = ShotVariant.all,
  Duration settle = const Duration(seconds: 2),
}) {
  setUpAll(loadShotFonts);

  for (final device in devices) {
    for (final variant in variants) {
      testWidgets('design shot $name/${device.name}/${variant.name}', (tester) async {
        final previousAutoUpdate = autoUpdateGoldenFiles;
        autoUpdateGoldenFiles = true; // always write the picture, never fail on a diff
        // flutter_test replaces shadows with solid black blocks by default; real
        // shadows are part of what we are judging, so render them.
        final previousDisableShadows = debugDisableShadows;
        debugDisableShadows = false;
        WidgetsApp.debugAllowBannerOverride = false;
        debugDefaultTargetPlatformOverride = device.platform;

        final ratio = device.pixelRatio;
        tester.view.physicalSize = device.size * ratio;
        tester.view.devicePixelRatio = ratio;
        final insets = FakeViewPadding(
          top: device.safeArea.top * ratio,
          bottom: device.safeArea.bottom * ratio,
        );
        tester.view.padding = insets;
        tester.view.viewPadding = insets;
        if (variant.keyboardHeight > 0) {
          tester.view.viewInsets = FakeViewPadding(bottom: variant.keyboardHeight * ratio);
          // A keyboard covers the home indicator; the bottom safe area becomes 0.
          tester.view.padding = FakeViewPadding(top: device.safeArea.top * ratio);
        }
        tester.platformDispatcher.textScaleFactorTestValue = variant.textScale;
        tester.platformDispatcher.platformBrightnessTestValue = variant.brightness;

        // Layout errors (overflow stripes, unbounded constraints) are design findings,
        // not harness failures: collect them, keep shooting, write them next to the PNG.
        final shotId = '$name-${device.name}-${variant.name}';
        final errors = <String>[];
        final originalOnError = FlutterError.onError;
        FlutterError.onError = (details) => errors.add(_summarize(details));

        try {
          Widget root = build();
          if (variant.keyboardHeight > 0) {
            root = Directionality(
              textDirection: TextDirection.ltr,
              child: Stack(
                children: [
                  Positioned.fill(child: root),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: variant.keyboardHeight,
                    child: const IgnorePointer(
                      child: ColoredBox(
                        color: Color(0xFFD1D4DA),
                        child: Center(
                          child: Text(
                            'keyboard',
                            style: TextStyle(fontFamily: 'Roboto', fontSize: 14, color: Color(0xFF5F6368)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          await tester.pumpWidget(RepaintBoundary(key: _shotKey, child: root));
          await _patchThemes(tester);
          await _precacheImages(tester);
          await _advance(tester, const Duration(milliseconds: 500));
          if (interact != null) {
            await interact(tester);
          }
          await _advance(tester, settle);
          await _precacheImages(tester);
          await _patchThemes(tester); // a theme change during interact undoes the patch
          await tester.pump();

          await expectLater(
            find.byKey(_shotKey),
            matchesGoldenFile('shots/$shotPhase/$shotId.png'),
          );
        } finally {
          FlutterError.onError = originalOnError;
          _writeErrorReport(shotId, errors);
          debugDisableShadows = previousDisableShadows;
          autoUpdateGoldenFiles = previousAutoUpdate;
          WidgetsApp.debugAllowBannerOverride = true;
          debugDefaultTargetPlatformOverride = null;
          tester.view.reset();
          tester.platformDispatcher.clearAllTestValues();
        }
      });
    }
  }
}

final _shotKey = UniqueKey();

/// Gives every Material Theme in the tree the emoji fallback, including the Theme the
/// app's own MaterialApp builds, without rebuilding the app or losing its state. If the
/// app later rebuilds that Theme (a theme-mode switch), the original comes back, which
/// is why designShot calls this again right before the capture.
Future<void> _patchThemes(WidgetTester tester) async {
  if (_emojiFamilies.isEmpty) return;
  final owner = tester.binding.buildOwner!;
  final root = tester.binding.rootElement!; // rebuilds reach dependents anywhere
  var patched = false;
  for (final element in find.byType(Theme, skipOffstage: false).evaluate().toList()) {
    if (!element.mounted) continue;
    final theme = element.widget as Theme;
    final fallback = theme.data.textTheme.bodyMedium?.fontFamilyFallback;
    if (fallback != null && fallback.contains(_emojiFamilies.first)) continue;
    owner.buildScope(root, () {
      element.update(Theme(key: theme.key, data: shotTheme(theme.data), child: theme.child));
    });
    patched = true;
  }
  // Material and ListTile animate text-style changes (TextStyle.lerp swaps the font
  // list halfway), so let those animations finish before anyone captures.
  if (patched) await _advance(tester, const Duration(milliseconds: 400));
}

String _summarize(FlutterErrorDetails details) {
  final message = details.exceptionAsString().split('\n').first.trim();
  final full = details.toString();
  final location = RegExp(r'file://[^\s]+?:\d+:\d+').firstMatch(full)?.group(0);
  final where = location == null ? '' : '  (at ${location.split('/lib/').last})';
  return '$message$where';
}

void _writeErrorReport(String shotId, List<String> errors) {
  final comparator = goldenFileComparator;
  if (comparator is! LocalFileComparator) return;
  final file = File.fromUri(comparator.basedir.resolve('shots/$shotPhase/$shotId.errors.txt'));
  if (errors.isEmpty) {
    if (file.existsSync()) file.deleteSync();
    return;
  }
  final unique = errors.toSet().toList();
  file.parent.createSync(recursive: true);
  file.writeAsStringSync('${unique.join('\n')}\n');
  // ignore: avoid_print
  print('LAYOUT ERRORS in $shotId:\n  ${unique.join('\n  ')}');
}

Future<void> _advance(WidgetTester tester, Duration total) async {
  const step = Duration(milliseconds: 100);
  var elapsed = Duration.zero;
  while (elapsed < total) {
    await tester.pump(step);
    elapsed += step;
  }
}

Future<void> _precacheImages(WidgetTester tester) async {
  // Images decode asynchronously, which a widget test only allows inside runAsync, so
  // find every image on screen and decode it here: Image widgets, and images painted as
  // decorations (CircleAvatar.backgroundImage, BoxDecoration.image, Ink.image).
  final found = <(ImageProvider, Element)>[];
  void add(ImageProvider? image, Element element) {
    if (image != null) found.add((image, element));
  }

  ImageProvider? decorated(Decoration? decoration) => switch (decoration) {
        BoxDecoration(:final image?) => image.image,
        ShapeDecoration(:final image?) => image.image,
        _ => null,
      };
  for (final element in find.byWidgetPredicate((_) => true, skipOffstage: false).evaluate()) {
    switch (element.widget) {
      case Image(:final image):
        add(image, element);
      case CircleAvatar(:final backgroundImage, :final foregroundImage):
        add(backgroundImage, element);
        add(foregroundImage, element);
      case DecoratedBox(:final decoration):
        add(decorated(decoration), element);
      case Ink(:final decoration):
        add(decorated(decoration), element);
    }
  }
  if (found.isEmpty) return;
  await tester.runAsync(() async {
    for (final (image, element) in found) {
      try {
        await precacheImage(image, element);
      } catch (_) {
        // Network images fail in tests; the screen's errorBuilder (if any) shows instead.
      }
    }
  });
}

bool _fontsLoaded = false;
List<String> _emojiFamilies = const [];

/// Which font iOS shots use on this host ('SF Pro' or 'Roboto'), for reports.
String shotIosFont = 'Roboto';

/// Loads real fonts so text is legible in screenshots. Safe to call repeatedly.
Future<void> loadShotFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;

  // 1. Roboto + Material Icons from the Flutter SDK cache.
  final sdkFonts = _sdkMaterialFontsDir();
  final roboto = sdkFonts == null
      ? <File>[]
      : sdkFonts
          .listSync()
          .whereType<File>()
          .where((f) => f.uri.pathSegments.last.startsWith('Roboto-') && f.path.endsWith('.ttf'))
          .toList();
  await _loadFamily('Roboto', roboto);
  if (sdkFonts != null) {
    final icons = File('${sdkFonts.path}/MaterialIcons-Regular.otf');
    if (icons.existsSync()) await _loadFamily('MaterialIcons', [icons]);
  }

  // 2. iOS system families (iOS Typography and Cupertino widgets use these names):
  //    SF Pro from macOS when available, otherwise Roboto so iOS shots still show text.
  final sf = File('/System/Library/Fonts/SFNS.ttf');
  final iosFiles = sf.existsSync() ? [sf] : roboto;
  shotIosFont = sf.existsSync() ? 'SF Pro' : 'Roboto';
  const iosFamilies = [
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
    '.SF UI Text',
    '.SF UI Display',
    '.SF Pro Text',
    '.SF Pro Display',
  ];
  for (final family in iosFamilies) {
    await _loadFamily(family, iosFiles);
  }

  // 3. Color emoji, used through fontFamilyFallback (see shotTheme).
  const emojiCandidates = [
    '/System/Library/Fonts/Apple Color Emoji.ttc',
    '/Applications/Android Studio.app/Contents/plugins/design-tools/resources/layoutlib/data/fonts/NotoColorEmoji.ttf',
  ];
  for (final path in emojiCandidates) {
    final file = File(path);
    if (file.existsSync()) {
      await _loadFamily('ShotColorEmoji', [file]);
      _emojiFamilies = const ['ShotColorEmoji'];
      break;
    }
  }

  // 4. Every font the app bundles (pubspec fonts, cupertino_icons, icon packages, ...).
  try {
    final manifest = json.decode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final family = entry['family'] as String;
      final loader = FontLoader(family);
      for (final font in (entry['fonts'] as List).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
      // Packages register as 'packages/<pkg>/<Family>'; also expose the bare name so
      // widgets that reference the family without the package prefix still resolve.
      if (family.startsWith('packages/')) {
        final bare = family.split('/').last;
        final alias = FontLoader(bare);
        for (final font in (entry['fonts'] as List).cast<Map<String, dynamic>>()) {
          alias.addFont(rootBundle.load(font['asset'] as String));
        }
        await alias.load();
      }
    }
  } catch (_) {
    // No FontManifest (app bundles no fonts) - SDK fonts above are enough.
  }
}

Future<void> _loadFamily(String family, List<File> files) async {
  if (files.isEmpty) return;
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(_bytes(file));
  }
  await loader.load();
}

Future<ByteData> _bytes(File file) async {
  final data = await file.readAsBytes();
  return ByteData.view(Uint8List.fromList(data).buffer);
}

Directory? _sdkMaterialFontsDir() {
  final candidates = <String>[
    if (Platform.environment['FLUTTER_ROOT'] != null) Platform.environment['FLUTTER_ROOT']!,
  ];
  // flutter_tester lives at <root>/bin/cache/artifacts/engine/<platform>/flutter_tester
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    candidates.add(dir.path);
    dir = dir.parent;
  }
  for (final root in candidates) {
    final fonts = Directory('$root/bin/cache/artifacts/material_fonts');
    if (fonts.existsSync()) return fonts;
  }
  return null;
}
