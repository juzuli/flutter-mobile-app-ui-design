---
name: flutter-nav-plan
description: Plan or restructure a Flutter app's navigation before writing code - produces a Nav Read (top-level destinations, which flows are pushes vs bottom sheets vs full-screen dialogs vs confirm dialogs, back and predictive-back behavior, deep links, onboarding/auth gating) and a route table for go_router or the project's existing router, saved to MOBILE-DESIGN.md. Use when starting a new Flutter app, adding a major feature area, deciding tabs vs drawer vs rail, untangling confusing back behavior or nested Scaffolds, or when the user asks how screens should connect, what the bottom navigation should be, or for an information architecture / navigation / routing plan. Planning only; code changes to an existing app's navigation go through flutter-redesign-app after approval.
---

# flutter-nav-plan: Structure Before Screens

Navigation is the part of an app that is most expensive to change later and the part
generated apps most often get from a template. This skill decides it on purpose. Part of
the flutter-mobile-app-ui-design suite.

Read in full first: `../_shared/references/navigation.md` (Nav Read format, container
decision tree, hard rules, router mechanics, back behavior, adaptive layouts, worked
examples). Also `../flutter-mobile-app-ui-design/SKILL.md` section 0 (App Read).

## Flow

1. **Sniff.** Router (go_router / auto_route / Navigator 1.0 / none yet), current routes,
   tab structure, where `Navigator.push`/`context.go` calls live, `PopScope`/`WillPopScope`
   usage, deep-link config, onboarding/auth gating, `MOBILE-DESIGN.md`.
2. **Current Nav Read** (existing apps): reconstruct what the app does today in Nav Read
   format, including problems found (template tab bar, settings tab, nested Scaffolds,
   custom fade routes, trapped back, onboarding-as-state) with tell numbers.
3. **Inputs.** The App Read (one line), the list of features/screens, which tasks users
   do most often, and target platforms/form factors. Ask one question only if the
   top-level destinations genuinely cannot be inferred.
4. **Decide.** Walk every screen and flow through the container decision tree. Pick 3-5
   top-level destinations (or none), decide where the primary creation action lives,
   where settings/account live, what each flow's container is, and how back behaves at
   every level, including deep-link entry.
5. **Output** (in the reply and in `MOBILE-DESIGN.md` under "Nav Read"):
   - the proposed Nav Read block
   - a route table: path · screen widget · container (tab root / push / full-screen
     dialog / sheet / dialog) · back target
   - for existing apps, a diff: what moves, what is removed, what stays, and the user-
     visible consequences (a tab disappears, settings moves behind a profile button)
   - router notes: for go_router, the `StatefulShellRoute.indexedStack` branches and
     redirects; for Navigator 1.0, the per-tab navigator structure
   - wide-screen behavior (NavigationRail / list-detail thresholds) if tablets matter
6. **Check** the plan against navigation.md's hard rules and list each as satisfied.
7. **Implement only after approval.**
   - New app (no screens yet): implement the router skeleton and empty screens after the
     user approves the plan, then hand screen design to `flutter-mobile-app-ui-design`.
   - Existing app: hand the approved plan to `flutter-redesign-app` (phase 2), which
     owns navigation changes and their risk governor. Do not restructure an existing
     app's navigation from this skill.

## Rules

- Destinations come from what users do, not from a template; "Home/Search/+/Alerts/
  Profile" needs a reason for every item.
- Never propose a router migration as a side effect. If the project uses Navigator 1.0,
  plan within it unless the user asks to migrate.
- Keep route names and deep-link paths stable for existing apps unless the plan states
  the migration and redirects.
- Every flow states its back behavior on both iOS (swipe) and Android (system/predictive
  back).
