# Body patterns: content with character

Chrome stays native (platform-chrome.md); content is where an app gets its character.
This file covers the body of consumer screens: people and conversations, profiles,
media, and the focal block of a home tab. The patterns come from how WhatsApp, Telegram,
and Instagram lay out content on iOS 26/27 (recorded December 2026), translated into
Flutter built-ins. Use them at `DESIGN_EXPRESSION` 5-7 (flutter-mobile-app-ui-design section 1); below
that, the same structures with less color still apply.

## Contents
- What shipping apps do (content)
- Character without slop
- The components (code)
- Assembling screens
- Failure modes

## What shipping apps do (content)

- **Identity first.** Every row about a person, group, or object leads with a picture:
  their photo, or initials on a colored circle when there is none. The same person
  always gets the same color. Never an emoji, never a generic icon in a tinted chip.
- **Chat list rows**: a 52-56pt photo, the name in semibold, the time at the top right
  (in the accent color when there is something unread), a two-line preview in the
  secondary text color (primary text color when unread), and an unread count pill in
  the accent color, gray when the chat is muted. Mute and pin are small glyphs. Rows
  are split by a hairline that starts at the text column. No cards, no chevrons.
- **Filters** sit as a row of capsule chips under the search field, the selected one
  filled, counts in the labels.
- **Conversation**: no bar background. A glass back button, the person's photo, name,
  and presence, and the call buttons grouped in one glass capsule float over the
  conversation, which dissolves into a soft fade under them. Outgoing messages sit on
  the end side in a brand-tinted bubble, incoming ones on the start side in a neutral
  one. Runs from one sender are packed tight with the corners toward the sender squared
  off; a new sender gets more space. The time and read ticks sit inside the bubble. A
  small centered pill marks each day. The message bar is attach, a capsule field, and
  one trailing button that is the microphone while the field is empty and Send once
  there is text. The list opens at the newest message.
- **Profile**: a large centered photo, the name as the biggest type on the screen, the
  handle under it, counts as plain figures with small labels (no cards), two equal
  tonal buttons ("Edit profile", "Share profile"), then either grouped settings rows or
  a photo grid.
- **Media**: grids run edge to edge with 1-2pt gaps and portrait tiles (3:4 or taller),
  with a small count on a scrim. Feed posts are full width: an author row, the photo
  (4:5), an action row with counts, then the caption with the author's name in bold.
  Stories and highlights are a horizontal row of ringed circles with labels.
- **What they never do**: a card around every row or post, shadows on content,
  gradient banners, emoji as icons, a spinner in the middle of the screen, rows of stat
  tiles.

## Character without slop

A screen at EXPRESSION 5-7 has, around its one signature element:

- **A focal point**: the one thing to look at first. On a home or dashboard tab, a hero
  block with one figure that drives action (`HeroBlock`); on a profile, the photo and
  name; on a conversation, the newest message; on a feed, the photo.
- **Identity in rows**: `Avatar` with the photo, or a monogram on one of three tonal
  containers picked from the name. A plant, a product, a place gets its photo the same
  way.
- **Color with a job**: `primary` on the one action and on what needs attention
  (unread counts, "Today", the send button); `primaryContainer` for the hero and
  outgoing bubbles; `tertiary` as a second voice (a group sender's name). Everything
  else is surface and text roles. At EXPRESSION 6+, a scheme variant with real chroma
  (`fidelity`, `vibrant`; theming.md) so the brand reads as itself.
- **Type contrast**: one display-size figure or name against body text, one weight jump
  (w600-w700 for names and figures), tabular figures for counts and times.
- **Shape contrast**: a large radius on the hero, pills for chips, badges, and the
  message field, square photo grids, bubbles with grouped corners. Not one radius on
  everything.
- **Motion with meaning** (all through `motion()` so reduced motion turns it off): the
  progress ring fills in, the microphone turns into Send, the heart scales when liked,
  content crossfades in from its skeleton (`AnimatedSwitcher`), a tapped photo or row
  grows into its detail (`Hero`), rows and buttons press (`Pressable`, ink).

## The components (code)

Built from Flutter built-ins and the suite's tokens; they compile with `app_chrome.dart`
(platform-chrome.md), `tokens.dart` and `app_colors.dart` (theming.md), and `motion.dart`
(skeletons.md). Copy the ones a screen needs into the app.

### Avatar

```dart
// file: lib/widgets/avatar.dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A person's or group's identity in a row, header, or bubble: their photo, or a
/// monogram on a tonal color picked from their name (the same name always gets the same
/// color, so people learn it). Never an emoji, never a random `Colors.primaries` hue.
///
/// [ring] marks something new to look at (an unseen story, an unread status), drawn in
/// `primary` with a gap. [online] adds a presence dot. The row around the avatar owns
/// the semantics label, so the avatar itself is excluded.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.name,
    this.image,
    this.size = 52,
    this.ring = false,
    this.online = false,
  });

  final String name;
  final ImageProvider? image;
  final double size;
  final bool ring;
  final bool online;

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  // Stable across runs and platforms (String.hashCode is not guaranteed to be).
  static int _hash(String s) => s.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7fffffff);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tones = [
      (colors.primaryContainer, colors.onPrimaryContainer),
      (colors.secondaryContainer, colors.onSecondaryContainer),
      (colors.tertiaryContainer, colors.onTertiaryContainer),
    ];
    final (background, foreground) = tones[_hash(name) % tones.length];
    final style = (size >= 72
            ? theme.textTheme.headlineSmall
            : size >= 44
                ? theme.textTheme.titleMedium
                : theme.textTheme.labelLarge)
        ?.copyWith(color: foreground, fontWeight: FontWeight.w600);
    final monogram = ColoredBox(
      color: background,
      child: Center(
        child: Text(
          initials(name),
          style: style,
          // The circle doesn't grow with text size, so its letters don't either.
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
    final photo = image;
    Widget face = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: photo == null
            ? monogram
            : Image(
                image: photo,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => monogram,
              ),
      ),
    );
    if (ring) {
      face = DecoratedBox(
        decoration: ShapeDecoration(
          shape: CircleBorder(side: BorderSide(color: colors.primary, width: 2)),
        ),
        child: Padding(padding: const EdgeInsets.all(3), child: face),
      );
    }
    if (online) {
      final dot = size * 0.26;
      face = Stack(
        clipBehavior: Clip.none,
        children: [
          face,
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              width: dot,
              height: dot,
              decoration: ShapeDecoration(
                color: theme.extension<AppColors>()?.success ?? colors.primary,
                shape: CircleBorder(side: BorderSide(color: colors.surface, width: 2)),
              ),
            ),
          ),
        ],
      );
    }
    return ExcludeSemantics(child: face);
  }
}
```

### Chat list row and filters

```dart
// file: lib/blocks/conversation_row.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/avatar.dart';

/// One row of a chat list or inbox: avatar, name and time on the first line, a two-line
/// preview and the unread count under it. No card, no chevron: the whole row is the
/// target, rows are split by an inset divider that starts at the text column
/// ([dividerIndent]).
class ConversationRow extends StatelessWidget {
  const ConversationRow({
    super.key,
    required this.title,
    required this.preview,
    required this.time,
    required this.avatar,
    this.unread = 0,
    this.muted = false,
    this.pinned = false,
    this.onTap,
  });

  final String title;
  final String preview;
  final String time;
  final Avatar avatar;
  final int unread;
  final bool muted;
  final bool pinned;
  final VoidCallback? onTap;

  static double dividerIndent(double avatarSize) => AppSpace.screen + avatarSize + AppSpace.md;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fresh = unread > 0;
    final semantics = [
      title,
      if (fresh) '$unread unread',
      if (muted) 'muted',
      if (pinned) 'pinned',
      preview,
      time,
    ].join(', ');
    return Semantics(
      button: onTap != null,
      label: semantics,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen, vertical: AppSpace.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              avatar,
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (muted) ...[
                          const SizedBox(width: AppSpace.xs),
                          Icon(Icons.notifications_off_outlined, size: 16, color: colors.onSurfaceVariant),
                        ],
                        const SizedBox(width: AppSpace.sm),
                        Text(
                          time,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: fresh && !muted ? colors.primary : colors.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            preview,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: fresh ? colors.onSurface : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (fresh) ...[
                          const SizedBox(width: AppSpace.sm),
                          _CountBadge(count: unread, quiet: muted),
                        ] else if (pinned) ...[
                          const SizedBox(width: AppSpace.sm),
                          Icon(Icons.push_pin_outlined, size: 16, color: colors.onSurfaceVariant),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unread count: `primary` for chats that notify, a neutral tone for muted ones.
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.quiet});

  final int count;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: quiet ? colors.surfaceContainerHighest : colors.primary,
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: theme.textTheme.labelSmall?.copyWith(
          color: quiet ? colors.onSurfaceVariant : colors.onPrimary,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
      ),
    );
  }
}

/// A horizontal row of filters under the search field (All, Unread, Groups...): one
/// selected at a time, counts in the label, scrolls sideways when it doesn't fit.
class FilterChipsBar extends StatelessWidget {
  const FilterChipsBar({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
        itemCount: labels.length,
        separatorBuilder: (context, i) => const SizedBox(width: AppSpace.sm),
        itemBuilder: (context, i) => Center(
          child: ChoiceChip(
            label: Text(labels[i]),
            selected: i == selected,
            showCheckmark: false,
            shape: const StadiumBorder(),
            onSelected: (_) => onSelected(i),
          ),
        ),
      ),
    );
  }
}
```

### Message bubble and day separator

```dart
// file: lib/blocks/message_bubble.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Where a message sits in a run of messages from the same sender. Runs are tight
/// (2pt apart) with the corners toward the sender squared off; a new sender gets more
/// space. That grouping is what makes a conversation readable at a glance.
enum BubblePosition { single, first, middle, last }

enum DeliveryStatus { sending, sent, delivered, read }

/// One chat message. Outgoing messages sit on the end side in `primaryContainer`
/// (calm, long text stays readable; use `primary` / `onPrimary` for a louder,
/// iMessage-like voice), incoming on the start side in `surfaceContainerHigh`. The time
/// and delivery ticks sit inside the bubble, after the text when there is room. Bubbles
/// stop at 78% of the width so a conversation keeps its two sides.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.text,
    required this.time,
    required this.outgoing,
    this.position = BubblePosition.single,
    this.status,
    this.senderName,
  });

  final String text;
  final String time;
  final bool outgoing;
  final BubblePosition position;

  /// Delivery state of an outgoing message.
  final DeliveryStatus? status;

  /// In a group, the sender's name on the first message of their run.
  final String? senderName;

  static const _round = Radius.circular(AppRadius.lg + 2);
  static const _tight = Radius.circular(AppSpace.xs);

  BorderRadiusGeometry get _radius {
    final top = position == BubblePosition.middle || position == BubblePosition.last;
    final bottom = position == BubblePosition.first || position == BubblePosition.middle;
    return BorderRadiusDirectional.only(
      topStart: !outgoing && top ? _tight : _round,
      bottomStart: !outgoing && bottom ? _tight : _round,
      topEnd: outgoing && top ? _tight : _round,
      bottomEnd: outgoing && bottom ? _tight : _round,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background = outgoing ? colors.primaryContainer : colors.surfaceContainerHigh;
    final foreground = outgoing ? colors.onPrimaryContainer : colors.onSurface;
    final meta = foreground.withValues(alpha: 0.7);
    final startsRun = position == BubblePosition.single || position == BubblePosition.first;
    final name = senderName;
    final statusLabel = switch (status) {
      DeliveryStatus.sending => ', sending',
      DeliveryStatus.sent => ', sent',
      DeliveryStatus.delivered => ', delivered',
      DeliveryStatus.read => ', read',
      null => '',
    };
    return Padding(
      padding: EdgeInsets.only(
        top: startsRun ? AppSpace.sm : AppSpace.xxs,
        left: AppSpace.md,
        right: AppSpace.md,
      ),
      child: Align(
        alignment: outgoing ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
          child: Semantics(
            label: '${outgoing ? 'You' : name ?? 'Them'}, $time$statusLabel',
            child: DecoratedBox(
              decoration: BoxDecoration(color: background, borderRadius: _radius),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.md, AppSpace.sm, AppSpace.md, AppSpace.sm - 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (name != null && startsRun && !outgoing)
                      Text(name, style: theme.textTheme.labelLarge?.copyWith(color: colors.tertiary)),
                    Wrap(
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: AppSpace.sm,
                      children: [
                        Text(text, style: theme.textTheme.bodyLarge?.copyWith(color: foreground)),
                        ExcludeSemantics(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                time,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: meta,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              if (outgoing && status != null) ...[
                                const SizedBox(width: AppSpace.xxs),
                                Icon(
                                  switch (status!) {
                                    DeliveryStatus.sending => Icons.schedule,
                                    DeliveryStatus.sent => Icons.done,
                                    _ => Icons.done_all,
                                  },
                                  size: 16,
                                  color: status == DeliveryStatus.read ? colors.primary : meta,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Today", "Yesterday", "Mon 30 Nov": a small centered pill between days.
class DaySeparator extends StatelessWidget {
  const DaySeparator(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
      child: Center(
        child: Semantics(
          header: true,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.9),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.xs),
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

### Message bar

```dart
// file: lib/blocks/chat_composer.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/app_chrome.dart';
import '../widgets/motion.dart';

/// The message bar at the bottom of a conversation: attach, a pill field that grows to
/// five lines, and one trailing button that is the voice button while the field is
/// empty and becomes Send once there is text (the swap is animated). On iOS the field is
/// a glass capsule floating over the conversation; on Android a filled Material field
/// with a filled Send button.
///
/// Put it last in the screen's Column (not over the list) and keep the Scaffold's
/// `resizeToAvoidBottomInset` on, so the keyboard pushes it up.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.onSend, this.onAttach, this.onVoice});

  final ValueChanged<String> onSend;
  final VoidCallback? onAttach;
  final VoidCallback? onVoice;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cupertino = usesCupertinoChrome(context);
    final field = TextField(
      controller: _controller,
      minLines: 1,
      maxLines: 5,
      textCapitalization: TextCapitalization.sentences,
      keyboardType: TextInputType.multiline,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: 'Message',
        isDense: true,
        filled: !cupertino,
        fillColor: colors.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.full)),
          borderSide: BorderSide.none,
        ),
      ),
    );
    final trailing = AnimatedSwitcher(
      duration: motion(context, AppMotion.fast),
      transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
      child: _hasText
          ? IconButton.filled(
              key: const ValueKey('send'),
              onPressed: _send,
              tooltip: 'Send',
              icon: Icon(cupertino ? CupertinoIcons.arrow_up : Icons.send),
            )
          : IconButton(
              key: const ValueKey('voice'),
              onPressed: widget.onVoice,
              tooltip: 'Record voice message',
              icon: Icon(cupertino ? CupertinoIcons.mic : Icons.mic_none),
            ),
    );
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.xs, AppSpace.xs, AppSpace.xs, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              onPressed: widget.onAttach,
              tooltip: 'Attach',
              icon: Icon(cupertino ? CupertinoIcons.add : Icons.add),
            ),
            Expanded(
              child: cupertino
                  ? GlassSurface(
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(22)),
                      ),
                      child: field,
                    )
                  : field,
            ),
            const SizedBox(width: AppSpace.xs),
            trailing,
          ],
        ),
      ),
    );
  }
}
```

### Conversation screen

```dart
// file: lib/screens/example_conversation_screen.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../blocks/chat_composer.dart';
import '../blocks/message_bubble.dart';
import '../theme/tokens.dart';
import '../widgets/app_chrome.dart';
import '../widgets/avatar.dart';

class ExampleMessage {
  const ExampleMessage({
    required this.text,
    required this.time,
    required this.day,
    required this.outgoing,
    this.status,
  });

  final String text;
  final String time;
  final String day;
  final bool outgoing;
  final DeliveryStatus? status;
}

/// A conversation: a reversed list (it opens at the newest message and the keyboard
/// keeps that in view), runs of messages grouped by sender, a day pill between days,
/// and the message bar last in the Column.
///
/// iOS: no bar background. A glass back button, the person's photo and name, and a
/// glass capsule with the call buttons float over the conversation, which dissolves
/// into a soft fade under them ([ScrollEdgeFade]). Android: a small app bar with the
/// photo and name as its title and plain call icons.
class ExampleConversationScreen extends StatelessWidget {
  const ExampleConversationScreen({
    super.key,
    required this.name,
    required this.presence,
    required this.messages,
    required this.onSend,
    required this.onCall,
    required this.onVideo,
    this.avatar,
  });

  final String name;

  /// "online", "last seen today at 9:12", "typing…".
  final String presence;

  /// Oldest first.
  final List<ExampleMessage> messages;
  final ValueChanged<String> onSend;
  final VoidCallback onCall;
  final VoidCallback onVideo;
  final ImageProvider? avatar;

  static BubblePosition _position(List<ExampleMessage> all, int i) {
    bool joins(int j) =>
        j >= 0 && j < all.length && all[j].outgoing == all[i].outgoing && all[j].day == all[i].day;
    return switch ((joins(i - 1), joins(i + 1))) {
      (false, false) => BubblePosition.single,
      (false, true) => BubblePosition.first,
      (true, true) => BubblePosition.middle,
      (true, false) => BubblePosition.last,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cupertino = usesCupertinoChrome(context);
    final top = cupertino ? MediaQuery.paddingOf(context).top + 48 : 0.0;
    final identity = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Avatar(name: name, image: avatar, size: 36),
        const SizedBox(width: AppSpace.sm),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                presence,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
    final list = ListView.builder(
      reverse: true,
      padding: EdgeInsets.only(top: top + AppSpace.sm, bottom: AppSpace.sm),
      itemCount: messages.length,
      itemBuilder: (context, i) {
        final index = messages.length - 1 - i;
        final m = messages[index];
        final bubble = MessageBubble(
          text: m.text,
          time: m.time,
          outgoing: m.outgoing,
          status: m.status,
          position: _position(messages, index),
        );
        final newDay = index == 0 || messages[index - 1].day != m.day;
        return newDay ? Column(children: [DaySeparator(m.day), bubble]) : bubble;
      },
    );
    return Scaffold(
      appBar: cupertino
          ? null
          : AppBar(
              titleSpacing: 0,
              title: identity,
              actions: [
                IconButton(onPressed: onVideo, tooltip: 'Video call', icon: const Icon(Icons.videocam_outlined)),
                IconButton(onPressed: onCall, tooltip: 'Voice call', icon: const Icon(Icons.call_outlined)),
                const SizedBox(width: AppSpace.xs),
              ],
            ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: list),
                // The list dissolves into the message bar instead of being cut off.
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: AppSpace.lg,
                  child: ScrollEdgeFade(bottom: true),
                ),
                if (cupertino)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: _GlassConversationBar(identity: identity, onCall: onCall, onVideo: onVideo),
                  ),
              ],
            ),
          ),
          ChatComposer(onSend: onSend),
        ],
      ),
    );
  }
}

class _GlassConversationBar extends StatelessWidget {
  const _GlassConversationBar({required this.identity, required this.onCall, required this.onVideo});

  final Widget identity;
  final VoidCallback onCall;
  final VoidCallback onVideo;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: top + 48 + ScrollEdgeFade.overhang,
      child: Stack(
        children: [
          const Positioned.fill(child: ScrollEdgeFade()),
          Positioned(
            top: top,
            left: 0,
            right: 0,
            height: 48,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                child: Row(
                  children: [
                    GlassIconButton(
                      icon: CupertinoIcons.back,
                      label: 'Back',
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    const SizedBox(width: AppSpace.xs),
                    // Two lines in a 48pt row: they stop growing a little earlier.
                    Expanded(
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.15,
                        child: Semantics(header: true, child: identity),
                      ),
                    ),
                    GlassActions(
                      actions: [
                        BarAction(icon: CupertinoIcons.video_camera, label: 'Video call', onPressed: onVideo),
                        BarAction(icon: CupertinoIcons.phone, label: 'Voice call', onPressed: onCall),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

### Profile header

```dart
// file: lib/blocks/profile_header.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/avatar.dart';

/// The top of a profile: a large photo, the name as the screen's focal type, the handle
/// and bio, counts as plain figures (no stat cards), and two equal tonal buttons. No
/// banner gradient, no avatar overlapping a colored band. Put it in the first sliver
/// under the header; the grid or grouped rows follow.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.handle,
    required this.stats,
    required this.primaryAction,
    required this.onPrimary,
    this.secondaryAction,
    this.onSecondary,
    this.bio,
    this.avatar,
  });

  final String name;
  final String handle;
  final String? bio;
  final ImageProvider? avatar;

  /// Figure and label pairs, already formatted: ('1,204', 'followers').
  final List<(String, String)> stats;
  final String primaryAction;
  final VoidCallback onPrimary;
  final String? secondaryAction;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final secondary = secondaryAction;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.sm, AppSpace.screen, AppSpace.lg),
      child: Column(
        children: [
          Avatar(name: name, image: avatar, size: 96),
          const SizedBox(height: AppSpace.md),
          Semantics(
            header: true,
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: AppSpace.xxs),
          Text(handle, style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
          if (bio case final bio?) ...[
            const SizedBox(height: AppSpace.sm),
            Text(bio, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: AppSpace.lg),
          Row(
            children: [
              for (final (figure, label) in stats)
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      children: [
                        Text(
                          figure,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(label, style: theme.textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            children: [
              Expanded(child: FilledButton.tonal(onPressed: onPrimary, child: Text(primaryAction))),
              if (secondary != null) ...[
                const SizedBox(width: AppSpace.sm),
                Expanded(child: FilledButton.tonal(onPressed: onSecondary, child: Text(secondary))),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
```

### Media grid

```dart
// file: lib/blocks/media_grid.dart
import 'package:flutter/material.dart';

class MediaItem {
  const MediaItem({required this.image, required this.label, this.badge});

  final ImageProvider image;

  /// What a screen reader says for the tile ("Photo by Ana Ruiz, 1.2K likes").
  final String label;

  /// A short overlay in the corner ("2.1K", a duration).
  final String? badge;
}

/// A photo grid as a sliver (explore, a profile's posts): edge to edge, 2pt gaps, no
/// cards, no rounded corners, tiles taller than wide so people and scenes aren't
/// cropped to strips. The photo is the design; a small count sits on a scrim.
class MediaGrid extends StatelessWidget {
  const MediaGrid({
    super.key,
    required this.items,
    required this.onTap,
    this.columns = 3,
    this.aspectRatio = 3 / 4,
  });

  final List<MediaItem> items;
  final ValueChanged<int> onTap;
  final int columns;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        childAspectRatio: aspectRatio,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) => _MediaTile(item: items[i], onTap: () => onTap(i)),
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.item, required this.onTap});

  final MediaItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final badge = item.badge;
    // Text over photos is light on a dark scrim in both themes: the one fixed color.
    const onMedia = Colors.white;
    return Semantics(
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: item.image,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => ColoredBox(color: colors.surfaceContainerHigh),
          ),
          if (badge != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 36,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [colors.scrim.withValues(alpha: 0.45), colors.scrim.withValues(alpha: 0)],
                  ),
                ),
                child: Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Text(
                      badge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: onMedia,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Material(type: MaterialType.transparency, child: InkWell(onTap: onTap)),
        ],
      ),
    );
  }
}
```

### Feed post

```dart
// file: lib/blocks/post_card.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/avatar.dart';
import '../widgets/motion.dart';

/// One post in a feed: author row, the photo full width (4:5, never cropped to a strip),
/// an action row with counts, then the caption with the author's name in bold. No card,
/// no shadow; posts are separated by space. Liking animates the heart.
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.author,
    required this.image,
    required this.caption,
    required this.timeAgo,
    required this.likes,
    required this.comments,
    required this.liked,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onOpen,
    this.authorImage,
  });

  final String author;
  final ImageProvider? authorImage;
  final ImageProvider image;
  final String caption;
  final String timeAgo;
  final int likes;
  final int comments;
  final bool liked;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onOpen;

  static String compact(int n) => n >= 1000000
      ? '${(n / 1000000).toStringAsFixed(1)}M'
      : n >= 10000
          ? '${(n / 1000).round()}K'
          : n >= 1000
              ? '${(n / 1000).toStringAsFixed(1)}K'
              : '$n';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.screen, 0, AppSpace.xs, AppSpace.sm),
            child: Row(
              children: [
                Avatar(name: author, image: authorImage, size: 32),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(
                    author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(timeAgo, style: theme.textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant)),
                IconButton(onPressed: onShare, tooltip: 'Share', icon: const Icon(Icons.ios_share)),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Photo by $author',
            excludeSemantics: true,
            child: GestureDetector(
              onDoubleTap: liked ? null : onLike,
              child: InkWell(
                onTap: onOpen,
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: Image(
                    image: image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => ColoredBox(color: colors.surfaceContainerHigh),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
            child: Row(
              children: [
                IconButton(
                  onPressed: onLike,
                  tooltip: liked ? 'Unlike' : 'Like',
                  icon: AnimatedSwitcher(
                    duration: motion(context, AppMotion.fast),
                    transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      liked ? Icons.favorite : Icons.favorite_border,
                      key: ValueKey(liked),
                      color: liked ? colors.error : null,
                    ),
                  ),
                ),
                Text(compact(likes), style: theme.textTheme.labelLarge),
                const SizedBox(width: AppSpace.sm),
                IconButton(onPressed: onComment, tooltip: 'Comments', icon: const Icon(Icons.mode_comment_outlined)),
                Text(compact(comments), style: theme.textTheme.labelLarge),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$author ', style: const TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(text: caption),
                ],
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
```

### Hero block

```dart
// file: lib/blocks/hero_block.dart
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/motion.dart';

/// The focal point of a home or dashboard tab: one figure that drives action, set in
/// display type on a tonal block, with the action itself and an animated progress ring.
/// It replaces a gradient greeting band and a row of stat tiles with one thing worth
/// looking at. One per screen; everything below it stays calm.
class HeroBlock extends StatelessWidget {
  const HeroBlock({
    super.key,
    required this.figure,
    required this.caption,
    this.detail,
    this.progress,
    this.progressLabel,
    this.action,
    this.onAction,
  });

  /// "2", "4 of 6", "12 min".
  final String figure;

  /// What the figure means: "plants need water today".
  final String caption;

  /// One quiet supporting line: "7-day streak".
  final String? detail;

  /// 0 to 1, animates from 0 the first time it appears.
  final double? progress;

  /// What the ring shows, for screen readers and the small label inside it.
  final String? progressLabel;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ring = progress;
    final actionLabel = action;
    final detailLine = detail;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.lg + AppSpace.sm),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            figure,
                            style: theme.textTheme.displayMedium?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                              height: 1,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            caption,
                            style: theme.textTheme.titleMedium?.copyWith(color: colors.onPrimaryContainer),
                          ),
                        ],
                      ),
                    ),
                    if (detailLine != null) ...[
                      const SizedBox(height: AppSpace.xxs),
                      Text(
                        detailLine,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onPrimaryContainer.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                    if (actionLabel != null) ...[
                      const SizedBox(height: AppSpace.lg),
                      FilledButton(onPressed: onAction, child: Text(actionLabel)),
                    ],
                  ],
                ),
              ),
              if (ring != null) ...[
                const SizedBox(width: AppSpace.lg),
                Semantics(
                  label: progressLabel,
                  value: '${(ring * 100).round()}%',
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: ring),
                    duration: motion(context, AppMotion.slow * 3),
                    curve: AppMotion.enter,
                    builder: (context, value, _) => SizedBox.square(
                      dimension: 88,
                      child: CircularProgressIndicator(
                        value: value,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        color: colors.primary,
                        backgroundColor: colors.onPrimaryContainer.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

## Assembling screens

- **Chat list (tab root)**: `LargeTitleHeader` (title, a leading "more" or "Edit",
  actions: camera plus a prominent new-chat button) → `HeaderSearchField` →
  `FilterChipsBar` → `SliverList.separated` of `ConversationRow` with
  `Divider(height: 1, indent: ConversationRow.dividerIndent(52))` → `ChromeScrollEnd`.
  Loading: skeleton rows shaped like the row (a circle and two bars). Muted, pinned,
  typing, and unread states all come from the data; show them.
- **Conversation (pushed)**: the layout in `ExampleConversationScreen`: a reversed
  list, the message bar last in the Column with `resizeToAvoidBottomInset` on, the glass
  bar on iOS and a small app bar on Android. Push it with a platform route on the root
  navigator so the tab bar doesn't sit under the message bar. Group runs with
  `BubblePosition`, put a `DaySeparator` between days, and show delivery ticks only on
  outgoing messages.
- **Profile (tab root)**: `LargeTitleHeader` with one action (settings), so the title
  shares the button row → `ProfileHeader` → `MediaGrid` of the person's posts, or
  grouped settings rows (blocks/settings.md) → `ChromeScrollEnd`. Log out sits last in
  the settings rows as a plain destructive row, never a gradient button.
- **Feed or explore (tab root)**: `LargeTitleHeader` with one action →
  `HeaderSearchField` (explore) → an optional row of ringed circles (stories,
  categories) → `PostCard`s or a `MediaGrid` → `ChromeScrollEnd`. Category filters are
  `FilterChipsBar`, not emoji chips.
- **Home of a tracker (plants, habits, workouts)**: `LargeTitleHeader` → `HeroBlock`
  with the figure that drives action and its button → sections of rows with photos or
  monograms, what needs attention first → `ChromeScrollEnd`.

## Failure modes

- **Bare**: gray text-only rows, no focal point, no color anywhere but the tab bar. It
  passes every slop check and still looks unfinished.
- **The card stack again**: rounded white cards with shadows around rows or posts.
- **Monogram rainbow**: `Colors.primaries[i]` per row instead of the scheme's three
  tonal containers.
- **Bubble wall**: every bubble the same radius, a timestamp under every bubble,
  bubbles across the full width, no day separators.
- **A conversation that opens at the top**, or a message bar the keyboard covers.
- **Profile stat cards**, a gradient banner with the photo overlapping it, a gradient
  "Edit profile" button.
- **Cropped strips**: photos forced into a 120pt-tall card so faces and scenes are cut.
