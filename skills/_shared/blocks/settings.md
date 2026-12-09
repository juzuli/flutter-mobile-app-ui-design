---
block: settings
archetype: grouped settings / preferences / account screen
use-when: any screen of toggles, choices, and account actions
tells-avoided: [3, 4, 6, 19, 25, 41, 51, 52, 53]
dials: EXPRESSION 1-7, DENSITY 3-6
---

# Grouped settings

## Structure
- `AppBar` (or `SliverAppBar.medium`) owns the title "Settings". No subtitle like
  "Customize your experience".
- Sections with short headers (`SectionHeader`): e.g. Reminders · Display · Data ·
  About. Order by frequency of use; account and destructive actions last.
- Rows are `ListTile`s on the screen surface, separated by whitespace between sections
  (dividers optional). No per-row cards, no tinted icon chips. Leading icons optional;
  if used, plain `Icon` in `onSurfaceVariant`, same for every row.
- Toggle rows: `SwitchListTile.adaptive` - the whole row toggles, **no chevron**.
- Choice rows: `ListTile` with the current value as `subtitle` (or trailing text) and a
  chevron only if it pushes a screen; a short choice list opens a bottom sheet instead.
- Destructive rows last, text in `colorScheme.error`, confirmed with a dialog that names
  the consequence. Log out is a plain row, not a gradient button.
- Every toggle is wired to real state that something reads (tell 51). If the feature
  does not exist yet, the row does not ship.
- Version/build info: `bodySmall` in `onSurfaceVariant` at the very bottom, optional.

## Code (Material posture)

```dart
// file: lib/blocks/settings_block.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/section_header.dart';

class SettingsBlock extends StatelessWidget {
  const SettingsBlock({
    super.key,
    required this.remindersOn,
    required this.onRemindersChanged,
    required this.reminderTime,
    required this.onPickReminderTime,
    required this.onDeleteAllData,
    required this.onSignOut,
  });

  final bool remindersOn;
  final ValueChanged<bool> onRemindersChanged;
  final String reminderTime;
  final VoidCallback onPickReminderTime;
  final Future<void> Function() onDeleteAllData;
  final VoidCallback onSignOut;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: const Text('Delete all data?'),
        content: const Text('Your plants, watering history, and reminders will be removed from this device. This can\'t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) await onDeleteAllData();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: EdgeInsets.only(bottom: bottomInset + AppSpace.xl),
        children: [
          const SectionHeader('Reminders'),
          SwitchListTile.adaptive(
            title: const Text('Watering reminders'),
            subtitle: const Text('A notification on days a plant needs water'),
            value: remindersOn,
            onChanged: onRemindersChanged,
          ),
          ListTile(
            title: const Text('Reminder time'),
            subtitle: Text(reminderTime),
            enabled: remindersOn,
            onTap: onPickReminderTime,
          ),
          const SectionHeader('Account'),
          ListTile(
            title: const Text('Sign out'),
            onTap: onSignOut,
          ),
          ListTile(
            title: Text('Delete all data', style: TextStyle(color: colors.error)),
            onTap: () => _confirmDelete(context),
          ),
        ],
      ),
    );
  }
}
```

## Variant (iOS posture)

Use `CupertinoListSection.insetGrouped` with `CupertinoListTile` rows and
`CupertinoSwitch` trailing on a `CupertinoColors.systemGroupedBackground` page, or keep
the Material structure with `.adaptive` controls when posture is unified-brand. Do not
mix the two styles in one app.

## Checks
- No chevron on any row with a switch; chevrons only on rows that push.
- Zero `Card`/decorated `Container` wrappers around rows; zero inline colors.
- Every switch's value comes from app state that some other file reads.
- Destructive row last, error color, confirmation names the consequence.
- Shot at 1.3x text: long titles wrap instead of overflowing.
