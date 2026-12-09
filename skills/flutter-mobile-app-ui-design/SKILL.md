---
name: flutter-mobile-app-ui-design
description: Mobile app UI design for building Flutter screens that do not look AI-generated. Reads the app first (App Read, three design dials, platform posture), builds on a real Material 3 / Cupertino theme (ColorScheme roles, TextTheme, spacing/radius/motion tokens), and bans the generated-UI defaults - template purple, gradient headers, white card stacks, emoji icons, "Welcome back" greetings, spinner-only loading, keyboard-covered buttons. Use whenever building or adding any Flutter screen, widget, feature, flow, or app, even if the user never mentions design, UI, or Material. For auditing existing UI use flutter-design-review; for improving existing screens use flutter-redesign-screen or flutter-redesign-app; for theme and tokens use flutter-design-system; for navigation structure use flutter-nav-plan.
---

# Flutter Mobile App UI Design

Generated Flutter apps are recognizable from across the room: the `flutter create`
deep-purple seed, an indigo gradient header, "Welcome back, Sarah! 👋", three stat
tiles, a gray page of white rounded cards with soft shadows, a center-docked FAB, emoji
for icons, and a centered spinner. Each of those is the model reaching for a default
instead of reading the app in front of it. This skill makes you commit to decisions
before code, build on the theme instead of around it, and check the result in rendered
pixels before calling it done.

Part of the **flutter-mobile-app-ui-design suite**. Shared knowledge lives in `../_shared/`:

| Path | Use |
|---|---|
| `../_shared/references/tells.md` | the catalog of AI-UI tells (numbered; cite by number) |
| `../_shared/references/theming.md` | ColorScheme roles, seed + variant, ThemeExtension, tokens, theme file |
| `../_shared/references/skeletons.md` | canonical code: Pressable, skeleton loading, state cycle, keyboard-safe form, large-title list |
| `../_shared/references/navigation.md` | Nav Read, container decision tree, go_router / Navigator mechanics, back behavior |
| `../_shared/references/platform-chrome.md` | current tab bars, sliver headers (large title, minimal bar, collapse and fade on scroll), glass bar buttons per platform (iOS 26/27 glass, Material 3 Expressive); built-in code |
| `../_shared/references/screenshots.md` | headless screenshots of real widgets (light/dark/large text/keyboard) |
| `../_shared/references/versions.md` | version-sensitive API facts (the analyzer wins) |
| `../_shared/references/mobile-design-template.md` | the `MOBILE-DESIGN.md` format |
| `../_shared/blocks/` | proven screens: settings, feed, empty-state, auth-form, onboarding, paywall |
| `../_shared/scripts/scan_tells.sh` | mechanical tell scan |
| `../_shared/assets/design_shots.dart` | the screenshot harness |

Section numbers below (6.2, 14.B, ...) are what the other skills and tells.md cite.

---

## 0. THE APP READ (read the room before anything else)

### 0.0 Stack sniff (existing project)
Before deciding anything, read `pubspec.yaml`, `lib/main.dart`, the folder layout, and
search for an existing theme (`ThemeData(`, `ColorScheme`, `lib/theme/`). Detect:
Flutter version (`flutter --version`), router (go_router, auto_route, Navigator 1.0),
state management (Riverpod, Bloc, Provider, setState), icon packages, bundled fonts,
existing tokens, and whether `MOBILE-DESIGN.md` exists - if it does, read it and treat
its commitments as standing. **The detected stack wins over every default here.** A
screen written in the wrong state library or around an existing theme is a total loss;
two minutes of sniffing prevents it.

### 0.A Read these signals
1. **App kind** - utility/tool, health/fitness, finance, commerce, social/content,
   productivity, kids, field/ops.
2. **Vibe words** - "clean", "calm", "playful", "premium", "native iOS feel", "like
   Things / Duolingo / Revolut", "dense".
3. **Reference apps** named by the user - on mobile, real apps are the design language.
4. **Audience and context of use** - one-handed on a train, two-handed on a couch,
   gloved in a warehouse. Context picks density and target sizes, not your own preferences.
5. **Platforms** - iOS, Android, tablet, web/desktop; which is first-class.
6. **Quiet constraints** - accessibility-first users, kids, regulated domains, offline use.

### 0.B Output the App Read before generating
```
APP READ: <app kind> for <audience>, <vibe> language, leaning <Material 3 | Cupertino | branded>.
platforms: iOS first-class · Android first-class · web none
posture: unified-brand | iOS-first | Android-first | per-platform-native
offline: N/A local-first | cached reads | full offline
```
Example: *"APP READ: plant-watering utility for busy renters, calm and plain, leaning
Material 3 with adaptive controls. platforms: iOS + Android first-class. posture:
unified-brand. offline: N/A local-first."*

The **posture** is a commitment. `per-platform-native` means controls diverge
(`.adaptive` constructors, Cupertino dialogs, iOS large titles); `unified-brand` means
one look everywhere with platform transitions and back behavior underneath.

### 0.C Ambiguous brief: ask ONE question, do not guess
Only when the read genuinely forks ("Should this feel iOS-native like Things, or branded
like Duolingo?"). If you can infer confidently, declare the read and proceed.

### 0.D Anti-default discipline
Do not default to: `Colors.deepPurple` / indigo / violet seeds or gradients; a five-item
bar with a center-docked FAB; every screen a stack of white rounded shadowed cards;
emoji as icons; three-slide illustrated onboarding; greeting headers; stat-tile
triplets; `GestureDetector` buttons; dialogs announcing success. These are the defaults
the model reaches for; reach past them deliberately.

### 0.E MOBILE-DESIGN.md (the durable artifact)
The App Read, Nav Read, dials, and token decisions are commitments, not chat. Write
them to `MOBILE-DESIGN.md` at the project root (format:
`../_shared/references/mobile-design-template.md`). Later sessions read it before any UI
decision; a re-run refreshes it and appends a changelog line. It is what stops screen 5
from drifting into a different app.

---

## 1. THE THREE DIALS

Set after the App Read; layout, motion, and density decisions below are gated by them.

* **`DESIGN_EXPRESSION`** - 1 = strictly platform-native, 10 = fully custom branded
* **`MOTION_INTENSITY`** - 1 = platform transitions only, 10 = gesture-driven physics everywhere
* **`VISUAL_DENSITY`** - 1 = airy consumer, 10 = pro-tool cockpit

**Baseline: tools and utilities 4 / 4 / 4; consumer apps (social, messaging, content,
habits, hobbies, lifestyle, commerce) 6 / 5 / 4.** Convention is a feature for chrome
(bars, controls, transitions); content is where an app gets its character. Override
from the brief. "Polished" and "current" are not requests for less: a quiet, bare
consumer screen reads as unfinished, not native.

### 1.A Dial inference
| Signal | EXPRESSION | MOTION | DENSITY |
|---|---|---|---|
| "iOS-native / clean / like Apple Notes, Things" | 1-3 | 2-3 | 3-4 |
| "utility / tool / just works" | 3-4 | 3-4 | 4-5 |
| "consumer social / content feed / messaging" | 5-7 | 5-7 | 4-5 |
| "personal tracker / habits / hobby (plants, journaling, workouts)" | 5-7 | 4-6 | 3-5 |
| "brandy / playful / Duolingo-like / kids" | 7-9 | 6-8 | 2-4 |
| "premium / luxury / fashion commerce" | 7-9 | 5-7 | 2-3 |
| "pro tool / trading / ops / data-heavy" | 3-5 | 2-3 | 7-9 |
| "fintech (consumer)" | 4-6 | 3-5 | 4-6 |

### 1.A2 Category bias
| App kind | Prefer | Avoid |
|---|---|---|
| Finance | tabular figures, trust neutrals, explicit states for money actions | mascots, gradient balance cards, animated digits |
| Health / fitness / habits | one hero metric, generous type, plain encouraging copy | stat-triplet dashboards, red as progress, guilt streaks |
| Social / content | media-first, quiet chrome, fast lists | cards around every post, engagement badges |
| Commerce | photo breathing room, sticky price + CTA, honest urgency | badge confetti, countdowns, cramped product cards |
| Productivity / tools | density, instant interactions, keyboard support on tablets | tours, illustrated empties everywhere, celebration dialogs |
| Kids | >= 56 targets, high contrast, no dark patterns | tiny icon buttons, ad-adjacent layouts, infinite scroll |

### 1.B DESIGN_EXPRESSION bands in Flutter terms
* **1-3 Platform-native** - stock Material 3 / Cupertino components, `.adaptive`
  constructors, system fonts, `tonalSpot` or `neutral` scheme, platform transitions.
* **4-7 Branded-native** - a chosen seed and scheme variant, component themes, custom
  content widgets; navigation chrome (`AppBar`, `NavigationBar`, transitions) stays
  stock and themed. From 5 the content carries visible character: a display-size
  focal figure, tonal color blocks for what matters, identity in rows (photos,
  avatars, monograms), shape contrast, and motion on state changes
  (`../_shared/references/body-patterns.md`).
* **8-10 Fully custom** - custom nav bar, transitions, brand fonts, unified across
  platforms. You now own every inset, pressed state, focus state, and semantics node the
  stock widgets gave you for free.

### 1.C Chrome lags content (mandatory)
Navigation chrome stays stock (themed) until EXPRESSION >= 8, even when content is fully
branded. A hand-painted bottom bar with broken insets, no ripple, and no semantics is the
most common failure of "expressive" generated apps.

### 1.D Hard floors (no dial overrides these)
* Tap targets >= 48x48 (Material default); never below 44 even at DENSITY 10.
* Text scaling is never disabled app-wide; nothing overflows at 1.3x text on a
  320-wide phone.
* Reduced motion (`MediaQuery.disableAnimationsOf`) is honored above MOTION 3.
* Contrast >= 4.5:1 for body text, >= 3:1 for large text and meaningful icons.
* Every icon-only control has a label (`tooltip` or `Semantics`).

### 1.E The signature element
Each screen gets at most one bold move: a distinctive header, one signature
interaction, one expressive component. Everything else stays calm. A screen where
everything is expressive reads as noise.

Calm is not bare. Around the signature, a content screen still needs a focal point
(the one thing to look at first), identity in its rows (a photo, avatar, monogram, or
status visual, never a gray text stack), and color with a job (a tonal container or
`primary` on what needs attention). Removing generated flourishes leaves holes; fill
them with intentional ones (1.F).

### 1.F Expressive, not generated
A redesign never lands below the existing app's expression. Replace each generated
flourish with an intentional move that does the same job, instead of deleting it:

| Generated flourish | Intentional replacement |
|---|---|
| Gradient greeting band | A hero block on `primaryContainer` (or `tertiaryContainer`): one display-size figure that drives action ("2 plants need water") plus the action itself |
| Three emoji stat tiles | One focal figure in `displaySmall`/`headlineLarge` with tabular figures, plus a progress visual (ring, bar, week strip) |
| Emoji as icons | Real identity: photos or thumbnails; otherwise a monogram on a tonal color picked stably per item; Material Symbols / CupertinoIcons for actions |
| A white shadowed card per row | Rich rows: leading media, title + meta, trailing time and badge, grouped under section headers; cards only for media-led objects |
| Purple everywhere | `primary` only on the one action and on what needs attention; `tertiary` as the second voice; a scheme variant with real chroma (`fidelity`, `vibrant`) at EXPRESSION 6+ |
| Fade-in on everything | Motion with meaning: a staggered first load, animated state changes (`AnimatedSwitcher`, `AnimatedContainer`), a container transform or `Hero` into detail, press feedback (`Pressable`) |

Patterns for chat lists, conversations, profiles, media grids and hero blocks, with
code: `../_shared/references/body-patterns.md`.

---

## 2. BRIEF → STACK MAP

| Posture / brief | Build with |
|---|---|
| Default (most apps) | `MaterialApp` + Material 3 theme from `theming.md`; `.adaptive` switches, dialogs, and indicators so iOS users get familiar controls |
| iOS-first / "native iOS feel" | Still `MaterialApp` (keeps Material infrastructure) with Cupertino where iOS convention is strong: `CupertinoSliverNavigationBar` large titles, `CupertinoListSection.insetGrouped` settings, Cupertino dialogs and switches, `CupertinoIcons`. `CupertinoApp` only for apps that are 100% Cupertino |
| Android-first / Material brand | Material 3 throughout, predictive back, `NavigationBar`, Material symbols |
| per-platform-native | Material 3 + branch on `Theme.of(context).platform` in a few places only: dialogs, switches, back icons, large titles, settings lists. Not per-widget |
| Branded unified (EXPRESSION >= 7) | Material 3 skeleton, strong scheme variant, brand font bundled as an asset, custom content widgets; stock chrome unless EXPRESSION >= 8 |

State management and routing: use what the project uses. For a new app with no
preference, `setState` for local UI state, go_router for navigation, and whatever the
user names for app state - do not introduce a framework to draw a screen.

---

## 3. DEFAULT ARCHITECTURE & CONVENTIONS

* **Theme** in `lib/theme/` (`app_theme.dart`, `app_colors.dart`, `tokens.dart`), light
  and dark, `ThemeMode.system` (`theming.md`). **Zero inline colors, font sizes, radii,
  or shadows in screen files** - widgets ask for roles and tokens.
* **Read the theme cheaply**: the `context.colors` / `context.text` extension
  (`theming.md`) so nobody is tempted by `Colors.grey[600]`.
* **Lists**: `ListView.builder` / `.separated` / `SliverList` for anything unbounded.
* **Images**: fixed aspect ratio boxes so layout does not jump; `errorBuilder` and a
  placeholder; `cacheWidth`/`cacheHeight` for thumbnails.
* **Safe areas**: `AppBar`/`SliverAppBar` own the top inset; `SafeArea` where there is no
  app bar; scrollables add `MediaQuery.paddingOf(context).bottom` to their bottom padding.
* **Icons**: one family (`Icons` Material Symbols, or `CupertinoIcons` for iOS posture),
  one size per role, outlined for unselected and filled for selected. Never emoji.
* **Fonts**: system by default (6.1).
* **Tap handling**: buttons, `ListTile`, `InkWell` on `Material`, or `Pressable`
  (`skeletons.md`). `GestureDetector` only for real gestures (drag, pinch, long-press
  combos), never as a button.
* **Layout**: `Expanded`/`Flexible`/`Wrap`/`LayoutBuilder`; fixed sizes only for icons,
  avatars, and media aspect boxes. `Padding`/`SizedBox`/`ColoredBox`/`DecoratedBox`
  over `Container` when only one is needed.
* **Widget structure**: small private widget classes with `const` constructors, not
  `_buildHeader()` helper methods - classes give rebuild boundaries and better
  profiling. Use `MediaQuery.sizeOf`/`paddingOf`/`viewInsetsOf` rather than
  `MediaQuery.of`.
* **API currency**: check `../_shared/references/versions.md`; the analyzer wins. No
  deprecated APIs in new code (`withOpacity`, `WillPopScope`, `textScaleFactor`).

---

## 4. NAVIGATION

Read `../_shared/references/navigation.md` before adding a route, a tab, a sheet, or a
dialog. For anything beyond a single screen, write a light Nav Read (destinations, push
vs. sheet vs. full-screen dialog, back behavior) into `MOBILE-DESIGN.md`; use
`flutter-nav-plan` for a full plan. Hard rules:

* Tabs come from real top-level destinations (3-5); no template five-tab bar, no
  center-docked FAB, no Settings or Log out tab (tells 32, 33).
* Drill-down = push with platform transitions (`MaterialPageRoute`/router push); no
  `PageRouteBuilder` fades for ordinary pushes (tell 34).
* Creation/edit flows = full-screen dialog route; short contextual tasks = modal bottom
  sheet; dialogs only to confirm destructive actions.
* Bars look current on each platform (tell 54): read `../_shared/references/platform-chrome.md`
  before building a tab bar or any header. Scrolling screens are `CustomScrollView`s
  with a sliver header: `LargeTitleHeader` on tab roots (iOS large title that collapses
  into a small title and snaps; Android medium app bar), `MinimalSliverBar` on pushed
  screens, and `ChromeScrollEnd` last. Bars are minimal at rest (no fill, shadow, brand
  color, or greeting) and separate from content only once it scrolls under them: a soft
  fade with no band on iOS, a tonal shift on Android. Search is a capsule field under
  the title. iOS gets the floating glass capsule and glass bar buttons; Android the
  short Material 3 `NavigationBar`.
  Flutter built-ins only; no glass packages unless the user asks.
* One header owner per visible screen; `AppBar` implies the back button (tells 35, 36).
* Back is never trapped; `PopScope` only to confirm discarding edits (tell 37).

---

## 5. SCREEN ANATOMY & LAYOUT

* **Header ownership** - the `AppBar` (or `SliverAppBar.medium` /
  `CupertinoSliverNavigationBar`) owns the screen title and the top inset. Do not repeat
  the title as a body `Text`, and do not pad the top with magic numbers (tells 18, 30).
* **Spacing** - 4pt scale (`AppSpace`), one screen horizontal padding chosen per app (16
  dense, 20 airy). Related things closer than unrelated things; section gaps (24-32)
  larger than row gaps.
* **Top-aligned** content. `MainAxisAlignment.center` only for empty, auth, and
  interstitial screens (tell 26).
* **Thumb zone** - primary actions in the bottom half; footer CTAs safe-area-aware, not
  floating at `bottom: 30` (tell 7).
* **Lists** - consistent row heights, `maxLines` + ellipsis on dynamic text, dividers or
  spacing for grouping, refresh on networked data.
* **Text in rows** - wrap text in `Expanded`/`Flexible` inside `Row`s. Overflow stripes
  at 1.3x text are a hard fail (tell 31).
* **Forms** - label on every field, correct `keyboardType`, `autofillHints` inside an
  `AutofillGroup` for credentials and contact details, `textInputAction` next/done,
  validation under the field, submit visible with the keyboard open (tells 24, 43;
  `skeletons.md` Keyboard-safe form).
* **Wide screens** - do not stretch phone layouts: constrain reading width, switch to
  `NavigationRail` / list-detail at 600 / 840 (navigation.md).

---

## 6. DESIGN DIRECTIVES (bias correction)

### 6.1 Typography
* **System fonts are a respectable default on mobile.** Material 3 already resolves to
  Roboto / SF Pro. A custom family must come from the brief, max one or two, bundled as
  assets. Avoid the convergence picks (Poppins, Nunito, Montserrat, Quicksand) (tell 13).
* **Roles, not sizes.** `textTheme` roles only (`headlineSmall`, `titleMedium`,
  `bodyLarge`, `bodySmall`, `labelLarge`...). `copyWith` for weight or color, not size.
  Do not open every screen with a 28-32 bold title plus a gray subtitle (tell 12).
* **Hierarchy with few levers**: size step, weight, and color role
  (`onSurface` vs `onSurfaceVariant`) - not five sizes on one screen.
* **Tabular figures** for numbers that change (`FontFeature.tabularFigures()`).
* **Scaling**: never disabled globally; clamp only specific custom chrome with
  `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)` (tell 50).

### 6.2 Color calibration
* **One seed, one accent.** `ColorScheme.fromSeed` with a seed from the brand or the app
  kind, and a deliberately chosen `dynamicSchemeVariant` (`theming.md`). `primary` is
  the only accent, used identically on every screen (Color Consistency Lock).
* **The template-purple ban** - `Colors.deepPurple` (the `flutter create` seed), the M3
  baseline `#6750A4` from an empty `ThemeData()`, and the indigo-violet gradient pipeline
  are the signature of generated Flutter UI (tell 2). Override only when the brand is
  genuinely purple, then execute it on purpose, without gradients.
* **Gradients**: max one per app, with a compositional reason.
* **Roles, never values** in screens: `surface`, `surfaceContainer*`, `onSurface`,
  `onSurfaceVariant`, `outlineVariant`, `primary`, `error`, plus `AppColors` for
  success/warning (tell 6; role table in `theming.md`).
* **Dark mode from the start**: light and dark from the same seed, both rendered and
  checked (tell 14). Pure black backgrounds only as a deliberate OLED choice.
* **Color never carries meaning alone** - status color always comes with text or an icon.

### 6.3 Surfaces, elevation, cards
* **Cards are not the only grouping tool.** Group with whitespace, `Divider`, section
  headers, and surface tones. A card is a discrete, tappable, self-contained object. A
  gray page of white rounded shadowed boxes is the #1 generated layout (tell 3).
* **Tone over shadow** (Material 3): layered surfaces use `surfaceContainer*` roles;
  shadow (`elevation`) is for things that float. Max three levels, set in themes; no
  hand-written `BoxShadow` in screens (tell 5).
* **Shape lock**: one radius scale by role (`AppRadius` sm/md/lg), set in component
  themes; no radius 24 inputs next to radius 8 cards (tell 11).
* **No tinted icon chips** on every row (tell 4). **No blur** except over media or a true
  overlay (tell 9).

### 6.4 Interactive states (full cycle, mandatory per data screen)
* **Loading** - skeletons shaped like the content (`SkeletonPulse`); spinners only inside
  the control that started an action. Never a centered spinner as the whole screen
  (tell 46).
* **Empty** - composed, with the action that fills it (`blocks/empty-state.md`).
* **Error** - inline for forms; retry for content; `SnackBar` for transient failures.
* **Refreshing** - `RefreshIndicator.adaptive` on networked lists, distinct from first
  load.
* **Offline** - banner + cached content where a network layer exists; local-first apps
  declare `offline: N/A` in the App Read.
* **Dialogs confirm destructive or irreversible actions only.** Success is the visible
  state change (plus a `SnackBar` with Undo when the change is off-screen or reversible).
  Never "Success! 🎉" (tell 41).

### 6.5 Haptics vocabulary
`HapticFeedback.selectionClick` for pickers, toggles, and segment changes;
`lightImpact` for meaningful confirmations (completing a task, a successful drag drop);
`mediumImpact`/`vibrate` for failures that block. Never on plain taps or navigation
(tell 48).

### 6.6 Permission priming
Never request a permission at cold start or in `initState`. Prime at the moment of
intent with context, then request (`blocks/onboarding.md`).

### 6.7 Copy & content
* No em dashes (`—`) in UI strings; use a period, comma, or colon.
* No exclamation voice ("Awesome!", "Success!", "You're all set!"), no "Oops".
* No greeting headers unless personalization is the product (tell 39).
* No "John Doe", "Acme", "Lorem ipsum", or fake-precise numbers (99.9%); realistic
  names and messy data.
* No filler verbs: "Elevate", "Seamless", "Unleash", "Supercharge".
* Buttons say what happens ("Save plant", not "Submit"); destructive confirmations name
  the consequence.
* Before finishing, reread every visible string and rewrite anything vague, cute, or
  grammatically broken.

---

## 7. MOTION

* Motion has a job: show a state change, keep continuity between screens, or give
  feedback. Decoration-only entrances on every element are a tell (tell 49).
* Prefer implicit animations (`AnimatedContainer`, `AnimatedSwitcher`, `AnimatedOpacity`,
  `AnimatedScale`) and stock transitions; `AnimationController` only for choreography.
* Durations and curves from `AppMotion` (120 / 220 / 350 ms). Nothing over ~400 ms in
  ordinary flows.
* List items do not animate in on every build; recycled rows must not replay entrances.
* Shared-element continuity (`Hero`) for one or two meaningful transitions, not all.
* Every non-essential animation runs `motion(context, ...)` (zero under reduced motion).
* MOTION 1-3: stock transitions + press feedback only. 4-6: plus state-change
  animations. 7-10: plus gesture-driven interactions (drag to dismiss, physics) - still
  under the hard floors.

---

## 8. PERFORMANCE GUARDRAILS

* Builders for unbounded lists; no `shrinkWrap: true` nested scroll hacks - use one
  `CustomScrollView` with slivers (tells 17, 29).
* `const` constructors wherever possible; extract widgets so `setState` rebuilds the
  smallest subtree.
* No `Opacity` widget for animation (use `FadeTransition`/`AnimatedOpacity`); no
  `BackdropFilter`, `ShaderMask`, or `saveLayer`-heavy effects inside scrolling lists.
* Decode images at display size (`cacheWidth`) for thumbnails; avoid full-resolution
  images in rows.
* `MediaQuery.sizeOf`/`paddingOf` instead of `MediaQuery.of` (fewer rebuilds).
* `RepaintBoundary` around frequently animating widgets in otherwise static screens.

---

## 9. PLATFORM CONVENTIONS

* **iOS**: edge swipe-back must work (stock routes); centered `AppBar` titles are the
  default on iOS; large titles on top-level lists when posture leans iOS; Cupertino
  dialogs via `showAdaptiveDialog`; `CupertinoIcons` when posture is iOS-first; sheets
  with drag handles; no Material ripple-heavy custom chrome in iOS-first apps.
* **Android**: system back and predictive back work (`PopScope`, not `WillPopScope`;
  `PredictiveBackPageTransitionsBuilder`); edge-to-edge is the default on Android 15+, so
  insets are real; `NavigationBar` with the M3 indicator; Material symbols.
* **Both**: `.adaptive` constructors for switches, checkboxes, sliders, progress, refresh,
  and dialogs unless the posture is unified-brand with a deliberate custom control.
* **Tablet/desktop**: see navigation.md adaptive layouts; never a stretched phone UI.

---

## 10. AI TELLS (forbidden patterns)

The full catalog with checks is `../_shared/references/tells.md` (55 numbered tells).
Read it before writing UI in a new project. The ones generated Flutter code hits most:
template purple (2), card-stack screens (3), icon chip rows (4), gray soup (6), inline
type ramp (12), mapped columns for data (17), magic top padding (18), chevrons on switch
rows (19), keyboard covering submit (24), center-docked FAB tab bars (32), custom fade
routes (34), dialogs for success (41), placeholder-as-label (43), `GestureDetector`
buttons (44), spinner-only loading (46), missing states (47).

---

## 11. EXISTING APPS

* Adding a screen to an existing app: follow `MOBILE-DESIGN.md` and the existing theme
  exactly; match the neighbors. If there is no theme, do not invent a private palette for
  your screen - create the minimal `lib/theme/` from `theming.md` (seed from the current
  brand color), use it for the new screen, and tell the user the rest of the app can be
  migrated with `flutter-design-system`.
* Improving existing screens is `flutter-redesign-screen` / `flutter-redesign-app`;
  auditing is `flutter-design-review`. Switch to those skills rather than redesigning
  neighbors in passing.

---

## 12. THE BLOCK LIBRARY

Before hand-rolling a settings screen, list/feed, empty state, sign-in form, onboarding,
or paywall, read the matching file in `../_shared/blocks/` and start from it. Blocks are
compiled reference implementations with a frontmatter contract:

```
block: <name>
archetype: <what kind of screen>
use-when: <trigger>
tells-avoided: [<tell numbers>]
dials: <ranges where it fits>
```
and body sections Structure, Code, Variants (optional), Checks. Converge on a block rather
than inventing a third pattern; adapt names, copy, and data, keep the structure.

---

## 13. OUT OF SCOPE

Business logic, data layers, backend integration, app-store metadata, icon/splash asset
generation, and choosing a state-management framework. Game UIs and custom-painted
experiences (canvas games, drawing apps) follow their own rules; apply only the floors
(1.D) and the copy rules there.

---

## 14. FINAL PRE-FLIGHT CHECK

Run before calling any UI work done. Report what passed, what failed, and what could not
be verified.

### 14.A Mechanical (run them)
```bash
bash <suite>/skills/_shared/scripts/scan_tells.sh . --only <files you created or changed>
flutter analyze <files you created or changed>
```
Triage every scan hit (fix, or dismiss with a one-line reason). No analyzer errors or
warnings in touched files, no deprecated APIs.

### 14.B Design-mechanical (inspect the code)
- [ ] App Read, dials, and posture written (in the reply and in `MOBILE-DESIGN.md`).
- [ ] Zero inline colors / font sizes / radii / shadows in screen files; roles and tokens only.
- [ ] One accent; dark theme exists and the screen uses roles that adapt.
- [ ] AppBar owns title and top inset; scrollables include the bottom inset.
- [ ] Every data screen draws loading (skeleton), empty, error, and refresh where relevant.
- [ ] Every tappable thing has a ripple/pressed state, a >= 48 target, and a label if icon-only.
- [ ] Forms: labels, keyboard types, autofill hints, input actions, validation, submit visible with keyboard.
- [ ] Dialogs only for destructive confirmations; no success dialogs.
- [ ] Copy pass done: no em dashes, exclamation voice, greetings, emoji icons, fake data.
- [ ] Builders for unbounded lists; no nested shrinkWrap scroll hacks.

### 14.C Rendered (look at it)
Render the new or changed screens with the screenshot harness
(`../_shared/references/screenshots.md`): light, dark, large text; keyboard for forms;
`ShotDevice.small` for rows of text. Open every PNG and every `*.errors.txt`. A screen
with an overflow error, an unreadable dark mode, or a covered submit button is not done.
A consumer screen with no focal point, gray text-only rows, and no color with a job is
not done either: it reads as unfinished (1.E, 1.F).
If the harness cannot run (no Flutter SDK, broken build), say so and list the visual
checks as unverified - never claim a screen looks right without having seen it.
