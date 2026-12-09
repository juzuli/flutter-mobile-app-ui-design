# Flutter AI Tells (the canonical catalog)

The signatures of AI-generated Flutter UI: the patterns that make an app look like
every other generated app, plus the defects that usually travel with them. Each entry
is a binary ban with an override path, the correct alternative, and a mechanical check
where one exists. Shared by every skill in this suite: `flutter-mobile-app-ui-design` cites it while
building, `flutter-design-review` runs it as an audit, the redesign skills use it as the
findings vocabulary. Section references (6.2, 4.C, ...) point into
`../../flutter-mobile-app-ui-design/SKILL.md`.

Numbering is append-only: skills and reports cite tells by number, so never renumber.

## Contents
- [How to run the checks](#how-to-run-the-checks)
- [A. Visual (1-16, 55)](#a-visual)
- [B. Structural (17-31)](#b-structural)
- [C. Navigational (32-38, 54)](#c-navigational)
- [D. Copy (39-43)](#d-copy)
- [E. Motion & interaction (44-50)](#e-motion--interaction)
- [F. Behavioral & accessibility (51-53)](#f-behavioral--accessibility)
- [Growing this catalog](#growing-this-catalog)

## How to run the checks

```bash
bash <suite>/skills/_shared/scripts/scan_tells.sh <project_root>
```

The script greps `lib/` (generated `*.g.dart`/`*.freezed.dart` skipped; theme/token
files exempt from the color and type checks) and prints hits grouped by tell number,
then a summary table. **A hit is a lead, not a verdict.** Triage every hit into a
finding or dismiss it with a one-line reason (a bounded `.map()` over 3 fixed options is
fine; `Colors.white` on a photo scrim is fine). Entries marked **hard fail** are findings
whenever they occur. Tells without a mechanical check are found by reading the code and
by the screenshots (screenshots.md).

## A. Visual

1. **THE EMOJI ICON** - `Text('🔥')` standing in for icons in nav bars, buttons, stat
   tiles, empty states, titles. → One icon family (Material Symbols via `Icons`, or
   `CupertinoIcons` for iOS posture), one size and weight. Emoji in user content is fine.
   Check: emoji scan; expect 0 in UI strings unless the brief is explicitly playful.
2. **THE TEMPLATE PURPLE** - `ColorScheme.fromSeed(seedColor: Colors.deepPurple)` left
   from `flutter create`, `ThemeData()` with no scheme (Material 3 baseline purple
   `#6750A4`), or the indigo pipeline `#6366F1`/`#8B5CF6`/`#7C3AED` in a
   `LinearGradient` header or CTA. The single most recognizable Flutter slop signature.
   → A seed chosen from the brand or the app kind (6.2), and at most one gradient per
   app with a compositional reason. Override: the brand really is purple; then execute it
   deliberately with no gradient. Check: purple scan + `LinearGradient` count (> 1 triage).
3. **THE CARD-STACK SCREEN** - every screen is a `Colors.grey[100]` background with a
   column of white `Container`s with `borderRadius` 16-20 and a `BoxShadow`. → Group with
   whitespace, `Divider`, list sections, and surface roles (6.3). A card is a discrete,
   tappable, self-contained object. Check: > 3 card wrappers (`Card(` or a decorated
   `Container` with `boxShadow`) in one non-feed screen file.
4. **THE ICON CHIP ROW** - every row opens with a 40x40 rounded square tinted
   `color.withOpacity(0.1)` holding a colored icon, each row a different color. → Plain
   leading icons in `onSurfaceVariant`, or no icon; tinted containers only when color is
   genuinely categorical, and then from `*Container` roles. Check: low-alpha tint scan.
5. **THE SHADOW SOUP** - hand-written `BoxShadow(blurRadius: 10-20)` on many surfaces,
   different on each. → Material 3 separates surfaces with tone (`surfaceContainer*`
   roles), not shadow; keep shadow for things that truly float (FAB, menus, dragged
   items) via `elevation`. Max 2-3 elevation levels per app, defined once (6.3).
   Check: `BoxShadow(` count outside theme files.
6. **THE GRAY SOUP** - `Colors.grey[600]`, `Colors.grey.shade500`, `Colors.black54`,
   `Color(0xFF666666)` sprinkled per widget. Breaks dark mode and drifts per screen.
   → `ColorScheme` roles: `onSurface`, `onSurfaceVariant`, `outline`, `outlineVariant`,
   `surfaceContainer*`. Check: inline color scan outside theme files; expect ~0.
7. **THE FLOATING PILL** - full-width `StadiumBorder`/`circular(30)` CTA hovering at
   `margin: bottom: 30` or `Positioned(bottom: 30)`, often with a colored glow shadow.
   → A safe-area-aware footer (`SafeArea` + standard padding) or an inline button at the
   end of the content; decide sticky vs inline deliberately. Check: bottom magic-number scan.
8. **THE STAT-TRIPLET HEADER** - home opens with three equal stat tiles in a `Row` of
   `Expanded`, whether or not the numbers matter. → One hero metric with context, or none.
9. **THE GLASS SPAM** - `BackdropFilter(ImageFilter.blur)` on cards, app bars, and nav
   bars "for a premium feel". Expensive (saveLayer) and illegible over flat colors.
   → Blur only over media, a true overlay, or iOS floating bar chrome (tab bar, top bar,
   bar buttons) via `GlassSurface` (platform-chrome.md). Never on cards or content.
   Check: blur scan.
10. **BADGE CONFETTI** - "NEW"/"HOT"/status pills on many rows. → A badge carries real
    state, max one per row; use `Badge` for counts.
11. **THE OVERSIZED RADIUS** - `BorderRadius.circular(20-30)` on everything, inputs and
    buttons included. → One radius scale by role (e.g. 8 / 12 / 16 / full), set in
    component themes (6.3). Check: radius >= 20 scan.
12. **THE INLINE TYPE RAMP** - `TextStyle(fontSize: 28, fontWeight: FontWeight.bold)`
    per widget; every screen opens with a 28-32 bold title plus gray subtitle.
    → `Theme.of(context).textTheme` roles (`headlineSmall`, `titleMedium`, `bodyMedium`,
    `labelLarge`...), adjusted with `copyWith` only for weight or color (6.1).
    Check: `fontSize:` count outside theme files.
13. **THE FONT CONVERGENCE** - reaching for Poppins / Nunito / Montserrat / Quicksand via
    `google_fonts` because a custom font "feels designed". → System fonts are the
    respectable default on mobile; a custom family must come from the brief (6.1).
    Check: font-family scan.
14. **LIGHT-ONLY THEME** - no `darkTheme`, or `themeMode: ThemeMode.light` hardcoded.
    → Light and dark from the same seed, `ThemeMode.system` (or a working user setting).
    Check: `darkTheme:` count and forced `themeMode`. **hard fail** for new work.
15. **MATERIAL 2 RELICS** - `useMaterial3: false`, `primarySwatch`, `BottomNavigationBar`,
    `ButtonBar`, `accentColor`, `colorScheme.background`/`surfaceVariant`, raised
    `ElevatedButton` as the primary CTA. → Material 3 equivalents: `NavigationBar`,
    `FilledButton`, `surface`/`surfaceContainerHighest`. Override: the app deliberately
    pins Material 2 (then do not mix). Check: M2 relic scan.
16. **THE STALE API** - deprecated calls the analyzer already flags: `withOpacity`
    (→ `withValues(alpha:)`), `WillPopScope` (→ `PopScope`), `textScaleFactor`
    (→ `TextScaler`), `MaterialStateProperty` (→ `WidgetStateProperty`), `Switch.activeColor`
    (→ `activeThumbColor`). A sign the code was written from old training data.
    → Run `flutter analyze` and fix `deprecated_member_use` in touched files.
    Check: stale API scan + analyzer.

55. **THE BARE REDESIGN** - a consumer screen stripped to stock: gray text-only rows
    with no photo or monogram, no focal point, color only in the tab bar, every section
    the same weight. It passes the other tells and still reads as an unfinished
    template; it is what over-correcting slop looks like. → Calm is not bare
    (flutter-mobile-app-ui-design 1.E, 1.F): one focal point (a hero figure, a profile photo, the
    newest message), identity in rows (`Avatar`), color with a job (`primary` on what
    needs attention, a tonal container for the hero), motion on state changes
    (body-patterns.md). Check: look at the after shots; at EXPRESSION 5+ a screen with
    no picture, no tonal block, and no accent outside the bars is a finding.

## B. Structural

17. **THE MAPPED COLUMN** - `SingleChildScrollView(child: Column(children:
    items.map(...).toList()))` or `ListView(children: [...map])` for unbounded data.
    Builds every row up front. → `ListView.builder` / `ListView.separated` /
    `SliverList.builder` inside a `CustomScrollView`. Bounded static content (3 options,
    a 7-day strip) is fine. Check: `.map(` in files with a scroll view; **hard fail** for
    unbounded data.
18. **THE MAGIC PADDING-TOP** - `EdgeInsets.only(top: 50-60)` or
    `MediaQuery.of(context).padding.top + 20` to clear the status bar. → An `AppBar` /
    `SliverAppBar` owns the top inset; without one, `SafeArea`. Check: top padding scan.
19. **CHEVRON EVERYWHERE** - `Icons.chevron_right` on rows with switches and on rows that
    do not navigate. → A chevron means "tap pushes a screen", nothing else; on Android a
    trailing chevron is optional even then. Check: chevron count vs. push count.
20. **THE HAND-ROLLED MODAL** - a `Stack` with a `Colors.black54` scrim and a `bool`
    flag. Loses back-button handling, focus trapping, semantics, and route animations.
    → `showModalBottomSheet` (`showDragHandle: true`), `showDialog`/`showAdaptiveDialog`,
    or a full-screen route (`fullscreenDialog: true`).
21. **THE WEB NAVBAR** - a `Drawer` (hamburger) as the primary navigation of a consumer
    phone app, or a logo + links row. → `NavigationBar` for 3-5 top-level destinations;
    a drawer only for 6+ or secondary destinations (navigation.md). Check: drawer scan.
22. **FIXED-PIXEL LAYOUT** - `width: 350`, `SizedBox(width: 300)`, or
    `MediaQuery.of(context).size.width * 0.8` for content. Breaks on small phones,
    tablets, and split screen. → `Expanded`/`Flexible`, padding, `ConstrainedBox(maxWidth)`
    for readable line length, `LayoutBuilder` for breakpoints. Check: fixed width scan.
23. **THE 30PT TAP TARGET** - `IconButton(padding: EdgeInsets.zero, constraints:
    BoxConstraints())`, `MaterialTapTargetSize.shrinkWrap`, a `GestureDetector` around a
    20px icon. → Material targets are 48x48 by default (`kMinInteractiveDimension`); do
    not strip them. Floor is 44 even at high density (1.D). Check: target-stripping scan.
24. **KEYBOARD ROULETTE** - `resizeToAvoidBottomInset: false`, a non-scrolling `Column`
    of `TextField`s, or a submit button that ends up behind the keyboard. → A scrolling
    form whose submit stays visible with the keyboard open (skeletons.md, Form).
    Check: resize scan + the `keyboard` screenshot variant.
25. **SETTINGS AS CARDS** - every setting in its own white card, or one flat list with no
    grouping. → Grouped sections with headers; destructive actions last, in
    `colorScheme.error`; `SwitchListTile` rows have no chevron (blocks/settings.md).
26. **THE POSTER SCREEN** - `MainAxisAlignment.center` on a data screen so content jumps
    as it grows. → Top-aligned; centered is for empty states, auth, and interstitials.
    Check: center alignment scan (triage per screen).
27. **EDGE-TO-EDGE AMNESIA** - the last list item or a footer button sits under the home
    indicator / Android gesture bar (Android 15+ draws apps edge-to-edge by default).
    → Bottom padding from `MediaQuery.paddingOf(context).bottom` on scrollables, or
    `SafeArea(top: false)` on footers. Check: screenshots (the harness simulates insets).
28. **CONTAINER SOUP** - `Container` used only for padding, color, or size; containers
    nested three deep. → `Padding`, `ColoredBox`, `DecoratedBox`, `SizedBox`. Polish-level
    unless it hides a real bug. Check: `Container(` count (informational).
29. **NESTED SCROLL HACK** - `ListView(shrinkWrap: true, physics:
    NeverScrollableScrollPhysics())` inside a `SingleChildScrollView`. Lays out every child
    and defeats virtualization. → One `CustomScrollView` with slivers. Check: shrinkWrap scan.
30. **THE MISSING HEADER** - a pushed or tab screen with no `AppBar`, its title drawn as a
    body `Text`, so there is no consistent title position, no back affordance, and no
    scroll-under behavior. → `AppBar` / `SliverAppBar.medium` / `CupertinoSliverNavigationBar`
    owns the title (5). Check: read the screen; compare against the shots.
31. **THE OVERFLOW STRIPE** - a `Row` with unconstrained `Text` that overflows on small
    phones or at 1.3x text (yellow-black stripes, "RenderFlex overflowed"). → `Expanded`
    or `Flexible` around text, `maxLines` + `TextOverflow.ellipsis` on dynamic strings.
    Check: `*.errors.txt` next to the screenshots; **hard fail** when present.

## C. Navigational

32. **FIVE-TABS-PLUS-FAB** - `BottomNavigationBar` with five items and a center-docked
    FAB, regardless of the app. → Tabs from the actual top-level destinations (usually
    3-4), primary creation action where the user is (an `AppBar` action, a FAB on the
    relevant tab only, or an inline button) (4.C). Check: center-docked FAB scan.
33. **THE SETTINGS / LOGOUT TAB** - Settings or Log out as a bottom tab. → Behind a
    profile/account entry or an `AppBar` action.
34. **THE CUSTOM ROUTE** - `PageRouteBuilder` with a fade/slide for ordinary pushes.
    Kills the iOS edge swipe-back and Android predictive back animation, and makes the
    app feel non-native. → `MaterialPageRoute` (adapts per platform), `CupertinoPageRoute`,
    or a `pageTransitionsTheme`; custom transitions only for deliberate moments
    (fullscreen media, a signature transition). Check: `PageRouteBuilder` scan.
35. **THE MANUAL BACK BUTTON** - an `Icons.arrow_back` `IconButton` in the body, or
    `automaticallyImplyLeading: false` plus a custom leading that duplicates the AppBar's
    own. → Let `AppBar` imply leading (it picks the platform-correct icon); custom only on
    fullscreen media. Check: back icon scan.
36. **DOUBLE HEADERS** - a shell `Scaffold` with an `AppBar` whose tab pages also have
    `Scaffold`s with `AppBar`s, or nested `NavigationBar`s. → One header owner per
    visible screen: the shell owns only the nav bar; each tab page owns its `AppBar`.
37. **THE POP TRAP** - `WillPopScope`, or `PopScope(canPop: false)` with no
    `onPopInvokedWithResult` handling, blocking Android back and predictive back.
    → Intercept back only for unsaved changes, and then confirm. Check: pop scan.
38. **ONBOARDING-AS-STATE** - `if (!seenOnboarding) return OnboardingScreen()` inside a
    build method; deep links and back behave unpredictably. → A router-level redirect
    (go_router `redirect`) or a separate route stack (navigation.md).
54. **DATED PLATFORM CHROME** - bars from an older OS era: a solid brand-colored,
    gradient, or shadowed top bar; a fixed `AppBar` on a scrolling tab root; on iOS an
    opaque edge-to-edge tab bar, a FAB docked over a blank slot, a centered Material
    `AppBar` on a tab root, a bar with a fill at rest, a translucent bar with a hard
    edge or hairline once scrolled (the pre-iOS 26 look; current apps fade content
    softly under glass buttons), a Cupertino nav bar that stays light in dark mode; on
    Android a `BottomNavigationBar`, a bottom app bar, or a bar
    that never shifts tone. The screen can be clean and still look years old.
    → platform-chrome.md: `AdaptiveTabShell` (floating glass capsule on iOS, short
    Material 3 `NavigationBar` on Android), sliver headers that are minimal at rest and
    collapse and fade softly on scroll (`LargeTitleHeader`, `MinimalSliverBar`), glass
    bar buttons. Restyle with the same destinations; changing them is a navigation change.
    Check: bar scan + iPhone/Android shots (look at the bars, not only the content).

## D. Copy

39. **"WELCOME BACK, SARAH! 👋"** - greeting header on the home screen. → Content first;
    a greeting only if personalization is the product. Check: greeting scan.
40. **THE THREE-SLIDE ONBOARDING** - `PageView` of three illustration + headline + dots
    slides with Skip. → Each onboarding screen earns its place: a value demo, a
    personalization question, or a permission prime; otherwise go straight to content
    (blocks/onboarding.md). Check: `PageView` + indicator scan.
41. **DIALOGS FOR EVERYTHING** - `showDialog` for "Saved successfully!", errors, and info.
    → Dialogs confirm destructive or irreversible actions only. Success is a state change
    (plus a `SnackBar` only when the change is not visible); errors are inline or a
    `SnackBar` with a retry action (6.4). Check: dialog scan (triage each).
42. **THE EXCLAMATION VOICE** - "Awesome!", "Success!", "Let's get started! 🎉", em
    dashes in UI strings, "John Doe", "Acme", "Lorem ipsum", fake-precise numbers.
    → Copy rules (6.7). Check: copy scan.
43. **PLACEHOLDER-AS-LABEL** - `InputDecoration(hintText: 'Email')` with no `labelText`,
    no `keyboardType`, no `autofillHints`, no `textInputAction`. → Visible label
    (`labelText` or a label above), the right keyboard, autofill hints inside an
    `AutofillGroup`, `TextInputAction.next` / `.done`, error text below (5).
    Check: field metrics (fields vs labels vs keyboardType vs autofillHints).

## E. Motion & interaction

44. **THE SILENT TAP** - `GestureDetector(onTap:)` as a button: no ripple or highlight,
    no focus, no keyboard/switch access, no semantics; or InkWell with
    `splashColor: Colors.transparent`. → `InkWell`/`ListTile`/buttons (Material), or a
    pressed-state widget (skeletons.md, Pressable). Check: `GestureDetector(` and
    killed-splash scan.
45. **INVISIBLE INK** - an `InkWell` whose child is a `Container` with a color or
    decoration; the ripple paints underneath and never shows. → Put the color on an
    `Ink`/`Material` ancestor, or use `Card`/`ListTile` which handle it. Check: read each
    `InkWell` hit's child.
46. **SPINNER-ONLY LOADING** - `if (!snapshot.hasData) return
    CircularProgressIndicator()` for content, often centered over the whole screen.
    → Skeletons shaped like the content for content screens; spinners only inside the
    button that started an action (6.4). Check: spinner scan.
47. **THE MISSING STATES** - `FutureBuilder`/`StreamBuilder` with no error, empty, or
    refresh branch. → The full cycle: loading, empty (with the action that fills it),
    error (with retry), refresh (`RefreshIndicator`), offline where a network exists.
    Check: builder count vs `hasError` count vs `RefreshIndicator` count.
48. **HAPTIC SPAM** - `HapticFeedback.heavyImpact()` on ordinary taps. → Haptics
    vocabulary (6.5): selection for pickers and toggles, light impact for meaningful
    confirmations, none on navigation. Check: haptics scan.
49. **DECORATIVE ENTRANCE EVERYWHERE** - every widget fades and slides in
    (`flutter_animate` `.animate().fadeIn().slideY()`, staggered lists that replay on
    scroll). → Motion with a job (7): state changes, continuity, feedback. Check:
    entrance animation scan.
50. **IGNORED USER SETTINGS** - animations that ignore
    `MediaQuery.disableAnimationsOf(context)`, or text scaling switched off globally
    (`TextScaler.noScaling`, `TextScaler.linear(1.0)`, a `MediaQuery` override). → Honor
    reduced motion; bound scaling with `TextScaler.clamp` on custom chrome only (6.1).
    Check: scaling-override scan; **hard fail** for a global scaling override.

## F. Behavioral & accessibility

51. **THE DEAD SETTING** - a settings switch that flips a local `bool` in `setState` and
    is persisted nowhere and read by nothing (the model generated the row, not the
    feature). → Every setting traces to a read site, or it does not ship. Check: for each
    settings state field, search for a second reference outside the settings file.
52. **UNGUARDED DESTRUCTION** - "Delete all data" / "Delete account" fires on tap with no
    confirmation, styled like every other row, or clears storage but leaves scheduled
    notifications, caches, and tokens alive. → Destructive rows last, in
    `colorScheme.error`, confirmed with a dialog that names the consequence; teardown
    enumerates every subsystem the app initializes.
53. **MISSING SEMANTICS** - `IconButton` with no `tooltip` (its accessibility label), a
    `GestureDetector` with no `Semantics`, meaningful `Image`s with no `semanticLabel`.
    → Label every icon-only control; `Semantics(button: true, label: ...)` for custom
    controls; `ExcludeSemantics` for decoration. Check: IconButton vs tooltip counts.

## Growing this catalog

New tells come from observation: generate or review a Flutter app, spot a recurring
signature, add it here with the next free number as a named ban + correct alternative +
a check (and a matching block in `scan_tells.sh`) when one exists. Append; never
renumber.
