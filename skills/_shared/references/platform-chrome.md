# Platform chrome (tab bars, top bars, bar buttons)

Chrome is what tells a user, at a glance, which era an app is from. A clean screen under
a 2018 bottom bar or a solid purple app bar still reads as dated. This file defines what
current chrome looks like on iOS and Android (as of late 2026: iOS 27, Material 3
Expressive) and gives built-in Flutter components for it. The iOS side was checked
against screen recordings of WhatsApp, Telegram, and Instagram (December 2026). All
`// file:` blocks compile against Flutter 3.47 and were render-checked with the
screenshot harness (iPhone and Android, light and dark, at rest and scrolled).

## Contents
- What current looks like
- What shipping apps do (iOS, December 2026)
- Headers: sliver, minimal, fading
- What Flutter offers (and the no-package decision)
- Dated chrome checklist (tell 54)
- The components
- A tab root and a pushed screen
- Using them in an existing app
- Failure modes

## What current looks like

| Element | iOS 26/27 ("Liquid Glass") | Android (Material 3 Expressive) |
|---|---|---|
| Tab bar | A 62pt floating glass capsule, 21pt from the sides and the bottom, content scrolling underneath. The selected tab is tinted on a lighter pill; 11pt labels; 2-5 tabs | `NavigationBar` in the short 64dp form, pill indicator, outlined/filled icon pair, regular-weight labels always shown |
| Header, tab root | A row of glass buttons, then a large title (34pt bold, left). **No bar background, at rest or scrolled.** On scroll the large title slides under and a 17pt semibold title fades in; content passing under the buttons dissolves into a soft fade (blurred, fading to the page color, no line). A half-way scroll snaps the title open or closed | A "flexible" app bar (Flutter: `SliverAppBar.medium`): big title that moves into the bar on scroll. `surface` at rest, `surfaceContainer` once content is under it. No shadow |
| Header, pushed screen | Inline title, back chevron in a glass circle, the same soft fade once content is under it | Small app bar, implied back arrow, same tone shift on scroll |
| Bar buttons | One action: its own glass circle. Two or three related actions: one shared glass capsule. At most one prominent action, filled with the tint color, trailing | Plain icon buttons; at most one filled-tonal |
| Glass | Frosted and tinted (iOS 27 made the default more tinted than 26): the content behind is blurred and keeps its color, with a darker edge and a bright glint. Only on chrome, never on content | None. Bars are solid surfaces that shift tone |
| Search | A gray capsule field under the large title that scrolls away with it; iOS 27 can also show search as a separate circle at the end of the tab bar | The Material 3 search bar (a pill) at the top of the screen |

Options to know about, not defaults: the iOS tab bar can shrink to a circle while
scrolling down (Apple uses it mainly with a mini player above the bar). Google's newest
apps (Photos, Chat) are trying a floating pill bar on Android, but it is not in the
Material spec. Moving search into its own circle changes navigation, so ask first.

## What shipping apps do (iOS, December 2026)

From screen recordings of WhatsApp, Telegram, and Instagram, light and dark:

- **No bar material.** WhatsApp and Telegram never show a bar background, at rest or
  scrolled. Content scrolling up dissolves under the status bar and the buttons:
  blurred, about 85% page color down to the button row, then easing to clear about
  16pt below it. No line and no band. (`ScrollEdgeFade`)
- **The buttons carry the chrome.** Each action is a 44pt glass circle; related actions
  share one capsule (WhatsApp's payments and camera); the main action is one tinted
  circle at the trailing end (WhatsApp's green +, Telegram's blue compose). The leading
  side holds "more" or a text "Edit" capsule. Back is a glass circle or capsule with the
  chevron. (`GlassActions`, `LargeTitleHeader(leading:)`)
- **Large title, then inline.** WhatsApp shows the large title under the button row; it
  scrolls away and a 17pt title appears in the row. Telegram keeps a centered inline
  title and no large title. Both read as current; the centered inline title is the
  system default and what `LargeTitleHeader` does.
- **Search is a capsule under the title** in all three, on a light gray fill, scrolling
  away with the title. Filter chips (All, Unread, Groups) sit under it as outlined
  capsules with the selected one filled. (`HeaderSearchField`)
- **Lists are plain**: full-width rows, avatars, separators inset to the text, no cards.
- **Tab bar**: a glass capsule about 21pt from the sides. WhatsApp and Telegram show an
  icon and a 10-11pt label; Instagram shows icons only, so its bar is shorter. The
  selected tab sits on a gray pill that fills most of the bar's height (WhatsApp keeps
  the selected icon black, Telegram tints it). Badges sit on the icons. Content runs
  under the bar and dims slightly toward the bottom edge.
- **Glass over photos bends and tints** the content at its edges (Instagram's bar over
  the explore grid). Over a white page it reads as a white capsule with a soft shadow;
  in dark mode as a dark translucent capsule with a thin light rim. Built-ins can match
  the last two, not the bending.
- **Instagram is the outlier**: custom chrome with plain icons in the bar and an opaque
  header with pinned tabs on the profile. A brand-led app can do that; it is not the
  system look and not the default here.

## Headers: sliver, minimal, fading

1. **Slivers.** Every scrolling screen is a `CustomScrollView` whose first sliver is the
   header: `LargeTitleHeader` on tab roots, `MinimalSliverBar` on pushed screens.
   `Scaffold(appBar: AppBar(...))` is only for short screens that do not scroll (a
   form that fits, a confirmation page).
2. **Minimal at rest.** The bar has no fill that differs from the page, no divider, no
   shadow, no brand color, no gradient, no logo in the title slot. The title is the
   screen's noun ("Plants"), never a greeting. Use one or two actions, three only as a
   related group; anything else goes in an overflow menu or into the screen.
3. **Collapse, fade, and snap come with the components.** On iOS the large title slides
   under the button row and the inline title fades in; on Android `SliverAppBar.medium`
   moves the title into the bar. A scroll that stops half-way snaps the header fully
   open or closed, so it never rests half-collapsed with no title. Do not hand-build
   these per screen.
   With no leading button and at most one action, the iOS large title moves up into
   the button row, with the action on its line (App Store / Health style), instead of
   sitting under an empty row. `LargeTitleHeader` does this by itself; don't add a
   placeholder button to keep the tall layout.
4. **Separation appears only with content under the bar.** On iOS it is the soft scroll
   edge: content blurs and fades into the page color under the buttons, with no band
   and no line (what WhatsApp and Telegram do). On Android it is the tonal shift to
   `surfaceContainer`. Never a shadow, never both.
5. **End every header scroll view with `ChromeScrollEnd`.** It clears the home
   indicator and the floating tab bar, and gives a list that is only a little taller
   than the screen enough room for the header to collapse fully.
6. **Search goes under the title** as `HeaderSearchField`, in its own
   `SliverToBoxAdapter` right after the header, and scrolls away with the title.
7. **No bar at all** (a media-led screen): add `TopEdgeFade` so content fades out under
   the status bar instead of running into the clock.
8. **Greetings, summaries, and stats are content.** They go in the first sliver below
   the header, never in the bar or in a colored band above it.

## What Flutter offers (and the no-package decision)

Flutter has no Liquid Glass widgets and no Material 3 Expressive bars. That holds for
the bundled libraries in 3.47 and for the first-party `material_ui` / `cupertino_ui`
packages that replace them from 3.50: same widgets, different import. If the project
imports `package:material_ui/...`, use that import in the code below. Glass work exists
only on an unpublished Flutter branch as of December 2026.

The iOS look is approximated with built-ins (`GlassSurface`): the content behind is
blurred, then its color boosted so it shows through vivid instead of gray, under a
translucent theme tint. A light glint runs along the top and bottom edges and a hairline
rim marks the shape (dark in light mode, light in dark mode). It reads as current but
has no refraction: over photos, real glass bends and tints the content at its edges,
and this does not.

The open-source `liquid_glass_renderer` package (Apache-2.0) does real refraction. It is
a 1.0 pre-release, needs Impeller with Flutter GPU switched on, allows at most 16 shapes
per layer, and falls back to plain blur under `flutter test`, Skia, and the web. **Do
not add it or any other glass package unless the user asks.** `GlassSurface` uses the
numbers of that package's fallback, so the look matches what it renders there anyway.

The iOS header is built from `SliverPersistentHeader` rather than
`CupertinoSliverNavigationBar`, whose background is a blurred rectangle with a straight
bottom edge: the hard band that shipping apps no longer show.

Built-ins used here:
- `Scaffold.extendBody`: the body runs behind the bar, and its MediaQuery bottom padding
  grows by the bar's height.
- `SliverPersistentHeader` with `NavigationToolbar` (iOS header), `SliverAppBar.medium`
  (Android).
- `ScrollPosition.isScrollingNotifier` (snap when a scroll ends) and
  `SliverLayoutBuilder` with `precedingScrollExtent` (room to collapse).
- `BackdropFilter.grouped` in a `BackdropGroup`, in small bands under a
  `LinearGradient` (the soft edge: a stepped approximation of a progressive blur; one
  read of the backdrop for all bands; Flutter 3.29+).
- `ImageFilter.compose` with a `ColorFilter.matrix` (glass).
- `CupertinoSearchTextField(borderRadius:)`, `SearchBar`, `NavigationBar(height:)`.

## Dated chrome checklist (tell 54)

Any of these on a screen in scope is a finding:
- **Both platforms**
  - A solid brand-colored or gradient top bar.
  - A top bar with a shadow.
  - A greeting or stats band in place of a header.
  - A fixed `AppBar` on a scrolling tab root.
  - Content running under the status bar with no header and no fade.
  - A bar color that ignores the theme (hardcoded purple or white).
- **iOS posture**
  - An opaque, edge-to-edge tab bar (`BottomNavigationBar`, `NavigationBar`, or a solid
    `CupertinoTabBar`).
  - A FAB docked over a blank bar slot.
  - A Material `AppBar` with a centered title on a tab root instead of a large title.
  - A bar with a fill at rest.
  - A Cupertino nav bar that stays light in dark mode.
  - Bar actions as bare icons floating over content.
- **Android**
  - `BottomNavigationBar` (tell 15).
  - A FAB center-docked into the bar (tell 32).
  - A bottom app bar.
  - A speed dial or a stack of small FABs (use a menu).
  - An app bar theme that pins `backgroundColor`, so the bar never shifts tone.

## The components

`AdaptiveTabShell` picks the tab bar by platform from one tab list, so the destinations
never diverge. A center action is supported only because existing apps often have one;
never add one to an app that does not. `LargeTitleHeader` and `MinimalSliverBar` are the
two headers, `ChromeScrollEnd` ends their scroll views, `HeaderSearchField` sits under a
large title, `ScrollEdgeFade` is the soft edge, `GlassActions` lays out iOS bar buttons,
and `GlassSurface` is the material.

```dart
// file: lib/widgets/app_chrome.dart
import 'dart:async' show scheduleMicrotask;
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'motion.dart';

/// One tab destination. A single list drives both platforms so tabs never diverge.
class AppTab {
  const AppTab({required this.icon, required this.selectedIcon, required this.label});

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// An action in a bar: a header button, or a center "+" that already lives in the app's
/// tab bar (keep that only when the app has one; never add one). At most one action per
/// bar is [prominent]: the main thing to do there, drawn in the primary color.
class BarAction {
  const BarAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.prominent = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool prominent;
}

/// iOS/macOS posture from the theme's platform, so tests can render both.
bool usesCupertinoChrome(BuildContext context) {
  final platform = Theme.of(context).platform;
  return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
}

// ---------------------------------------------------------------------------------
// Tab bars
// ---------------------------------------------------------------------------------

/// The app shell: one Scaffold that owns only the tab bar. On iOS the body extends
/// behind the floating bar, and Scaffold adds the bar's height to the body's
/// MediaQuery bottom padding, so lists that pad by `MediaQuery.paddingOf(context)
/// .bottom` (or use SafeArea) clear it automatically.
///
/// Set [extendBehindBar] to false for a tab whose screen doesn't pad that way yet
/// (one this redesign didn't touch): it then stops above the bar instead of hiding
/// its last rows under it.
class AdaptiveTabShell extends StatelessWidget {
  const AdaptiveTabShell({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
    required this.body,
    this.centerAction,
    this.extendBehindBar = true,
  });

  final List<AppTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final Widget body;
  final BarAction? centerAction;
  final bool extendBehindBar;

  @override
  Widget build(BuildContext context) {
    final cupertino = usesCupertinoChrome(context);
    return Scaffold(
      extendBody: cupertino && extendBehindBar,
      body: body,
      bottomNavigationBar: cupertino
          ? FloatingTabBar(
              tabs: tabs,
              currentIndex: currentIndex,
              onSelect: onSelect,
              centerAction: centerAction,
            )
          : MaterialTabBar(
              tabs: tabs,
              currentIndex: currentIndex,
              onSelect: onSelect,
              centerAction: centerAction,
            ),
    );
  }
}

/// Material 3 navigation bar in its current short form (64dp instead of the 80dp
/// default, regular-weight labels): pill indicator, outlined/filled icon pair, labels
/// always shown. A center action, if the app has one, sits in the bar as a tonal
/// button instead of a FAB docked over an empty slot.
class MaterialTabBar extends StatelessWidget {
  const MaterialTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
    this.centerAction,
  });

  static const double barHeight = 64;

  final List<AppTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final BarAction? centerAction;

  @override
  Widget build(BuildContext context) {
    final action = centerAction;
    final mid = tabs.length ~/ 2;
    final destinations = <Widget>[
      for (final tab in tabs)
        NavigationDestination(
          icon: Icon(tab.icon),
          selectedIcon: Icon(tab.selectedIcon),
          label: tab.label,
        ),
    ];
    if (action != null) destinations.insert(mid, _MaterialCenterAction(action: action));
    // Map tab indices to bar slots around the action slot, and back.
    int toSlot(int i) => action != null && i >= mid ? i + 1 : i;
    int toTab(int slot) => action != null && slot > mid ? slot - 1 : slot;
    final labels = Theme.of(context).textTheme.labelMedium;
    return NavigationBar(
      height: barHeight,
      labelTextStyle: WidgetStatePropertyAll(labels?.copyWith(fontWeight: FontWeight.w500)),
      selectedIndex: toSlot(currentIndex),
      onDestinationSelected: (slot) {
        if (action != null && slot == mid) return; // the action handles its own tap
        onSelect(toTab(slot));
      },
      destinations: destinations,
    );
  }
}

class _MaterialCenterAction extends StatelessWidget {
  const _MaterialCenterAction({required this.action});

  final BarAction action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Tooltip(
        message: action.label,
        child: Material(
          color: colors.primaryContainer,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: action.onPressed,
            child: SizedBox(
              width: 56,
              height: 48,
              child: Icon(
                action.icon,
                color: colors.onPrimaryContainer,
                semanticLabel: action.label,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// iOS 26/27-style tab bar built from Flutter built-ins: a 62pt floating capsule inset
/// 21pt from the screen edges, glass over the content that scrolls underneath, the
/// selected tab tinted on a lighter pill. Flutter has no Liquid Glass API, so this
/// approximates it (see [GlassSurface]).
class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
    this.centerAction,
  });

  static const double barHeight = 62;
  static const double edgeInset = 21;

  final List<AppTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final BarAction? centerAction;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // 21pt above the screen edge on phones with a home indicator (34pt safe area);
    // a 12pt margin on phones without one.
    final gap = math.max(safeBottom - 13, AppSpace.md);
    final items = <Widget>[
      for (var i = 0; i < tabs.length; i++)
        Expanded(
          child: _GlassTab(
            tab: tabs[i],
            selected: i == currentIndex,
            onTap: () => onSelect(i),
          ),
        ),
    ];
    final action = centerAction;
    if (action != null) items.insert(tabs.length ~/ 2, _GlassCenterAction(action: action));
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // iOS's bottom scroll edge: content dims as it passes under and below the bar,
        // lighter than the top edge.
        const Positioned(
          top: -ScrollEdgeFade.overhang,
          left: 0,
          right: 0,
          bottom: 0,
          child: ScrollEdgeFade(bottom: true, strength: 0.5),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(edgeInset, 0, edgeInset, gap),
          child: SizedBox(
            height: barHeight,
            // Tab labels follow text scaling up to 1.3x, like the system bar; beyond
            // that the bar would outgrow the screen.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: GlassSurface(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.xs),
                  child: Row(children: items),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassTab extends StatelessWidget {
  const _GlassTab({required this.tab, required this.selected, required this.onTap});

  final AppTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.primary : colors.onSurface;
    final label = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        );
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: motion(context, AppMotion.medium),
          curve: AppMotion.standard,
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: colors.onSurface.withValues(alpha: selected ? 0.08 : 0),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? tab.selectedIcon : tab.icon, color: color, size: 24),
              const SizedBox(height: AppSpace.xxs),
              Text(tab.label, style: label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassCenterAction extends StatelessWidget {
  const _GlassCenterAction({required this.action});

  final BarAction action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
      child: Semantics(
        button: true,
        label: action.label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: action.onPressed,
          child: SizedBox.square(
            dimension: FloatingTabBar.barHeight - 2 * AppSpace.xs,
            child: DecoratedBox(
              decoration: ShapeDecoration(shape: const CircleBorder(), color: colors.primary),
              child: Icon(action.icon, color: colors.onPrimary, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------
// Top bars: slivers, minimal at rest, collapse and fade on scroll
// ---------------------------------------------------------------------------------

/// Header for a tab's root screen, as a sliver: the first child of a CustomScrollView
/// whose last child is [ChromeScrollEnd].
///
/// iOS (how WhatsApp and Telegram look on iOS 26/27): no bar background at rest, a row
/// of glass buttons, and a large title (34pt bold, left) under it. As the list scrolls
/// the large title slides under the bar, a small centered title fades in, and content
/// passing under the bar dissolves into a soft fade ([ScrollEdgeFade]): no band and no
/// line. A scroll that stops half-way snaps the title fully open or closed.
///
/// With no [leading] button and at most one action, an empty button row would sit over
/// the title, so the title moves up into that row instead, with the action on its line
/// (as the App Store and Health tabs do). It scrolls away the same way.
///
/// Android: a Material 3 medium app bar, the closest built-in to the current "flexible"
/// app bar: the title shrinks into the bar on scroll and the bar shifts from `surface`
/// to `surfaceContainer` when content is under it. No shadow. It snaps the same way.
class LargeTitleHeader extends StatelessWidget {
  const LargeTitleHeader({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.backgroundColor,
  });

  final String title;

  /// One button at the leading edge on iOS (a "more" or "Edit" button). On Android it
  /// goes last in [actions], where Android keeps its overflow button.
  final BarAction? leading;

  /// One or two, rarely three. Everything else goes in an overflow menu or the screen.
  final List<BarAction> actions;

  /// The page color the scroll edge fades into. Defaults to the scaffold background;
  /// pass the screen's color if it paints its own.
  final Color? backgroundColor;

  /// Height of the iOS large-title row; it grows with the text size up to 1.5x.
  static double largeTitleExtent(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5).scale(41) + AppSpace.md;

  /// How far the list scrolls before the header is fully collapsed (the longer of the
  /// two iOS layouts, so [ChromeScrollEnd] leaves room for either).
  static double collapseRange(BuildContext context) =>
      usesCupertinoChrome(context) ? _compactExtent(context) : _mediumRange;

  // The title row when the title shares the button row: as tall as the larger of the
  // two, plus the gap above the content.
  static double _compactExtent(BuildContext context) =>
      math.max(_CupertinoBarDelegate.barHeight, largeTitleExtent(context) - AppSpace.md) +
      AppSpace.md;

  // SliverAppBar.medium: 112dp expanded, 64dp collapsed.
  static const double _mediumRange = 112 - 64;

  @override
  Widget build(BuildContext context) {
    final lead = leading;
    if (usesCupertinoChrome(context)) {
      final large = largeTitleExtent(context);
      final compact = lead == null && actions.length <= 1;
      return _CollapseSnap(
        range: compact ? _compactExtent(context) : large,
        child: SliverPersistentHeader(
          pinned: true,
          delegate: _CupertinoBarDelegate(
            title: title,
            topPadding: MediaQuery.paddingOf(context).top,
            largeTitleExtent: large,
            compact: compact,
            leading: lead == null
                ? null
                : GlassIconButton(icon: lead.icon, label: lead.label, onPressed: lead.onPressed),
            actions: actions,
            backgroundColor: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
          ),
        ),
      );
    }
    return _CollapseSnap(
      range: _mediumRange,
      child: SliverAppBar.medium(
        title: Text(title),
        actions: [
          for (final action in [...actions, if (lead != null) lead])
            _MaterialBarButton(action: action),
          const SizedBox(width: AppSpace.xs),
        ],
      ),
    );
  }
}

/// Header for a pushed screen (detail, editor), as a sliver: a minimal bar with an
/// inline title. Nothing behind it at rest. Once content scrolls under it: on iOS the
/// content dissolves into a soft fade under the glass back button and actions; on
/// Android the bar shifts tone, with the implied back arrow and plain icons.
class MinimalSliverBar extends StatelessWidget {
  const MinimalSliverBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.backgroundColor,
  });

  final String title;
  final List<BarAction> actions;

  /// The page color the scroll edge fades into (iOS). Defaults to the scaffold
  /// background.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    if (!usesCupertinoChrome(context)) {
      return SliverAppBar(
        pinned: true,
        title: Text(title),
        actions: [
          for (final action in actions) _MaterialBarButton(action: action),
          const SizedBox(width: AppSpace.xs),
        ],
      );
    }
    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    return SliverPersistentHeader(
      pinned: true,
      delegate: _CupertinoBarDelegate(
        title: title,
        topPadding: MediaQuery.paddingOf(context).top,
        largeTitleExtent: 0,
        leading: canPop
            ? GlassIconButton(
                icon: CupertinoIcons.back,
                label: 'Back',
                onPressed: () => Navigator.maybePop(context),
              )
            : null,
        actions: actions,
        backgroundColor: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      ),
    );
  }
}

/// The iOS bar behind both headers: the scroll edge (under everything else), the
/// large title row when there is one, and the button row with the inline title.
class _CupertinoBarDelegate extends SliverPersistentHeaderDelegate {
  _CupertinoBarDelegate({
    required this.title,
    required this.topPadding,
    required this.largeTitleExtent,
    required this.leading,
    required this.actions,
    required this.backgroundColor,
    this.compact = false,
  });

  /// The button row: 44pt glass buttons in 48dp touch targets.
  static const double barHeight = 48;

  final String title;
  final double topPadding;
  final double largeTitleExtent;

  /// The large title sits in the button row instead of under it.
  final bool compact;
  final Widget? leading;
  final List<BarAction> actions;
  final Color backgroundColor;

  @override
  double get minExtent => topPadding + barHeight;

  @override
  double get maxExtent =>
      compact ? topPadding + _titleRow + AppSpace.md : minExtent + largeTitleExtent;

  // Compact layout: the row the large title shares with the button.
  double get _titleRow => math.max(barHeight, largeTitleExtent - AppSpace.md);

  // How far the list scrolls before the small title takes over.
  double get _collapseDistance => compact ? _titleRow + AppSpace.md : largeTitleExtent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final range = maxExtent - minExtent;
    // Content is under the bar once the large title has gone (with no large title, as
    // soon as the list moves).
    final under = shrinkOffset > range + 0.5;
    final distance = _collapseDistance;
    final collapsed = distance == 0 || shrinkOffset >= distance - 1;
    final inline = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    );
    final large = theme.textTheme.headlineLarge?.copyWith(
      fontSize: 34,
      height: 41 / 34,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: colors.onSurface,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Over the content, under the title and buttons, reaching a little below the
        // bar so content dissolves instead of being cut off.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: minExtent + ScrollEdgeFade.overhang,
          child: ScrollEdgeFade(visible: under, color: backgroundColor),
        ),
        if (compact)
          // Scrolls up with the content and fades, clipped at the status bar.
          Positioned(
            top: topPadding,
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minHeight: _titleRow,
                maxHeight: _titleRow,
                child: Transform.translate(
                  offset: Offset(0, -shrinkOffset),
                  child: Opacity(
                    opacity: (1 - shrinkOffset / distance).clamp(0.0, 1.0),
                    child: ExcludeSemantics(
                      excluding: collapsed,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: AppSpace.screen,
                          // Clear of the button on the same line.
                          end: actions.isEmpty ? AppSpace.screen : AppSpace.sm + 44 + AppSpace.md,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: large,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        else if (largeTitleExtent > 0)
          Positioned(
            top: minExtent,
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.bottomLeft,
                minHeight: largeTitleExtent,
                maxHeight: largeTitleExtent,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.screen,
                    0,
                    AppSpace.screen,
                    AppSpace.md,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.bottomStart,
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: large,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          top: topPadding,
          left: 0,
          right: 0,
          height: barHeight,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
              child: NavigationToolbar(
                leading: leading,
                middle: ExcludeSemantics(
                  excluding: !collapsed,
                  child: AnimatedOpacity(
                    opacity: collapsed ? 1 : 0,
                    duration: motion(context, AppMotion.medium),
                    child: Semantics(
                      header: range == 0,
                      child: Text(title, style: inline, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ),
                trailing: actions.isEmpty ? null : GlassActions(actions: actions),
                middleSpacing: AppSpace.sm,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(_CupertinoBarDelegate oldDelegate) => true;
}

/// Snaps a collapsing header fully open or fully closed when a scroll stops half-way,
/// as iOS large titles do, so a bar never rests half-collapsed with no title.
class _CollapseSnap extends StatefulWidget {
  const _CollapseSnap({required this.range, required this.child});

  final double range;
  final Widget child;

  @override
  State<_CollapseSnap> createState() => _CollapseSnapState();
}

class _CollapseSnapState extends State<_CollapseSnap> {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _position) return;
    _position?.isScrollingNotifier.removeListener(_settle);
    _position = position?..isScrollingNotifier.addListener(_settle);
  }

  @override
  void dispose() {
    _position?.isScrollingNotifier.removeListener(_settle);
    super.dispose();
  }

  void _settle() {
    final position = _position;
    if (position == null || position.isScrollingNotifier.value) return;
    final range = math.min(widget.range, position.maxScrollExtent);
    final pixels = position.pixels;
    if (range <= 0 || pixels <= 0 || pixels >= range) return;
    final target = pixels < range / 2 ? 0.0 : range;
    final duration = motion(context, AppMotion.medium);
    // Not from inside the notifier: it fires while the previous scroll activity ends.
    scheduleMicrotask(() {
      if (!mounted || position.pixels != pixels) return;
      if (duration == Duration.zero) {
        position.jumpTo(target);
      } else {
        position.animateTo(target, duration: duration, curve: AppMotion.enter);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The last sliver of a screen with a [LargeTitleHeader] or [MinimalSliverBar]. It
/// clears the home indicator (and on iOS the floating tab bar: the shell adds the bar's
/// height to the bottom padding). When the content is only a little taller than the
/// screen, it adds just enough room for the header to collapse fully.
class ChromeScrollEnd extends StatelessWidget {
  const ChromeScrollEnd({super.key});

  @override
  Widget build(BuildContext context) {
    final end = MediaQuery.paddingOf(context).bottom + AppSpace.lg;
    final range = LargeTitleHeader.collapseRange(context);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final overflow =
            constraints.precedingScrollExtent + end - constraints.viewportMainAxisExtent;
        final room = overflow > 0 && overflow < range ? range - overflow : 0.0;
        return SliverToBoxAdapter(child: SizedBox(height: end + room));
      },
    );
  }
}

/// A search field under a large title, as WhatsApp, Telegram and Instagram place it: a
/// capsule that scrolls away with the title. iOS: a capsule CupertinoSearchTextField on
/// a light fill. Android: the Material 3 search bar. Put it in a SliverToBoxAdapter
/// right after the header. [onTap] opens a search screen; [onChanged] filters in place.
class HeaderSearchField extends StatelessWidget {
  const HeaderSearchField({
    super.key,
    this.placeholder = 'Search',
    this.controller,
    this.onChanged,
    this.onTap,
  });

  final String placeholder;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final body = Theme.of(context).textTheme.bodyLarge;
    final field = usesCupertinoChrome(context)
        ? CupertinoSearchTextField(
            controller: controller,
            placeholder: placeholder,
            onChanged: onChanged,
            onTap: onTap,
            borderRadius: const BorderRadius.all(Radius.circular(AppRadius.full)),
            backgroundColor: colors.onSurface.withValues(alpha: 0.06),
            style: body?.copyWith(color: colors.onSurface),
            placeholderStyle: body?.copyWith(color: colors.onSurfaceVariant),
            itemColor: colors.onSurfaceVariant,
            padding: const EdgeInsetsDirectional.fromSTEB(8, 10, 8, 10),
            prefixInsets: const EdgeInsetsDirectional.fromSTEB(12, 0, 0, 2),
          )
        : SearchBar(
            controller: controller,
            hintText: placeholder,
            onChanged: onChanged,
            onTap: onTap,
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            backgroundColor: WidgetStatePropertyAll(colors.surfaceContainerHigh),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.xs, AppSpace.screen, AppSpace.md),
      child: field,
    );
  }
}

/// iOS's soft scroll edge, from built-ins: content passing under a bar is blurred and
/// fades into the page color. Measured from WhatsApp and Telegram on iOS 26/27: about
/// 85% page color from the screen edge to the bar's top, easing to nothing ~16pt past
/// the bar. No band, no line. [bottom] flips it for the floating tab bar.
class ScrollEdgeFade extends StatelessWidget {
  const ScrollEdgeFade({
    super.key,
    this.visible = true,
    this.color,
    this.bottom = false,
    this.strength = 0.85,
  });

  /// How far the fade reaches past the bar it sits under.
  static const double overhang = 16;

  final bool visible;
  final Color? color;
  final bool bottom;

  /// Opacity of the page color at the screen edge.
  final double strength;

  // (from, to, blur sigma) as fractions of the fade's height. Each step is small
  // enough that its edge doesn't show through the thinning page color.
  static const _blurSteps = [
    (0.0, 0.45, 8.0),
    (0.45, 0.6, 4.5),
    (0.6, 0.72, 2.5),
    (0.72, 0.84, 1.2),
    (0.84, 0.95, 0.5),
  ];

  @override
  Widget build(BuildContext context) {
    final base = color ?? Theme.of(context).scaffoldBackgroundColor;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: visible ? 1 : 0),
        duration: motion(context, AppMotion.medium),
        builder: (context, t, _) {
          if (t == 0) return const SizedBox.expand();
          Color fade(double alpha) => base.withValues(alpha: base.a * strength * alpha * t);
          return LayoutBuilder(
            builder: (context, box) {
              final h = box.maxHeight;
              // A progressive blur in small steps: strong where the fade is dense,
              // easing off as it thins, so no step edge shows through a row.
              Widget band(double from, double to, double sigma) => Positioned(
                    left: 0,
                    right: 0,
                    top: bottom ? h * (1 - to) : h * from,
                    height: h * (to - from),
                    child: ClipRect(
                      child: BackdropFilter.grouped(
                        filter: ImageFilter.blur(sigmaX: sigma * t, sigmaY: sigma * t),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  );
              // One group: the engine reads what's behind the fade once for all steps.
              return BackdropGroup(
                child: Stack(
                  children: [
                    for (final (from, to, sigma) in _blurSteps) band(from, to, sigma * strength),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: bottom ? Alignment.bottomCenter : Alignment.topCenter,
                            end: bottom ? Alignment.topCenter : Alignment.bottomCenter,
                            colors: [fade(1), fade(0.92), fade(0.5), fade(0)],
                            stops: const [0, 0.45, 0.75, 1],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _MaterialBarButton extends StatelessWidget {
  const _MaterialBarButton({required this.action});

  final BarAction action;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(action.icon);
    return action.prominent
        ? IconButton.filledTonal(onPressed: action.onPressed, tooltip: action.label, icon: icon)
        : IconButton(onPressed: action.onPressed, tooltip: action.label, icon: icon);
  }
}

/// For a screen with no top bar (a media-led screen): content fades out under the
/// status bar instead of running into the clock. Put it last in a Stack over the scroll
/// view. Screens with a header get this from the header.
class TopEdgeFade extends StatelessWidget {
  const TopEdgeFade({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: MediaQuery.paddingOf(context).top + AppSpace.xl,
      child: ScrollEdgeFade(color: color),
    );
  }
}

// ---------------------------------------------------------------------------------
// Glass bar buttons (iOS)
// ---------------------------------------------------------------------------------

/// iOS bar buttons the current way: a single action gets its own glass circle; two or
/// three related actions share one glass capsule; the prominent action (at most one)
/// gets its own circle filled with the primary color, last in the row.
class GlassActions extends StatelessWidget {
  const GlassActions({super.key, required this.actions});

  final List<BarAction> actions;

  @override
  Widget build(BuildContext context) {
    final plain = [for (final a in actions) if (!a.prominent) a];
    final prominent = [for (final a in actions) if (a.prominent) a];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (plain.length == 1)
          GlassIconButton(icon: plain.single.icon, label: plain.single.label, onPressed: plain.single.onPressed)
        else if (plain.length > 1)
          _GlassButtonGroup(actions: plain),
        for (final a in prominent)
          GlassIconButton(icon: a.icon, label: a.label, onPressed: a.onPressed, prominent: true),
      ],
    );
  }
}

class _GlassButtonGroup extends StatelessWidget {
  const _GlassButtonGroup({required this.actions});

  final List<BarAction> actions;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    // 44pt glass capsule; each button keeps a 48dp touch target.
    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            top: 2,
            bottom: 2,
            child: GlassSurface(child: SizedBox.expand()),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final a in actions)
                IconButton(
                  onPressed: a.onPressed,
                  tooltip: a.label,
                  icon: Icon(a.icon, size: 22),
                  color: color,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A circular glass button for iOS bar actions: 44pt visual size inside a 48dp target.
/// [prominent] fills it with the primary color instead (one per bar).
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.prominent = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final button = IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon, size: 22),
      color: prominent ? colors.onPrimary : colors.onSurface,
      padding: EdgeInsets.zero,
    );
    return SizedBox.square(
      dimension: 48,
      child: Center(
        child: SizedBox.square(
          dimension: 44,
          child: prominent
              ? DecoratedBox(
                  decoration: ShapeDecoration(shape: const CircleBorder(), color: colors.primary),
                  child: button,
                )
              : GlassSurface(shape: const CircleBorder(), child: button),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------
// Glass material
// ---------------------------------------------------------------------------------

/// The built-in approximation of an iOS glass material: the content behind is blurred
/// and its color boosted (so it shows through vivid, not gray), a translucent theme tint
/// keeps labels readable, a light glint runs along the top and bottom edges, a hairline
/// rim marks the shape (dark in light mode, light in dark mode), and a soft shadow sits outside the shape only.
/// No refraction (that needs shaders). Values follow the FakeGlass fallback of the
/// open-source liquid_glass_renderer package. Works in light and dark.
class GlassSurface extends StatelessWidget {
  const GlassSurface({super.key, required this.child, this.shape = const StadiumBorder()});

  final Widget child;
  final OutlinedBorder shape;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // 0.72 keeps labels, even primary-colored ones, at 4.5:1 over black or white content.
    final tint = (dark ? colors.surfaceContainerHigh : colors.surfaceContainerLowest)
        .withValues(alpha: 0.72);
    return CustomPaint(
      painter: _GlassShadowPainter(
        shape: shape,
        color: colors.shadow.withValues(alpha: dark ? 0.36 : 0.12),
      ),
      foregroundPainter: _GlassEdgePainter(shape: shape, dark: dark),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          filter: ImageFilter.compose(
            outer: const ColorFilter.matrix(_saturate19),
            inner: ImageFilter.blur(sigmaX: 8, sigmaY: 8, tileMode: TileMode.mirror),
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(shape: shape, color: tint),
            child: child,
          ),
        ),
      ),
    );
  }
}

// Saturation x1.9 (Rec. 709 luma weights).
const List<double> _saturate19 = <double>[
  1.70866, -0.64368, -0.06498, 0, 0, //
  -0.19134, 1.25632, -0.06498, 0, 0, //
  -0.19134, -0.64368, 1.83502, 0, 0, //
  0, 0, 0, 1, 0,
];

/// Drop shadow drawn outside the shape only: a shadow under the glass would be blurred
/// into it and muddy the tint.
class _GlassShadowPainter extends CustomPainter {
  const _GlassShadowPainter({required this.shape, required this.color});

  final OutlinedBorder shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final body = shape.getOuterPath(rect);
    canvas
      ..save()
      ..clipPath(Path.combine(PathOperation.difference, Path()..addRect(rect.inflate(64)), body))
      ..drawPath(
        body.shift(const Offset(0, 8)),
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, Shadow.convertRadiusToSigma(24)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_GlassShadowPainter old) => old.shape != shape || old.color != color;
}

/// Glint and edge. The glint is strongest on the straight top and bottom edges and
/// fades out around the rounded ends; the rim does the opposite.
class _GlassEdgePainter extends CustomPainter {
  const _GlassEdgePainter({required this.shape, required this.dark});

  final OutlinedBorder shape;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final end = (math.min(size.width, size.height) / 2 / size.width).clamp(0.0, 0.5);
    final stops = [0.0, end, 1 - end, 1.0];
    LinearGradient across(Color ends, Color middle) =>
        LinearGradient(colors: [ends, middle, middle, ends], stops: stops);
    final white = Colors.white;
    canvas.drawPath(
      shape.getInnerPath(rect.deflate(0.6)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..blendMode = BlendMode.plus
        ..shader = across(white.withValues(alpha: 0), white.withValues(alpha: 0.22))
            .createShader(rect),
    );
    // The rim: a dark hairline in light mode, a light one in dark mode.
    final rim = dark ? Colors.white : Colors.black;
    canvas.drawPath(
      shape.getOuterPath(rect.inflate(0.375)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..shader = across(
          rim.withValues(alpha: dark ? 0.16 : 0.22),
          rim.withValues(alpha: dark ? 0.08 : 0.06),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GlassEdgePainter old) => old.shape != shape || old.dark != dark;
}
```

## A tab root and a pushed screen

```dart
// file: lib/screens/example_tab_root_screen.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/app_chrome.dart';

/// A tab's root screen: a CustomScrollView that starts with the header and ends with
/// [ChromeScrollEnd]. The header is minimal at rest and collapses (iOS large title,
/// Android medium app bar) as the list scrolls; the search field scrolls away with the
/// title; the end clears the tab bar and leaves room for the header to collapse fully.
class ExampleTabRootScreen extends StatelessWidget {
  const ExampleTabRootScreen({
    super.key,
    required this.title,
    required this.items,
    this.onSearch,
    this.onAdd,
    this.onSort,
    this.onMore,
  });

  final String title;
  final List<String> items;
  final VoidCallback? onSearch;
  final VoidCallback? onAdd;
  final VoidCallback? onSort;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final search = onSearch;
    final add = onAdd;
    final sort = onSort;
    final more = onMore;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          LargeTitleHeader(
            title: title,
            leading: more == null ? null : BarAction(icon: Icons.more_horiz, label: 'More', onPressed: more),
            actions: [
              if (sort != null) BarAction(icon: Icons.swap_vert, label: 'Sort', onPressed: sort),
              if (add != null) BarAction(icon: Icons.add, label: 'Add plant', onPressed: add, prominent: true),
            ],
          ),
          if (search != null)
            SliverToBoxAdapter(child: HeaderSearchField(placeholder: 'Search plants', onTap: search)),
          SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(indent: AppSpace.screen, height: 1),
            itemBuilder: (context, i) => ListTile(
              title: Text(items[i]),
              subtitle: Text('Water in ${i % 5 + 1} days'),
            ),
          ),
          const ChromeScrollEnd(),
        ],
      ),
    );
  }
}
```

```dart
// file: lib/screens/example_detail_screen.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/app_chrome.dart';

/// A pushed screen with a minimal bar: inline title, no bar background until content
/// scrolls under it, back and actions in glass on iOS.
class ExampleDetailScreen extends StatelessWidget {
  const ExampleDetailScreen({super.key, required this.title, required this.onEdit});

  final String title;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          MinimalSliverBar(
            title: title,
            actions: [BarAction(icon: Icons.edit_outlined, label: 'Edit', onPressed: onEdit)],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpace.screen),
            sliver: SliverList.list(
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                Text(title, style: text.headlineSmall),
                const SizedBox(height: AppSpace.sm),
                for (var i = 0; i < 12; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.md),
                    child: Text(
                      'Water when the top few centimeters of soil are dry. Bright, indirect light. '
                      'Paragraph ${i + 1}.',
                      style: text.bodyLarge,
                    ),
                  ),
              ],
            ),
          ),
          const ChromeScrollEnd(),
        ],
      ),
    );
  }
}
```

## Using them in an existing app

- **Restyle, don't restructure.** Swap the app's bar for `AdaptiveTabShell` with the
  same destinations in the same order, the same labels, and any existing center action
  in the same position (it moves *into* the bar instead of hovering over it). A blank
  placeholder slot that only made room for a docked FAB is not a destination; dropping
  it is part of the restyle. Adding, removing, renaming, or reordering destinations, or
  moving the action or search elsewhere, is a navigation change: propose it and ask first.
- **Keep the index contract.** If the old bar counted the blank slot (index 2 = nothing),
  map indices so the screens and any saved index still line up.
- **Headers become slivers.** A redesigned scrolling screen moves from
  `SingleChildScrollView`/`ListView` under a fixed or custom header to a
  `CustomScrollView` with `LargeTitleHeader` or `MinimalSliverBar` first. A custom
  gradient container used as a header is deleted, not restyled.
- **Bottom padding.** On iOS the body extends behind the bar. End header scroll views
  with `ChromeScrollEnd`; anything else pads by `MediaQuery.paddingOf(context).bottom`
  (or `SafeArea`). A hardcoded bottom padding hides the last row under the bar. Check
  the scrolled-to-end shot. A tab this redesign doesn't touch keeps its own padding:
  pass `extendBehindBar: false` while it's showing (for example
  `extendBehindBar: index != settingsIndex`) so it stops above the bar, and say so.
- **Search.** A search action on a list screen becomes `HeaderSearchField` under the
  title (same behavior: `onTap` still opens the search screen). Moving search into the
  tab bar is a navigation change.
- **Page color.** The soft edge fades into the scaffold background. A screen that
  paints its own background passes it as the header's `backgroundColor`.
- **App bar theme.** Leave `AppBarTheme.backgroundColor` unset (theming.md) so Material
  bars can shift tone when scrolled under.
- **One header owner** (tell 36): the shell owns only the tab bar; each tab page owns its
  `Scaffold` and header.
- **Snack bars** use `SnackBarBehavior.floating` so they sit above the bar.
- **Glass only on chrome**: tab bar, top bar, bar buttons. Never on cards, rows, or
  content (tell 9).
- **Text scaling**: tab labels clamp at 1.3x like the system bar; content never clamps.
- **Contrast**: the glass tint stays at alpha 0.72 or more so labels, even primary-colored
  ones, keep 4.5:1 over black or white content. Look at the scrolled shots in light and dark.
- **Shots**: each header at rest *and* scrolled, on iPhone and Android, light and dark
  (the shot budget in screenshots.md covers this).

## Failure modes

- **Last row under the bar**: floating bar added, list still pads a fixed amount.
- **A hard band under the iOS bar**: a blurred, tinted rectangle with a straight bottom
  edge (`CupertinoSliverNavigationBar`'s own background, or a `BackdropFilter` in
  `flexibleSpace`). Current iOS apps show a soft fade with no edge: `ScrollEdgeFade`.
- **Header resting half-collapsed with no title**: no snapping, or a list only a little
  taller than the screen. `LargeTitleHeader` snaps; `ChromeScrollEnd` adds the room.
- **A blur seam through a row**: text sharp below a line and blurred above it, where
  one blur band ends. Keep `ScrollEdgeFade`'s small steps; don't cut it to one or two
  bands.
- **Another tab's last rows under the bar**: the restyled shell extends every tab
  behind the floating bar, including ones still padded a fixed amount. Use
  `extendBehindBar: false` for those.
- **Fade in the wrong color**: a light band at the top of a tinted page. Pass the page
  color as the header's `backgroundColor`.
- **Light bar in dark mode**: `CupertinoSliverNavigationBar` inside a `MaterialApp`
  without an explicit `backgroundColor`.
- **Bar never separates on Android**: the theme pins `AppBarTheme.backgroundColor`.
- **Gray, muddy glass**: blur without the saturation boost, or a drop shadow drawn under
  the glass and blurred into it. `GlassSurface` draws its shadow outside the shape only.
- **CupertinoTabScaffold in a Material app**: second set of headers, theme mismatch.
- **Glass everywhere**: blur on cards and sheets as well as the bars; slow and muddy.
- **Two brand colors**: the bar restyled with a new seed while the rest of the app keeps
  the old one. Chrome uses the app's current theme colors.
