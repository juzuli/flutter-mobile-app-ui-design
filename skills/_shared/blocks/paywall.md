---
block: paywall
archetype: subscription / upgrade screen
use-when: selling a subscription, a one-time unlock, or a plan upgrade
tells-avoided: [2, 8, 10, 39, 41, 42]
dials: EXPRESSION 3-8, DENSITY 3-5
---

# Honest paywall

## Rules (trust and store review)
- **Price, period, and what renews are unmissable**: the billed amount and interval in
  body text next to the selected plan, not only a per-week breakdown in tiny type.
- **Trial terms in plain words**: when the trial ends, what it costs after, how to
  cancel.
- **Restore purchases** is visible (a `TextButton`), plus links to Terms and Privacy.
- **Close is always available** (a close button in the AppBar), unless the store's own
  rules for a hard paywall apply and the user has been told before.
- No fake urgency (countdown timers), no pre-selected most-expensive plan without
  saying so, no confirm-shaming ("No thanks, I like dead plants").

## Structure
- Close button (AppBar leading `CloseButton`) and title.
- 3-4 concrete benefits as a plain list (`ListTile` with a check icon or none), stated
  as outcomes ("Reminders for unlimited plants"), not adjectives.
- Plan choice: 2-3 options as selectable tiles (`RadioListTile`/`ListTile` with
  `selected`, highlighted with `primaryContainer`), each showing total price and period.
  One "best value" badge at most, and only if true.
- Footer: full-width `FilledButton` with the exact action ("Start 7-day free trial"),
  then one line of terms (`bodySmall`), then Restore · Terms · Privacy.

## Code (plan tile)

```dart
// file: lib/blocks/plan_tile.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class PlanTile extends StatelessWidget {
  const PlanTile({
    super.key,
    required this.title,
    required this.price,
    required this.detail,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String price; // e.g. "$29.99 / year"
  final String detail; // e.g. "Billed yearly after a 7-day free trial"
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: selected ? colors.primary : colors.outlineVariant, width: selected ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(child: Text(title, style: theme.textTheme.titleMedium)),
                          if (badge != null) ...[
                            const SizedBox(width: AppSpace.sm),
                            Badge(label: Text(badge!)),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(detail, style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Text(
                  price,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

## Checks
- Total price and period visible for every plan without scrolling on a small phone.
- Restore, Terms, Privacy present; close present.
- Exactly one primary action; its label states what happens (trial vs. charge).
