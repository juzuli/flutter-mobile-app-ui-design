# Skeletons (canonical Flutter code)

Small, proven implementations of the patterns generated Flutter code most often gets
wrong. Copy and adapt them instead of improvising; each one exists because the
improvised version has a named failure mode. All `// file:` blocks compile against
Flutter 3.47 together with `theming.md`'s theme files (they import
`../theme/tokens.dart` and `../theme/context_ext.dart`).

## Contents
- [Reduced motion helper](#reduced-motion-helper)
- [Pressable (custom tappable surface)](#pressable-custom-tappable-surface)
- [Skeleton loading](#skeleton-loading)
- [The full state cycle](#the-full-state-cycle)
- [Keyboard-safe form](#keyboard-safe-form)
- [Large-title list screen](#large-title-list-screen)
- [Section header](#section-header)
- [Named failure modes](#named-failure-modes)

## Reduced motion helper

```dart
// file: lib/widgets/motion.dart
import 'package:flutter/widgets.dart';

/// Returns [duration], or zero when the user asked the OS to reduce motion.
/// Use for every non-essential animation (tell 50).
Duration motion(BuildContext context, Duration duration) {
  return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
```

## Pressable (custom tappable surface)

For tappable things that are not a `ListTile`, `Card`, or button: a product tile, a
media card, a big stat. Gives a visible ripple (the color lives on `Material`, so the ink
is not hidden - tell 45), a subtle press scale that respects reduced motion, focus and
keyboard activation, and button semantics (tell 44).

```dart
// file: lib/widgets/pressable.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'motion.dart';

class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.semanticLabel,
    this.color,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.md)),
    this.pressedScale = 0.98,
  });

  final VoidCallback? onTap;
  final Widget child;
  final String? semanticLabel;
  final Color? color;
  final BorderRadius borderRadius;
  final double pressedScale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.surfaceContainerLow;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1,
        duration: motion(context, AppMotion.fast),
        curve: AppMotion.standard,
        child: Material(
          color: color,
          borderRadius: widget.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: _setPressed,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
```

## Skeleton loading

Content screens load with placeholders shaped like the content, not a centered spinner
(tell 46). No shimmer package needed; the pulse stops under reduced motion.

```dart
// file: lib/widgets/skeleton.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, required this.height, this.radius = AppRadius.sm});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Pulses its child's opacity while loading. Static under reduced motion.
class SkeletonPulse extends StatefulWidget {
  const SkeletonPulse({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.55,
    upperBound: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _controller, child: widget.child);
  }
}

/// A list-row-shaped placeholder; mirror the real row's geometry.
class SkeletonListTile extends StatelessWidget {
  const SkeletonListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpace.screen, vertical: AppSpace.md),
      child: Row(
        children: [
          SkeletonBox(width: 40, height: 40, radius: AppRadius.sm),
          SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 140, height: 14),
                SizedBox(height: AppSpace.sm),
                SkeletonBox(width: 90, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

## The full state cycle

Every data screen handles loading, data, empty, error, and refresh (tell 47). Whatever
the state library (Riverpod `AsyncValue`, Bloc states, `FutureBuilder`), the screen's
body is a `switch` over those cases. This version uses a sealed class so the compiler
enforces that every case is drawn.

```dart
// file: lib/screens/example_list_screen.dart
import 'package:flutter/material.dart';

import '../theme/context_ext.dart';
import '../theme/tokens.dart';
import '../widgets/skeleton.dart';

sealed class LoadState<T> {
  const LoadState();
}

class Loading<T> extends LoadState<T> {
  const Loading();
}

class Loaded<T> extends LoadState<T> {
  const Loaded(this.items);
  final List<T> items;
}

class Failed<T> extends LoadState<T> {
  const Failed(this.message);
  final String message;
}

class ExampleListScreen extends StatelessWidget {
  const ExampleListScreen({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.onRetry,
    required this.onCreate,
  });

  final LoadState<String> state;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(title: const Text('Plants')),
      body: switch (state) {
        Loading() => SkeletonPulse(
            child: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 8,
              itemBuilder: (_, __) => const SkeletonListTile(),
            ),
          ),
        Failed(:final message) => _Message(
            icon: Icons.cloud_off_outlined,
            title: 'Couldn\'t load your plants',
            body: message,
            action: FilledButton.tonal(onPressed: onRetry, child: const Text('Try again')),
          ),
        Loaded(:final items) when items.isEmpty => _Message(
            icon: Icons.local_florist_outlined,
            title: 'No plants yet',
            body: 'Add your first plant to start a watering schedule.',
            action: FilledButton(onPressed: onCreate, child: const Text('Add a plant')),
          ),
        Loaded(:final items) => RefreshIndicator.adaptive(
            onRefresh: onRefresh,
            child: ListView.separated(
              padding: EdgeInsets.only(bottom: bottomInset + AppSpace.lg),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(indent: AppSpace.screen),
              itemBuilder: (context, i) => ListTile(title: Text(items[i])),
            ),
          ),
      },
    );
  }
}

/// Centered composition is correct here: empty and error states, not data screens.
class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.body, required this.action});

  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: context.colors.onSurfaceVariant),
            const SizedBox(height: AppSpace.lg),
            Text(title, style: context.text.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.sm),
            Text(
              body,
              style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.xl),
            action,
          ],
        ),
      ),
    );
  }
}
```

## Keyboard-safe form

Labels above or floating (never placeholder-only), the right keyboard and autofill hints
on every field, `next`/`done` actions, validation messages below fields, and a submit
button that **stays visible with the keyboard open** (tell 24, 43). The trick: the
button is in the `body` below an `Expanded` scroll view. With the default
`resizeToAvoidBottomInset: true` the body shrinks above the keyboard, so the button
rides on top of it. (`Scaffold.bottomNavigationBar` does *not* move with the keyboard.)

```dart
// file: lib/screens/example_form_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/tokens.dart';

class ExampleFormScreen extends StatefulWidget {
  const ExampleFormScreen({super.key, required this.onSave});

  final Future<void> Function(String name, int intervalDays) onSave;

  @override
  State<ExampleFormScreen> createState() => _ExampleFormScreenState();
}

class _ExampleFormScreenState extends State<ExampleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _interval = TextEditingController(text: '7');
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _interval.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(_name.text.trim(), int.parse(_interval.text));
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New plant')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpace.screen),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(labelText: 'Name'),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Give the plant a name' : null,
                    ),
                    const SizedBox(height: AppSpace.lg),
                    TextFormField(
                      controller: _interval,
                      decoration: const InputDecoration(
                        labelText: 'Water every',
                        suffixText: 'days',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n < 1) ? 'Enter a number of days' : null;
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.sm, AppSpace.screen, AppSpace.lg),
                child: FilledButton(
                  // Full width is a per-screen choice: footer CTAs yes, buttons in rows no.
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Save plant'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

For sign-in and sign-up forms wrap the fields in `AutofillGroup` and set
`autofillHints` (`AutofillHints.email`, `.password`, `.newPassword`, `.name`,
`.telephoneNumber`) plus the matching `keyboardType` - see `../blocks/auth-form.md`.

## Large-title list screen

The header owns the title and the top inset; `ChromeScrollEnd` owns the bottom inset
(tells 18, 27, 30). Use `LargeTitleHeader` from platform-chrome.md, which picks the
platform form from the theme: on iOS a large title over a soft scroll-edge fade that
snaps open or closed, on Android `SliverAppBar.medium`. Do not use
`CupertinoSliverNavigationBar` for this: once scrolled, its background is a blurred band
with a hard bottom edge, the pre-iOS 26 look. For bar actions (glass buttons on iOS),
pass them to `LargeTitleHeader` or `MinimalSliverBar`.

```dart
// file: lib/screens/example_large_title_screen.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/app_chrome.dart';

/// A plain large-title list: the header first, ChromeScrollEnd last.
class ExampleLargeTitleScreen extends StatelessWidget {
  const ExampleLargeTitleScreen({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const LargeTitleHeader(title: 'Plants'),
          SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(indent: AppSpace.screen),
            itemBuilder: (context, i) => ListTile(title: Text(items[i])),
          ),
          const ChromeScrollEnd(),
        ],
      ),
    );
  }
}
```

## Section header

```dart
// file: lib/widgets/section_header.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Header for a group of list rows (settings sections, grouped lists).
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.xl, AppSpace.screen, AppSpace.sm),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
        ),
      ),
    );
  }
}
```

## Named failure modes

What generated Flutter code does wrong around these skeletons; each one is a reason
the skeleton looks the way it does.

- **Ink under paint** - `InkWell(child: Container(color: ...))`: the ripple is drawn on
  the nearest `Material` *below* the container and is never seen. Put the color on
  `Material`/`Ink` (Pressable) or use `Card`/`ListTile`.
- **Spinner that never settles** - a `CircularProgressIndicator` left in a tree makes
  `pumpAndSettle` time out in tests and burns frames forever if the future never
  resolves. Only show it while work is actually in flight.
- **Controller leaks** - `TextEditingController`/`AnimationController` created in
  `build` or never disposed. Create in state, dispose in `dispose`.
- **`setState` after `await` without `mounted`** - crashes when the user leaves mid
  request. Check `mounted` after every `await` that touches state or context.
- **Keyboard covering submit** - `resizeToAvoidBottomInset: false` or a button in
  `bottomNavigationBar`. Use the form skeleton's body layout.
- **Global text-scale clamp** - `MediaQuery(data: ...copyWith(textScaler:
  TextScaler.noScaling))` at the app root to hide overflow. Fix the overflow
  (`Expanded`, `maxLines`, wrapping layouts) instead.
- **`MediaQuery.of(context)` for one field** - rebuilds on every inset/keyboard change.
  Use `MediaQuery.sizeOf`, `paddingOf`, `viewInsetsOf`, `disableAnimationsOf`.
- **Opacity animation via `Opacity` + `setState`** - rebuilds and re-layers every frame.
  Use `FadeTransition`/`AnimatedOpacity`; for list items prefer no entrance animation.
