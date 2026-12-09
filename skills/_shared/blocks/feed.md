---
block: feed
archetype: list of objects (plants, tasks, orders, posts, transactions) with states
use-when: a tab root or screen whose job is "show me my things and what needs attention"
tells-avoided: [3, 4, 5, 6, 8, 10, 17, 19, 39, 46, 47]
dials: EXPRESSION 2-7, DENSITY 3-7
---

# Object list / feed

## Structure
- `AppBar` or `SliverAppBar.medium` owns the title. Primary create action: a FAB on this
  tab, or an `AppBar` action, not a center-docked FAB on every tab.
- **Lead with what needs attention, not with greetings or stat tiles.** If something is
  due, show that group first ("Needs water today" before "All plants"). One hero
  summary line or metric is allowed if it drives action; three equal stat tiles are not
  (tell 8).
- Rows are `ListTile`s (or a custom row with the same rhythm), separated by dividers or
  spacing: title (`titleMedium`/default), one line of meta (`bodyMedium`,
  `onSurfaceVariant`), optional trailing status. Status is text plus at most one small
  colored indicator, using `error`/`AppColors.warning`/`AppColors.success` roles.
- **Identity and a focal point** at EXPRESSION 5+: a photo or monogram leads each row
  (`Avatar`), and a hero block with the one figure that drives action can open the list
  (`HeroBlock`). Both, with chat-list rows, profiles, and media grids, are in
  `../references/body-patterns.md`.
- **Cards only when each item is a rich, discrete object** (a photo-led product, a
  post); then `Card` from the theme (tone, not shadow), consistent height, the whole
  card tappable via `InkWell` inside the card.
- Unbounded data: `ListView.builder`/`.separated` or `SliverList` (tell 17).
- Full state cycle: skeleton rows → data / empty (empty-state block) / error with retry;
  `RefreshIndicator.adaptive` when data comes from anywhere but local memory.
- Bottom padding includes `MediaQuery.paddingOf(context).bottom` (and the FAB's height
  if a FAB overlaps the last row).

## Code (a row with real hierarchy)

```dart
// file: lib/blocks/object_row.dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum DueStatus { overdue, today, soon, later }

class ObjectRow extends StatelessWidget {
  const ObjectRow({
    super.key,
    required this.title,
    required this.meta,
    required this.status,
    required this.statusLabel,
    required this.onTap,
    this.leading,
  });

  final String title;
  final String meta;
  final DueStatus status;
  final String statusLabel;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final app = Theme.of(context).extension<AppColors>()!;
    final statusColor = switch (status) {
      DueStatus.overdue => colors.error,
      DueStatus.today => app.warning,
      DueStatus.soon => colors.onSurfaceVariant,
      DueStatus.later => colors.onSurfaceVariant,
    };
    return ListTile(
      leading: leading,
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        statusLabel,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: statusColor),
      ),
      onTap: onTap,
    );
  }
}
```

For the screen around it, use the state-cycle skeleton (`skeletons.md`,
`ExampleListScreen`) and group sections with `SectionHeader`.

## Checks
- First thing on screen is content or what needs attention, not a greeting.
- No per-row card/shadow/tinted chip unless items are rich discrete objects.
- Builder-based list; refresh on networked data; error and empty states exist.
- Status color comes from roles and is backed by text (color is never the only signal).
