---
block: onboarding
archetype: first-run flow, permission priming
use-when: the app needs information, a permission, or a demonstration before it is useful
tells-avoided: [1, 2, 38, 39, 40, 42]
dials: EXPRESSION 2-8, MOTION 2-6
---

# Value-first onboarding

## Rule
Every onboarding screen earns its place by doing one of three jobs, or it is cut:
1. **Show the value** with the real UI (a pre-filled example the user can touch), not
   an illustration and a slogan.
2. **Ask a question that personalizes** what comes next (how many plants, which
   reminders), and use the answer immediately.
3. **Prime a permission** at the moment it makes sense, then request it.

If none apply, there is no onboarding: open on the empty state of the main screen with
its one action.

## Structure
- A router-level redirect or separate route stack (navigation.md), not a flag checked
  inside a screen's build (tell 38).
- 1-3 screens. A progress indicator only when there are 3. Back works. "Skip" exists
  only when skipping leaves the app usable.
- Primary button at the bottom (thumb zone), safe-area-aware; one action per screen.
- Copy: plain, specific, no exclamation marks, no "Let's get started! 🎉" (tell 42).

## Permission prime (pattern)

Never request a permission at cold start or in `initState`. Show a prime screen or
sheet at the moment of intent, then call the plugin's request:

| Permission | Ask when |
|---|---|
| Notifications | after the first value moment (first plant added with a schedule) |
| Location | when the user taps a location-dependent feature |
| Camera / photos | when the user starts a capture or upload |
| Contacts | when the user opens an invite/share flow |

```dart
// file: lib/blocks/permission_prime.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Explains a permission in the user's terms right before the system prompt.
/// [onAllow] should call the platform request (e.g. a notifications plugin);
/// [onNotNow] must leave the app fully usable.
class PermissionPrimeSheet extends StatelessWidget {
  const PermissionPrimeSheet({
    super.key,
    required this.icon,
    required this.title,
    required this.reason,
    required this.onAllow,
    required this.onNotNow,
  });

  final IconData icon;
  final String title;
  final String reason;
  final VoidCallback onAllow;
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl, 0, AppSpace.xl, AppSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icon, size: 40, color: theme.colorScheme.primary),
            const SizedBox(height: AppSpace.lg),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.sm),
            Text(
              reason,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.xl),
            FilledButton(onPressed: onAllow, child: const Text('Turn on reminders')),
            const SizedBox(height: AppSpace.sm),
            TextButton(onPressed: onNotNow, child: const Text('Not now')),
          ],
        ),
      ),
    );
  }
}

// Shown with: showModalBottomSheet(context: context, showDragHandle: true,
//   builder: (_) => PermissionPrimeSheet(...));
```

## Checks
- Count the screens and name each one's job; cut any without one.
- No permission request before the moment of intent; "Not now" works.
- No three-slide `PageView` of illustrations with dots (tell 40).
