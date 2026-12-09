# Navigation (Flutter)

The navigation rules for the suite: how to write a Nav Read, which container to use for
which job, and the Flutter mechanics (go_router or Navigator, shell routes, back
behavior on both platforms). Used by `flutter-nav-plan` (owns it), `flutter-mobile-app-ui-design` (light
version inline), and the redesign skills (which must not break it).

## Contents
- [The Nav Read](#the-nav-read)
- [Container decision tree](#container-decision-tree)
- [Hard rules](#hard-rules)
- [Router mechanics](#router-mechanics)
- [Back behavior: iOS swipe and Android predictive back](#back-behavior-ios-swipe-and-android-predictive-back)
- [Adaptive layouts (tablet, foldable, desktop)](#adaptive-layouts-tablet-foldable-desktop)
- [Worked Nav Reads](#worked-nav-reads)

## The Nav Read

Write it before any navigation code and store it in `MOBILE-DESIGN.md`. It doubles as
the route table.

```
NAV READ
top-level (NavigationBar, 3 tabs): Today /today · Plants /plants · Insights /insights
  Today      -> plant detail /plants/:id (push)
  Plants     -> plant detail /plants/:id (push) -> edit plant /plants/:id/edit (fullscreen)
             -> add plant /plants/new (fullscreen dialog route)
  Insights   -> (none)
account: AppBar action on Today -> /settings (push) -> /settings/notifications (push)
sheets: water now (modal bottom sheet), sort plants (modal bottom sheet)
dialogs: delete plant (confirm), delete all data (confirm)
auth/onboarding: /welcome -> /welcome/notifications (prime) -> /today   [redirect when no profile]
deep links: /plants/:id lands on detail with the Plants tab selected; back goes to /plants
android back: detail -> list -> tab root -> exit; tabs keep their own stacks
```

## Container decision tree

Evaluate in order; take the first that fits.

1. **Is it one of the app's 3-5 primary, peer destinations the user switches between
   all day?** → `NavigationBar` (phone) / `NavigationRail` (wide). Each tab keeps its own
   stack and scroll position (`StatefulShellRoute.indexedStack`). Fewer than 3 real
   destinations: no tab bar at all.
2. **Drill-down into one item or a sub-area?** → Push a route (`MaterialPageRoute` /
   `context.push`). Gets the platform transition, iOS swipe-back, and predictive back.
3. **Creating or editing something with several fields, which can be abandoned?** →
   Full-screen dialog route (`fullscreenDialog: true`): close (X) on the leading side,
   Save action, confirm discard if dirty.
4. **A short, contextual task or a choice list tied to the current screen (sort, share,
   quick actions, a 1-2 field edit)?** → `showModalBottomSheet(showDragHandle: true,
   useSafeArea: true)`. Use `isScrollControlled: true` for taller content.
5. **Confirming a destructive or irreversible action?** → `showAdaptiveDialog` with an
   `AlertDialog.adaptive` (Cupertino-styled on iOS). Dialogs are only for this, plus
   rare blocking errors.
6. **Switching between sibling views of the same content (Upcoming / Done)?** →
   `TabBar` under the `AppBar`, or a `SegmentedButton` /
   `CupertinoSlidingSegmentedControl` for 2-3 filters.
7. **6+ destinations or rarely used areas (help, legal, admin)?** → A settings or
   account screen reached from an `AppBar` action; a `NavigationDrawer` only for apps
   with many peer sections (email-style), never as the main nav of a consumer app.

## Hard rules

- **Tabs from destinations, not a template.** No default Home/Search/+/Alerts/Profile
  bar (tell 32). Settings and Log out are not tabs (tell 33).
- **No center-docked FAB as a tab.** The primary creation action lives where the user
  is: a FAB on the one tab where creation happens, an `AppBar` action, or an inline
  button on the list.
- **One header owner per visible screen** (tell 36). The shell `Scaffold` holds only the
  `NavigationBar`; each tab's root page owns its `AppBar`.
- **Platform transitions by default** (tell 34). `PageRouteBuilder` with a custom
  transition only for a deliberate moment (fullscreen media, a signature transition),
  and keep `CupertinoPageRoute` semantics for anything the user might swipe back from.
- **Back is never trapped** (tell 37). `PopScope(canPop: false)` only for unsaved
  changes, and then `onPopInvokedWithResult` shows the discard confirmation.
- **Deep links land with context.** A deep-linked detail screen shows the right tab
  selected and a back affordance that goes to the list, not out of the app.
- **Typed routes where the project allows.** With go_router, define route paths as
  constants or use `go_router_builder`; avoid ad-hoc string paths scattered in widgets.
- **The bar itself:** current platform chrome from `platform-chrome.md` (tell 54):
  `AdaptiveTabShell` gives a floating glass capsule on iOS and a short Material 3
  `NavigationBar` on Android (never `BottomNavigationBar`, tell 15), outlined icons for
  unselected and filled for selected destinations, short labels always shown, colors
  from the theme. `CupertinoTabScaffold` only when the whole app is Cupertino.

## Router mechanics

**Sniff first.** If the project uses `Navigator` 1.0, `auto_route`, or `beamer`, keep it;
these rules are about structure, not about migrating routers. Propose a router
migration only inside `flutter-redesign-app`, approval-gated.

**go_router (default for new apps)** - tabs with preserved stacks:

```dart
// file: lib/navigation/router_example.dart
import 'package:flutter/material.dart';

/// Shape of a tabbed app with go_router (pseudocode in comments to avoid a package
/// dependency in this reference):
///
///   final router = GoRouter(
///     initialLocation: '/today',
///     redirect: (context, state) => !hasProfile && !state.matchedLocation.startsWith('/welcome')
///         ? '/welcome' : null,
///     routes: [
///       GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
///       StatefulShellRoute.indexedStack(
///         builder: (context, state, shell) => AppShell(shell: shell),
///         branches: [
///           StatefulShellBranch(routes: [GoRoute(path: '/today', builder: ...)]),
///           StatefulShellBranch(routes: [
///             GoRoute(path: '/plants', builder: ..., routes: [
///               GoRoute(path: ':id', builder: ...),          // push = drill-down
///             ]),
///           ]),
///           StatefulShellBranch(routes: [GoRoute(path: '/insights', builder: ...)]),
///         ],
///       ),
///       GoRoute(path: '/plants/new', pageBuilder: (_, __) =>
///           const MaterialPage(fullscreenDialog: true, child: AddPlantScreen())),
///     ],
///   );
///
/// The shell owns only the NavigationBar; each branch's root page owns its AppBar.
/// This minimal shell is Material-only; for apps that ship on iOS use
/// `AdaptiveTabShell` from platform-chrome.md (floating glass bar on iOS).
class AppShellExample extends StatelessWidget {
  const AppShellExample({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required this.child,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onSelect,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_florist_outlined),
            selectedIcon: Icon(Icons.local_florist),
            label: 'Plants',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}
```

With go_router, `AppShell` maps `currentIndex` to `shell.currentIndex` and `onSelect`
to `shell.goBranch(i, initialLocation: i == shell.currentIndex)` (tapping the active
tab returns to its root).

**Navigator 1.0 (existing apps)** - an `IndexedStack` of per-tab `Navigator`s preserves
stacks; `MaterialPageRoute(fullscreenDialog: true)` for creation flows; named routes are
acceptable if already in use.

**Onboarding / auth** - a router `redirect` (or a top-level switch between two route
trees), never `if (!seen) return Onboarding()` inside a screen's build (tell 38).

## Back behavior: iOS swipe and Android predictive back

- `MaterialPageRoute` uses the Cupertino transition on iOS, including the edge
  swipe-back gesture. A custom `PageRouteBuilder` loses it (tell 34).
- Android 14+ predictive back animates the outgoing route while the user drags. Enable
  it with `PredictiveBackPageTransitionsBuilder` in `pageTransitionsTheme`
  (theming.md) and `android:enableOnBackInvokedCallback="true"` in the manifest when the
  project targets it.
- `WillPopScope` is deprecated and breaks predictive back; `PopScope` replaces it
  (tell 37).
- The `AppBar` back button is implied automatically and uses the platform icon
  (`Icons.adaptive.arrow_back`). Do not draw your own (tell 35).
- Modal bottom sheets close on back and on drag down; full-screen dialog routes close on
  back, with a discard confirmation when there are unsaved edits.

## Adaptive layouts (tablet, foldable, desktop)

Phones are the default target; do not break wider screens. Switch on
`MediaQuery.sizeOf(context).width` (or `LayoutBuilder`) with Material window classes:
compact < 600 (NavigationBar), medium 600-839 (NavigationRail), expanded >= 840
(NavigationRail extended, or list-detail side by side). Constrain reading width with
`ConstrainedBox(maxWidth: 640)` on text-heavy screens instead of stretching lines across
a tablet.

## Worked Nav Reads

**Habit tracker (utility, 2-3 destinations):**
`top-level: Today /today · History /history` (2 tabs is fine as a `SegmentedButton` on
one screen instead of a tab bar) · add habit = fullscreen dialog · habit detail = push ·
settings = AppBar action on Today · delete = confirm dialog.

**Marketplace (e-commerce, 4 destinations):**
`top-level: Shop /shop · Search /search · Cart /cart · Account /account` · product =
push from Shop and Search · checkout = full-screen flow pushed from Cart, back steps
through it · filters = bottom sheet (`isScrollControlled`) · order detail = push from
Account.

**Field-ops tool (pro, dense, tablet-first):**
expanded width: `NavigationRail` with Jobs · Map · Inventory · Team; Jobs is list-detail
side by side; compact width collapses to `NavigationBar` with the same destinations and
push-based detail.
