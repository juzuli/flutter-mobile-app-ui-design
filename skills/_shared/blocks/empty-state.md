---
block: empty-state
archetype: composed empty / zero-data / first-run state
use-when: a list or dashboard has no content yet, a search has no results, a filter excludes everything
tells-avoided: [1, 26, 31, 42, 47]
dials: EXPRESSION 1-8, DENSITY any
---

# Composed empty state

## Structure
- Centered (the one place centered composition is right), with generous padding.
- One quiet visual: an `Icon` at 48 in `onSurfaceVariant`, or a single illustration if
  the brand has them. No emoji, no stock "empty box" clip art.
- Title (`titleMedium`): what is empty, plainly. "No plants yet", "No results for
  'fern'".
- One line (`bodyMedium`, `onSurfaceVariant`): what to do and why it is worth doing.
- One action that fills the state: `FilledButton` for first-run ("Add a plant"),
  `TextButton` for recoverable cases ("Clear filters").
- Search/filter empties say what was searched and offer the undo, not the create.

## Code

```dart
// file: lib/blocks/empty_state.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(height: AppSpace.lg),
              Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: AppSpace.sm),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpace.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

The `SingleChildScrollView` keeps it from overflowing at large text or in landscape.

## Checks
- Exactly one action; it is the thing that fills the state.
- Copy is specific (names the object), no exclamation marks, no "Oops".
- Large-text shot: no overflow.
