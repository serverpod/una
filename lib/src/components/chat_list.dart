import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:motor/motor.dart' as motor;
import 'package:turns/scroll.dart' as turns;
import 'package:una/src/components/chat_bubble.dart';
import 'package:una/src/components/icon_button.dart';
import 'package:una/src/components/indicator_badge.dart';
import 'package:una/src/i18n/localizations_delegate.dart';
import 'package:una/src/icons/phosphor_icon.dart';
import 'package:una/src/icons/phosphor_icons_regular.dart';
import 'package:una/src/theme/components/button.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/entrance.dart';
import 'package:una/src/utils/spring.dart';

/// Which edge a conversation shorter than its viewport rests against.
enum UnaChatListAlignment {
  /// Under the top edge, like a page: a new message appears below the
  /// last, and nothing moves until the viewport is full.
  top,

  /// Against the bottom edge, beside the composer, like a phone's
  /// messaging app: every new message pushes the earlier ones up.
  bottom,
}

/// One message of a [UnaChatList], as its `itemBuilder` sees it.
@immutable
class UnaChatListItem<T> {
  /// Creates the description of one message.
  const UnaChatListItem({
    required this.message,
    required this.index,
    this.previous,
    this.next,
    this.isFirstInGroup = true,
    this.isLastInGroup = true,
    this.isLeaving = false,
  });

  /// The message to build.
  final T message;

  /// Its position in `UnaChatList.messages`. For a message that [isLeaving],
  /// the position it had.
  final int index;

  /// The message before it — the older one — or null for the first.
  final T? previous;

  /// The message after it — the newer one — or null for the last.
  final T? next;

  /// Whether this message starts a run, by `UnaChatList.sameGroup`. Always
  /// true without one.
  final bool isFirstInGroup;

  /// Whether this message ends a run: the one that shows the bubble's tail
  /// and the sender's avatar. Always true without a `UnaChatList.sameGroup`.
  final bool isLastInGroup;

  /// Whether the message has been removed from `UnaChatList.messages` and is
  /// only still built while it animates out.
  final bool isLeaving;
}

/// Follows and steers a [UnaChatList] from outside it: whether the newest
/// message is in view, how many arrived while it was not, and the way to
/// any message, the newest or one far back.
///
/// ```dart
/// final chat = UnaChatListController();
///
/// ValueListenableBuilder(
///   valueListenable: chat.unseenCount,
///   builder: (context, count, _) => count == 0
///       ? const SizedBox.shrink()
///       : UnaButton(onPressed: chat.scrollToEnd, child: Text('$count new')),
/// )
/// ```
///
/// Dispose it when it is no longer needed.
class UnaChatListController {
  final _atEnd = ValueNotifier<bool>(true);
  final _unseenCount = ValueNotifier<int>(0);
  _ChatListState<Object?>? _state;

  /// Whether the list rests on its newest message — and so follows new
  /// content as it arrives or grows.
  ///
  /// False once the reader has scrolled further back than the theme's
  /// `followDistance`; from then on the list holds what they are reading
  /// still instead.
  ValueListenable<bool> get atEnd => _atEnd;

  /// How many messages have been added at the end since the reader
  /// scrolled away from it. Back to zero when they return.
  ValueListenable<int> get unseenCount => _unseenCount;

  /// Scrolls to the newest message, and follows it from there. With
  /// [animate] false, or with reduced motion, it jumps.
  ///
  /// However far back the list is, the scroll is short: it skips most of
  /// the way without building what it passes, and travels the last few
  /// screens.
  ///
  /// Completes with whether it got there: false if it was interrupted, by
  /// the reader's finger or another scroll.
  Future<bool> scrollToEnd({bool animate = true}) =>
      _state?._scrollToEnd(animate: animate) ?? Future<bool>.value(false);

  /// Scrolls to the message whose `idOf` is [id], however far back, and
  /// holds it there while what is around it changes.
  ///
  /// [alignment] is where it comes to rest between the list's padding:
  /// 0 its top under the top edge, .5 in the middle, 1 its bottom on the
  /// bottom edge. A message taller than the view shows its top. With
  /// [animate] false, or with reduced motion, it jumps.
  ///
  /// The message has to be in `UnaChatList.messages`: one that is not yet
  /// loaded has to be loaded first. Completes with whether it got there.
  Future<bool> scrollTo(
    Object id, {
    double alignment = 0,
    bool animate = true,
  }) =>
      _state?._scrollTo(id, alignment: alignment, animate: animate) ??
      Future<bool>.value(false);

  /// Releases the listenables.
  void dispose() {
    _atEnd.dispose();
    _unseenCount.dispose();
  }
}

/// Builds the "jump to latest" control of a [UnaChatList].
///
/// [unseenCount] is the number of messages that arrived while the reader
/// was scrolled away; [onPressed] scrolls to the newest.
typedef UnaChatListJumpBuilder = Widget Function(
  BuildContext context,
  int unseenCount,
  VoidCallback onPressed,
);

/// A conversation: a lazily built, scrolling list of messages that is
/// anchored to its newest one, that moves when it changes, and that can go
/// to any message in it, however long it is.
///
/// The list is controlled — the parent owns [messages], oldest first — and
/// generic over the message type; [idOf] gives each a stable identity and
/// [itemBuilder] turns one into a widget, usually a `UnaChatBubble`.
///
/// ```dart
/// UnaChatList<Message>(
///   messages: thread,
///   idOf: (message) => message.id,
///   directionOf: (message) => message.mine
///       ? UnaChatBubbleDirection.outgoing
///       : UnaChatBubbleDirection.incoming,
///   sameGroup: (a, b) => a.sender == b.sender,
///   itemBuilder: (context, item) => UnaChatBubble(
///     direction: item.message.mine
///         ? UnaChatBubbleDirection.outgoing
///         : UnaChatBubbleDirection.incoming,
///     showTail: item.isLastInGroup,
///     child: Text(item.message.text),
///   ),
/// )
/// ```
///
/// What it does when the list changes:
///
/// * **A message added** opens its height on a spring, so the ones above
///   it glide up rather than jump, while it fades in and grows out of the
///   corner its tail is in — [directionOf] says which — an incoming one
///   also travelling in from its side. Several added at once follow each
///   other a moment apart.
/// * **Older messages added at the start** — a page of history, which
///   [onStartReached] asks for as the reader nears the oldest — appear in
///   place without moving what is in view, by a single pixel.
/// * **A message removed** closes up the same way and is built, with
///   `UnaChatListItem.isLeaving` set, until it is gone.
/// * **A message that changes height** — streaming text reaching a new
///   line, an edit, a picture loading — moves its neighbours as its own box
///   moves. A `UnaChatBubble` follows its content on a spring; wrap anything
///   else that appears (a row of reactions) in a `SpringSize`.
///
/// And where it scrolls to:
///
/// * While the reader is at the end, or within the theme's
///   `followDistance` of it, the list **follows**: new and growing content
///   pushes the rest up and the end stays in view, frame by frame.
/// * Once they have scrolled back it **holds still** instead: whatever is
///   added, removed or resized keeps the message in the middle of the view
///   where it is — what changes above it grows upwards, what changes below
///   it downwards. [UnaChatListController.unseenCount] counts what arrived,
///   and a small button offers the way back (see [showJumpToLatest]).
/// * [UnaChatListController.scrollTo] goes to any message, however far
///   back, without building the ones in between, and [initialId] opens the
///   list on one.
/// * With a [pinnedId] — the question just asked of an assistant — that
///   message glides to the top of the view and stays there while the reply
///   streams in below it, until the reply outgrows the view and the list
///   follows its end again.
///
/// Like a `ListView`, the list insets itself by what lies over it: under a
/// `UnaScaffold` its newest message rests on the `footer` (a composer,
/// which rides the keyboard) and its oldest stops under the app bar, with
/// the messages scrolling beneath both. An explicit [padding] is used as it
/// is given, in place of that.
///
/// With reduced motion a new message fades in without moving anything, and
/// with motion switched off it simply appears. The list must be given a
/// bounded height.
///
/// A message that arrives at the end is announced to assistive technology,
/// politely, in the words [announcementOf] gives for it — "Omar: see you
/// at six" — and not at all without it.
///
/// See also:
///
///  * `UnaStreamingText`, for a message that arrives a piece at a time.
///  * `UnaMarkdown` (the `una_markdown` package), for an assistant's reply,
///    streamed or not.
///  * `UnaTypingIndicator`, which goes in a bubble while someone is typing.
class UnaChatList<T> extends StatefulWidget {
  /// Creates a list of [messages].
  const UnaChatList({
    required this.messages,
    required this.idOf,
    required this.itemBuilder,
    this.directionOf,
    this.sameGroup,
    this.separatorBuilder,
    this.header,
    this.footer,
    this.controller,
    this.pinnedId,
    this.initialId,
    this.padding,
    this.spacing,
    this.groupSpacing,
    this.alignment = UnaChatListAlignment.bottom,
    this.physics,
    this.keyboardDismissBehavior,
    this.onStartReached,
    this.showJumpToLatest = true,
    this.jumpToLatestBuilder,
    this.jumpToLatestLabel,
    this.announcementOf,
    super.key,
  });

  /// The conversation, oldest message first.
  final List<T> messages;

  /// The identity of a message: what tells the list that a message in the
  /// next build is the same one, moved or changed. It must be unique in
  /// [messages], cheap, and have a stable `==`.
  final Object Function(T message) idOf;

  /// Builds a message. Called lazily, for the messages near the viewport.
  final Widget Function(BuildContext context, UnaChatListItem<T> item)
  itemBuilder;

  /// Which side a message is on, which decides how it arrives: from the
  /// corner its tail is in. Null — the callback, or its result — is a
  /// message with no side, a notice in the middle, which fades in place.
  final UnaChatBubbleDirection? Function(T message)? directionOf;

  /// Whether two consecutive messages belong to one run: the same sender,
  /// close together. A run is set tighter (the theme's `groupSpacing`), and
  /// `UnaChatListItem.isLastInGroup` tells the builder which of its messages
  /// carries the tail and the avatar.
  final bool Function(T previous, T next)? sameGroup;

  /// Builds what goes above a message, between it and the one before: a
  /// date, "New messages". `previous` is null for the first message.
  /// Return null for nothing.
  final Widget? Function(BuildContext context, T? previous, T message)?
  separatorBuilder;

  /// What goes above the oldest message, scrolling with it: a spinner
  /// while more history loads, the start of the conversation.
  final Widget? header;

  /// What goes below the newest message, scrolling with it: "Omar is
  /// typing". It arrives and leaves like a message.
  final Widget? footer;

  /// Reports whether the end is in view, and scrolls to it or to any
  /// message.
  final UnaChatListController? controller;

  /// The id of the message to hold at the top of the view: the question
  /// just asked of an assistant, while its reply streams in below it.
  ///
  /// When it changes to a message, that message glides to the top and the
  /// rest of the view is kept for what comes after it, even while the
  /// reply is shorter than the screen. Once the reply outgrows the view the
  /// list follows its end, as it does without a pin; a scroll by the reader
  /// lets go of the pin. Null pins nothing.
  final Object? pinnedId;

  /// The id of the message to open the list on, at the top of the view,
  /// instead of the newest: a message linked to, the first unread one.
  ///
  /// Only read when the list is first built; it opens there without
  /// building the messages before it.
  final Object? initialId;

  /// The padding around the messages, inside the scroll view. Defaults to
  /// the theme's plus, at the top and the bottom, the `MediaQuery` padding:
  /// the safe area, and under a `UnaScaffold` its bars and its footer.
  /// Given, it is used as it is, as a `ListView`'s is.
  final EdgeInsetsGeometry? padding;

  /// The gap between two messages that are not in one run. Defaults to the
  /// theme's.
  final double? spacing;

  /// The gap between two messages of one run. Defaults to the theme's.
  final double? groupSpacing;

  /// Which edge a conversation shorter than the viewport rests against.
  final UnaChatListAlignment alignment;

  /// The scroll physics. Defaults to the ambient scroll behaviour's.
  final ScrollPhysics? physics;

  /// See `ScrollView.keyboardDismissBehavior`.
  final ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior;

  /// Called when the reader scrolls near the oldest message, once for each
  /// length of [messages]: the moment to load an earlier page and add it to
  /// the start, where it appears without moving what is in view.
  final VoidCallback? onStartReached;

  /// Whether a button that scrolls back to the newest message appears while
  /// the reader is away from it.
  final bool showJumpToLatest;

  /// Builds that button, in place of the default round one with a count.
  final UnaChatListJumpBuilder? jumpToLatestBuilder;

  /// What assistive technology calls the default button. Defaults to the
  /// localised "Jump to latest".
  final String? jumpToLatestLabel;

  /// What assistive technology announces when a message arrives at the end
  /// of the conversation: who sent it and what it says. Null — the
  /// callback, or its result — announces nothing.
  ///
  /// Only messages appended to a conversation that was already there are
  /// announced, a few at most, so a page of history or the first load stays
  /// quiet. A message of your own reader's is best left unannounced.
  final String? Function(T message)? announcementOf;

  @override
  State<UnaChatList<T>> createState() => _ChatListState<T>();
}

class _Entry<T> {
  _Entry(this.id, this.message);

  final Object id;
  T message;
  bool leaving = false;

  /// What the builder was last given, for when the message is leaving.
  UnaChatListItem<T>? item;
}

/// The slots that are not messages.
enum _Slot { header, footer }

/// What the list's state shares with its items.
class _ChatScope {
  /// The ids that are being added in this frame, and their place in line.
  final entering = <Object, int>{};

  /// The ids whose items are built.
  final mounted = <Object>{};

  late void Function(Object id) onGone;
  late void Function(Object id) onDisposed;
}

/// The springs the scroll engine moves on, made from una's.
///
/// Following the end is rigid — the newest line never lags behind the
/// edge it rests on — and a scroll the list or the app starts rides the
/// theme's smooth spring.
({motor.Motion rigid, motor.Motion smooth}) _enginesMotions(Motion motion) {
  final spring = motion.smooth;
  return (
    rigid: const motor.Motion.instant(),
    smooth: spring.isInstant
        ? const motor.Motion.instant()
        : motor.Motion.customSpring(spring.description),
  );
}

class _ChatListState<T> extends State<UnaChatList<T>> {
  final _scope = _ChatScope();
  final _entries = <_Entry<T>>[];
  final _present = <Object, int>{};
  final _position = <Object, int>{};
  final _showJump = ValueNotifier<bool>(false);
  final _scroll = turns.TurnScrollController();

  UnaChatListController? _ownController;

  bool _atEnd = true;
  bool _userScrolling = false;
  int? _startReachedAt;

  /// While a newly pinned message glides into place, the engine's own
  /// scrolls ride the smooth spring; otherwise they are rigid.
  bool _gliding = false;

  // The footer is kept while it leaves.
  Widget? _footer;
  bool _footerLeaving = false;

  /// More messages than this at once are a page loading, not an arrival.
  static const _maxAnimated = 6;

  /// The most messages announced at once; more than that at the end is a
  /// sync, not a conversation, and reading it all out would drown the
  /// reader.
  static const _maxAnnounced = 3;

  UnaChatListController get _controller =>
      widget.controller ?? (_ownController ??= UnaChatListController());

  @override
  void initState() {
    super.initState();
    _scope
      ..onGone = _remove
      ..onDisposed = _itemDisposed;
    for (final message in widget.messages) {
      _entries.add(_Entry(widget.idOf(message), message));
    }
    _index();
    _footer = widget.footer;
    _controller._state = this;
    _scroll.isAwayFromBottom.addListener(_onAway);
    _scroll.distanceFromBottom.addListener(_updateJump);
    _scroll.isAutoScrolling.addListener(_onAutoScrolling);
    _gliding = widget.pinnedId != null;
  }

  @override
  void didUpdateWidget(UnaChatList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _ownController)?._state = null;
      _controller._state = this;
      _notify(() => _controller._atEnd.value = _atEnd);
    }
    if (widget.pinnedId != oldWidget.pinnedId && widget.pinnedId != null) {
      _glide();
    }
    _reconcile();
    _reconcileFooter();
  }

  @override
  void dispose() {
    if (_controller._state == this) _controller._state = null;
    _ownController?.dispose();
    _scroll
      ..isAwayFromBottom.removeListener(_onAway)
      ..distanceFromBottom.removeListener(_updateJump)
      ..isAutoScrolling.removeListener(_onAutoScrolling)
      ..dispose();
    _showJump.dispose();
    super.dispose();
  }

  /// Maps each entry to its place, and each message that is not leaving
  /// to its place among the messages.
  void _index() {
    _present.clear();
    _position.clear();
    var index = 0;
    for (final (position, entry) in _entries.indexed) {
      _position[entry.id] = position;
      if (!entry.leaving) _present[entry.id] = index++;
    }
  }

  /// Merges the new messages into the entries: what is new arrives, what
  /// is gone leaves where it was.
  void _reconcile() {
    final messages = widget.messages;
    final idOf = widget.idOf;

    // Nothing added or removed, which is every frame of a streamed reply.
    if (_sameIds(messages)) {
      var i = 0;
      for (final entry in _entries) {
        if (!entry.leaving) entry.message = messages[i++];
      }
      return;
    }

    final incoming = <Object, int>{
      for (final (index, message) in messages.indexed) idOf(message): index,
    };
    assert(
      incoming.length == messages.length,
      'UnaChatList: two messages have the same id.',
    );
    final known = <Object, _Entry<T>>{
      for (final entry in _entries) entry.id: entry,
    };
    final hadMessages = _present.isNotEmpty;
    final merged = <_Entry<T>>[];
    final added = <Object>[];
    var next = 0;
    var seenOld = false;
    var appended = 0;

    void take(int index) {
      final message = messages[index];
      final id = idOf(message);
      final old = known[id];
      if (old != null) {
        old
          ..message = message
          ..leaving = false;
        merged.add(old);
      } else {
        merged.add(_Entry(id, message));
        // Before every message there was is a page of history: it is
        // simply there.
        if (seenOld || !hadMessages) added.add(id);
      }
    }

    for (final entry in _entries) {
      final index = incoming[entry.id];
      if (index == null) {
        // Removed. It leaves from where it was if anyone can see it go.
        if (_scope.mounted.contains(entry.id)) {
          entry.leaving = true;
          merged.add(entry);
        }
        continue;
      }
      if (index < next) continue;
      while (next < index) {
        take(next++);
      }
      if (!entry.leaving) seenOld = true;
      take(next++);
    }
    appended = messages.length - next;
    while (next < messages.length) {
      take(next++);
    }

    _entries
      ..clear()
      ..addAll(merged);
    _index();

    // A conversation that was empty and now has many loaded; one that has
    // one, or a few more than before, received them.
    final arrived =
        added.length <= _maxAnimated && (hadMessages || added.length == 1);
    if (arrived) {
      final theme = UnaTheme.of(context).chatListTheme;
      final steps = theme.maxStaggerSteps ?? 3;
      for (final (order, id) in added.indexed) {
        _scope.entering[id] = math.min(order, steps);
      }
      _afterFrame(_scope.entering.clear);
    }
    if (appended > 0 && _atEnd && !_userScrolling) {
      // Within reach of the end, but not on it: what arrives brings the
      // view back to it.
      _afterFrame(() {
        if (!_scroll.hasClients || _userScrolling) return;
        final position = _scroll.position;
        if (position.maxScrollExtent - position.pixels > .5 &&
            !_scroll.isAutoScrolling.value) {
          unawaited(_scrollToEnd(animate: true));
        }
      });
    }
    if (appended > 0 && !_atEnd) {
      _afterFrame(() {
        _controller._unseenCount.value += appended;
        _updateJump();
      });
    }
    if (appended > 0 && (hadMessages || appended == 1)) {
      _announce(messages.sublist(messages.length - appended));
    }
  }

  /// Tells assistive technology of [arrived], the messages added at the
  /// end, in the words of `announcementOf`.
  void _announce(List<T> arrived) {
    final announcementOf = widget.announcementOf;
    if (announcementOf == null || arrived.length > _maxAnnounced) return;
    final view = View.maybeOf(context);
    if (view == null) return;
    final textDirection = Directionality.of(context);
    for (final message in arrived) {
      final text = announcementOf(message);
      if (text == null || text.isEmpty) continue;
      // Polite, the default: it waits for whatever is being read.
      unawaited(
        SemanticsService.sendAnnouncement(
          view,
          text,
          textDirection,
        ),
      );
    }
  }

  bool _sameIds(List<T> messages) {
    if (messages.length != _present.length) return false;
    var i = 0;
    for (final entry in _entries) {
      if (entry.leaving) continue;
      if (widget.idOf(messages[i++]) != entry.id) return false;
    }
    return true;
  }

  void _reconcileFooter() {
    final footer = widget.footer;
    if (footer != null) {
      if (_footer == null) _scope.entering[_Slot.footer] = 0;
      _footer = footer;
      _footerLeaving = false;
      _afterFrame(() => _scope.entering.remove(_Slot.footer));
    } else if (_footer != null && !_footerLeaving) {
      if (_scope.mounted.contains(_Slot.footer)) {
        _footerLeaving = true;
      } else {
        _footer = null;
      }
    }
  }

  void _remove(Object id) {
    if (!mounted) return;
    if (id == _Slot.footer) {
      if (_footerLeaving) {
        setState(() {
          _footer = null;
          _footerLeaving = false;
        });
      }
      return;
    }
    final index = _position[id];
    if (index == null || !_entries[index].leaving) return;
    setState(() {
      _entries.removeAt(index);
      _index();
    });
  }

  /// An item that is scrolled out of the lazy list while it is leaving has
  /// nothing left to animate.
  void _itemDisposed(Object id) {
    final leaving = id == _Slot.footer
        ? _footerLeaving
        : _position[id] != null && _entries[_position[id]!].leaving;
    if (leaving) _afterFrame(() => _remove(id));
  }

  /// Runs [change] now, or after the frame when this one is being built
  /// or laid out: a listener may want to rebuild.
  void _notify(VoidCallback change) {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      _afterFrame(change);
    } else {
      change();
    }
  }

  void _afterFrame(VoidCallback callback) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) callback();
    });
  }

  /// A newly pinned message glides to its place; the engine is rigid
  /// again once it is there (or, if it never had to move, two frames on).
  void _glide() {
    _gliding = true;
    _afterFrame(() => _afterFrame(_onAutoScrolling));
  }

  void _onAutoScrolling() {
    if (!_gliding || _scroll.isAutoScrolling.value) return;
    _notify(() {
      if (mounted && _gliding) setState(() => _gliding = false);
    });
  }

  void _onAway() {
    final atEnd = !_scroll.isAwayFromBottom.value;
    if (atEnd == _atEnd) return;
    _atEnd = atEnd;
    _notify(() {
      _controller._atEnd.value = _atEnd;
      if (_atEnd) _controller._unseenCount.value = 0;
      _updateJump();
    });
  }

  void _updateJump() {
    final position = _scroll.hasClients ? _scroll.position : null;
    final extent = position?.viewportDimension ?? 0;
    final distance = _scroll.distanceFromBottom.value;
    // Further than a glance back, or with something new to see.
    final show =
        !_atEnd &&
        !_scroll.isAutoScrolling.value &&
        (_controller._unseenCount.value > 0 || distance > extent * .3);
    _notify(() => _showJump.value = show);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      _userScrolling = notification.dragDetails != null;
      if (_userScrolling) {
        _endAtDragStart = notification.metrics.maxScrollExtent;
      }
    } else if (notification is ScrollEndNotification) {
      if (_userScrolling) _settleToEnd(notification.metrics);
      _userScrolling = false;
      _endAtDragStart = null;
    }
    return false;
  }

  /// Where the end was when the reader's finger came down: what arrived
  /// under the finger does not take them out of reach of it.
  double? _endAtDragStart;

  /// The engine lets the end drift by up to half a pixel before it moves
  /// the offset after it (a correction costs a layout). Once the list
  /// rests, the newest message rests exactly on the end.
  bool _onMetrics(ScrollMetricsNotification notification) {
    final metrics = notification.metrics;
    final drift = metrics.maxScrollExtent - metrics.pixels;
    if (_atEnd &&
        !_userScrolling &&
        drift > precisionErrorTolerance &&
        drift <= .5 &&
        !_scroll.isAutoScrolling.value) {
      _afterFrame(() {
        if (_userScrolling || !_scroll.hasClients) return;
        final position = _scroll.position;
        final drift = position.maxScrollExtent - position.pixels;
        if (drift > precisionErrorTolerance && drift <= .5) {
          unawaited(_scroll.scrollToBottom(animate: false));
        }
      });
    }
    return false;
  }

  bool _onTurnScroll(turns.TurnScrollNotification notification) {
    final onStartReached = widget.onStartReached;
    if (onStartReached != null &&
        !notification.isProgrammatic &&
        notification.leadingExtent <
            notification.metrics.viewportDimension / 2 &&
        _startReachedAt != widget.messages.length) {
      _startReachedAt = widget.messages.length;
      _notify(onStartReached);
    }
    return false;
  }

  /// The reader let go within reach of the end — of where it was when
  /// they put their finger down — so rest on it, and follow it from there.
  void _settleToEnd(ScrollMetrics metrics) {
    if (!_scroll.hasClients) return;
    final reach = UnaTheme.of(context).chatListTheme.followDistance ?? 48;
    final end = _endAtDragStart ?? metrics.maxScrollExtent;
    if (end - metrics.pixels > reach) return;
    if (metrics.maxScrollExtent - metrics.pixels < .5) return;
    scheduleMicrotask(() {
      if (mounted && !_userScrolling) unawaited(_scrollToEnd(animate: true));
    });
  }

  Future<bool> _scrollToEnd({required bool animate}) {
    if (!_scroll.hasClients) return Future<bool>.value(false);
    return _scroll.scrollToBottom(
      animate: animate,
      motion: _enginesMotions(Motion.of(context)).smooth,
    );
  }

  Future<bool> _scrollTo(
    Object id, {
    required double alignment,
    required bool animate,
  }) {
    if (!_scroll.hasClients || !_present.containsKey(id)) {
      return Future<bool>.value(false);
    }
    return _scroll.scrollTo(
      id,
      alignment: alignment,
      animate: animate,
      motion: _enginesMotions(Motion.of(context)).smooth,
    );
  }

  UnaChatListItem<T> _describe(int entryIndex) {
    final entry = _entries[entryIndex];
    if (entry.leaving && entry.item != null) {
      final last = entry.item!;
      return UnaChatListItem<T>(
        message: last.message,
        index: last.index,
        previous: last.previous,
        next: last.next,
        isFirstInGroup: last.isFirstInGroup,
        isLastInGroup: last.isLastInGroup,
        isLeaving: true,
      );
    }
    _Entry<T>? previous;
    for (var i = entryIndex - 1; i >= 0; i--) {
      if (!_entries[i].leaving) {
        previous = _entries[i];
        break;
      }
    }
    _Entry<T>? next;
    for (var i = entryIndex + 1; i < _entries.length; i++) {
      if (!_entries[i].leaving) {
        next = _entries[i];
        break;
      }
    }
    final sameGroup = widget.sameGroup;
    return entry.item = UnaChatListItem<T>(
      message: entry.message,
      index: _present[entry.id] ?? 0,
      previous: previous?.message,
      next: next?.message,
      isFirstInGroup:
          previous == null ||
          sameGroup == null ||
          !sameGroup(previous.message, entry.message),
      isLastInGroup:
          next == null ||
          sameGroup == null ||
          !sameGroup(entry.message, next.message),
      isLeaving: entry.leaving,
    );
  }

  Widget _buildEntry(BuildContext context, int entryIndex) {
    final theme = UnaTheme.of(context).chatListTheme;
    final entry = _entries[entryIndex];
    final item = _describe(entryIndex);
    final first = item.previous == null;
    final separator = widget.separatorBuilder?.call(
      context,
      item.previous,
      item.message,
    );
    final spacing = widget.spacing ?? theme.spacing ?? 12;
    final gap = item.isFirstInGroup
        ? spacing
        : widget.groupSpacing ?? theme.groupSpacing ?? 4;
    final message = widget.itemBuilder(context, item);
    final direction = widget.directionOf?.call(item.message);

    // The gap goes inside the item, so that it opens and closes with it:
    // the engine's own spacing would stay behind when a message has left.
    var content = message;
    if (separator != null || !first || widget.header != null) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!first || widget.header != null)
            SizedBox(height: separator == null ? gap : spacing),
          if (separator != null) ...[separator, SizedBox(height: spacing)],
          message,
        ],
      );
    }
    return _ChatListTransition(
      key: ValueKey<Object>(entry.id),
      id: entry.id,
      scope: _scope,
      leaving: entry.leaving,
      // Nothing is below the newest message for it to be drawn over.
      newest: entryIndex == _entries.length - 1 && _footer == null,
      direction: direction,
      child: content,
    );
  }

  Widget _buildFooter(BuildContext context, Widget footer) {
    final theme = UnaTheme.of(context).chatListTheme;
    return _ChatListTransition(
      key: const ValueKey<Object>(_Slot.footer),
      id: _Slot.footer,
      scope: _scope,
      leaving: _footerLeaving,
      newest: true,
      direction: UnaChatBubbleDirection.incoming,
      child: Padding(
        padding: EdgeInsets.only(
          top: _entries.isEmpty && widget.header == null
              ? 0
              : widget.spacing ?? theme.spacing ?? 12,
        ),
        child: footer,
      ),
    );
  }

  bool get _hasHeader => widget.header != null;

  int get _itemCount =>
      (_hasHeader ? 1 : 0) + _entries.length + (_footer == null ? 0 : 1);

  /// The engine's items, oldest first: the header, the messages (with
  /// those leaving), the footer.
  Object _itemId(int index) {
    var i = index;
    if (_hasHeader) {
      if (i == 0) return _Slot.header;
      i--;
    }
    if (i < _entries.length) return _entries[i].id;
    return _Slot.footer;
  }

  Widget _buildItem(BuildContext context, int index) {
    var i = index;
    Widget child;
    if (_hasHeader && i == 0) {
      child = KeyedSubtree(
        key: const ValueKey<Object>(_Slot.header),
        child: widget.header!,
      );
    } else {
      if (_hasHeader) i--;
      child = i < _entries.length
          ? _buildEntry(context, i)
          : _buildFooter(context, _footer!);
    }
    // What lies over the list's ends is the list's padding, as a
    // `BoxScrollView` takes it, and not handed on to the messages.
    if (widget.padding == null) {
      child = MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: child,
      );
    }
    return child;
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context).chatListTheme;
    final direction = Directionality.of(context);
    final motions = _enginesMotions(Motion.of(context));
    final own = widget.padding == null;
    final padding =
        (widget.padding ?? theme.padding ?? const EdgeInsets.all(12)).resolve(
          direction,
        );
    // What the engine adds by itself, for the button to clear it too.
    final bottomInset = own
        ? MediaQuery.maybePaddingOf(context)?.bottom ?? 0
        : 0.0;

    Widget list = turns.TurnScrollView<Object>(
      controller: _scroll,
      itemCount: _itemCount,
      itemId: _itemId,
      itemBuilder: _buildItem,
      pinnedId: widget.pinnedId,
      initialItemId: widget.initialId,
      padding: padding,
      applyTopPadding: own,
      applyBottomPadding: own,
      itemSpacing: 0,
      jumpThreshold: theme.followDistance ?? 48,
      autoScrollMotion: _gliding ? motions.smooth : motions.rigid,
      followBottom: true,
      shiftWithBottomEdge: true,
      physics: widget.physics,
      keyboardDismissBehavior: widget.keyboardDismissBehavior,
      tailSliver: const _LayoutProbe(),
    );
    list = _RestOnBottom(
      enabled: widget.alignment == UnaChatListAlignment.bottom,
      child: list,
    );
    list = NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: NotificationListener<turns.TurnScrollNotification>(
          onNotification: _onTurnScroll,
          child: list,
        ),
      ),
    );
    if (!widget.showJumpToLatest) return list;

    final controller = _controller;
    void jump() => controller.scrollToEnd();
    return Stack(
      fit: StackFit.passthrough,
      children: [
        list,
        Positioned(
          left: padding.left,
          right: padding.right,
          bottom:
              padding.bottom + bottomInset + (theme.jumpToLatestMargin ?? 8),
          child: Center(
            child: ValueListenableBuilder<bool>(
              valueListenable: _showJump,
              builder: (context, show, child) => Entrance(
                visible: show,
                appear: false,
                origin: Alignment.bottomCenter,
                child: child!,
              ),
              child: ValueListenableBuilder<int>(
                valueListenable: controller.unseenCount,
                builder: (context, unseen, _) =>
                    widget.jumpToLatestBuilder?.call(context, unseen, jump) ??
                    UnaIndicatorBadge(
                      count: unseen,
                      visible: unseen > 0,
                      child: UnaIconButton.outline(
                        icon: const PhosphorIcon(
                          PhosphorIconsRegular.arrowDown,
                        ),
                        semanticLabel:
                            widget.jumpToLatestLabel ??
                            UnaLocalizations.of(context).chat.jumpToLatest,
                        // Opaque and lifted: the messages scroll under it.
                        style: UnaButtonTheme(
                          backgroundColor: UnaTheme.of(context)
                              .colorScheme
                              .card,
                          hoverBackgroundColor: UnaTheme.of(
                            context,
                          ).colorScheme.card,
                          shadows: UnaTheme.of(context).cardTheme.shadows,
                        ),
                        onPressed: jump,
                      ),
                    ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A message's arrival and departure: its height opening or closing on a
/// spring while it fades and grows from the corner its tail is in.
class _ChatListTransition extends StatefulWidget {
  const _ChatListTransition({
    required this.id,
    required this.scope,
    required this.leaving,
    required this.newest,
    required this.direction,
    required this.child,
    super.key,
  });

  final Object id;
  final _ChatScope scope;
  final bool leaving;

  /// Whether nothing is below it. Anything else is clipped to its opening
  /// height so that it is never drawn over the message under it.
  final bool newest;
  final UnaChatBubbleDirection? direction;
  final Widget child;

  @override
  State<_ChatListTransition> createState() => _ChatListTransitionState();
}

class _ChatListTransitionState extends State<_ChatListTransition>
    with SingleTickerProviderStateMixin {
  late final int? _order = widget.scope.entering.remove(widget.id);

  // 0 is not there; 1 is in place.
  late final _presence = SpringController(
    vsync: this,
    value: _order == null ? 1 : 0,
  );
  Timer? _delay;
  bool _started = false;

  // With reduced motion the height does not move and the presence is only
  // a fade.
  bool _fadeOnly = false;

  @override
  void initState() {
    super.initState();
    widget.scope.mounted.add(widget.id);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final order = _order;
    if (order == null) return;
    final motion = Motion.of(context);
    final theme = UnaTheme.of(context).chatListTheme;
    final stagger = theme.stagger ?? motion.fast ~/ 3;
    final wait = stagger * order;
    if (wait <= Duration.zero) {
      _run();
    } else {
      _delay = Timer(wait, _run);
    }
  }

  @override
  void didUpdateWidget(_ChatListTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.leaving != oldWidget.leaving) {
      _delay?.cancel();
      _run();
    }
  }

  void _run() {
    if (!mounted) return;
    final motion = Motion.of(context);
    final theme = UnaTheme.of(context).chatListTheme;
    _fadeOnly = motion.reduced;
    final enter = motion.reduced
        ? MotionSpring(duration: motion.fast)
        : theme.enterSpring ?? motion.snappy.copyWith(bounce: 0);
    if (!widget.leaving) {
      _presence.animateTo(1, spring: enter);
      return;
    }
    final exit = motion.reduced
        ? enter
        : theme.exitSpring ?? enter.scaled(2 / 3);
    final id = widget.id;
    final scope = widget.scope;
    _presence.animateTo(0, spring: exit).whenComplete(() {
      if (mounted && widget.leaving) scope.onGone(id);
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _presence.dispose();
    widget.scope.mounted.remove(widget.id);
    widget.scope.onDisposed(widget.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = Motion.of(context);
    final theme = UnaTheme.of(context).chatListTheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final direction = widget.direction;
    final still = motion.reduced || _fadeOnly;
    final fromScale = still
        ? 1.0
        : theme.enterScale ?? 1 - (1 - motion.overlayScale) * 2;
    // Only a received message comes in from the side; a sent one rises.
    final travel = still || direction != UnaChatBubbleDirection.incoming
        ? 0.0
        : (theme.enterTravel ?? motion.overlayTravel * 2) * (rtl ? 1 : -1);
    final origin = switch (direction) {
      UnaChatBubbleDirection.outgoing => AlignmentDirectional.bottomEnd,
      UnaChatBubbleDirection.incoming => AlignmentDirectional.bottomStart,
      null => AlignmentDirectional.bottomCenter,
    }.resolve(Directionality.of(context));

    // The same widgets whether it is moving or not, so the message keeps
    // its state; at rest each of them paints its child as it is.
    return AnimatedBuilder(
      animation: _presence.animation,
      builder: (context, child) {
        final p = _presence.value;
        final t = p.clamp(0.0, 1.0);
        final moving = t < 1;
        // A message on its way out is gone for every kind of input: it
        // takes no taps, no focus, and is not read.
        return IgnorePointer(
          ignoring: widget.leaving,
          child: ExcludeFocus(
            excluding: widget.leaving,
            child: ExcludeSemantics(
              excluding: widget.leaving,
              child: ClipRect(
                clipBehavior: moving && !still && !widget.newest
                    ? Clip.hardEdge
                    : Clip.none,
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: still ? 1 : t,
                  child: SizedBox(
                    width: double.infinity,
                    child: Opacity(
                      // Readable well before it has settled.
                      opacity: still ? t : (t / .6).clamp(0.0, 1.0),
                      child: Transform(
                        transform: Matrix4.identity()
                          ..translateByDouble(travel * (1 - t), 0, 0, 1)
                          ..scaleByDouble(
                            fromScale + (1 - fromScale) * p,
                            fromScale + (1 - fromScale) * p,
                            1,
                            1,
                          ),
                        alignment: origin,
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Rests a conversation shorter than its viewport against the bottom.
///
/// The engine lays a list that does not fill its viewport out from the
/// top. This paints, hit-tests and reports the whole view lower by what
/// the list leaves empty, which it measures from the viewport's slivers
/// when it paints: every one of them is laid out when the list is that
/// short. A list that scrolls is drawn where it is.
///
/// The viewport is a relayout and a repaint boundary, so a message that
/// grows lays out and paints the viewport alone; the [_LayoutProbe] at the
/// end of the list, laid out with it every time, asks this to paint again.
class _RestOnBottom extends SingleChildRenderObjectWidget {
  const _RestOnBottom({required this.enabled, required super.child});

  final bool enabled;

  @override
  _RenderRestOnBottom createRenderObject(BuildContext context) =>
      _RenderRestOnBottom(enabled: enabled);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderRestOnBottom renderObject,
  ) {
    renderObject.enabled = enabled;
  }
}

class _RenderRestOnBottom extends RenderProxyBox {
  _RenderRestOnBottom({required bool enabled}) : _enabled = enabled;

  bool get enabled => _enabled;
  bool _enabled;
  set enabled(bool value) {
    if (value == _enabled) return;
    _enabled = value;
    markNeedsPaint();
  }

  /// How far down the view was last drawn.
  double _shift = 0;

  RenderViewport? _viewport;

  RenderViewport? _findViewport() {
    final cached = _viewport;
    if (cached != null && cached.attached && _isAbove(cached)) return cached;
    RenderViewport? found;
    void visit(RenderObject object) {
      if (found != null) return;
      if (object is RenderViewport && object.offset is ScrollPosition) {
        found = object;
        return;
      }
      object.visitChildren(visit);
    }

    if (child != null) visit(child!);
    return _viewport = found;
  }

  bool _isAbove(RenderObject object) {
    var node = object.parent;
    while (node != null) {
      if (identical(node, this)) return true;
      node = node.parent;
    }
    return false;
  }

  double _measure() {
    if (!_enabled) return 0;
    final viewport = _findViewport();
    if (viewport == null) return 0;
    final position = viewport.offset as ScrollPosition;
    if (!position.hasContentDimensions ||
        !position.hasViewportDimension ||
        position.maxScrollExtent - position.minScrollExtent >
            precisionErrorTolerance) {
      return 0;
    }
    var extent = 0.0;
    var sliver = viewport.firstChild;
    while (sliver != null) {
      extent += sliver.geometry?.scrollExtent ?? 0;
      sliver = viewport.childAfter(sliver);
    }
    return math.max(0, position.viewportDimension - extent);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _shift = _measure();
    if (child != null) context.paintChild(child!, offset.translate(0, _shift));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: Offset(0, _shift),
      position: position,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(0, _shift, 0, 1);
  }
}

/// An empty sliver at the end of the list that tells the
/// [_RenderRestOnBottom] above it when the list has been laid out again.
class _LayoutProbe extends LeafRenderObjectWidget {
  const _LayoutProbe();

  @override
  _RenderLayoutProbe createRenderObject(BuildContext context) =>
      _RenderLayoutProbe();
}

class _RenderLayoutProbe extends RenderSliver {
  @override
  void performLayout() {
    geometry = SliverGeometry.zero;
    var node = parent;
    while (node != null && node is! _RenderRestOnBottom) {
      node = node.parent;
    }
    if (node case final _RenderRestOnBottom rest when rest.enabled) {
      rest.markNeedsPaint();
    }
  }
}
