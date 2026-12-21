# Chat List

A conversation as a lazily built list of messages, anchored to the newest. `UnaChatList` is generic over your message type and controlled by its parent. Give it the messages, oldest first, an `idOf` and an `itemBuilder`. It animates what is added, removed or resized, keeps the end in view while the reader is there, and holds the view still once they have scrolled away. It goes to any message, however long the conversation, without building the ones between.

## Messages arriving

A new message opens its height on a spring, so the ones above glide up, while it grows out of the corner its tail is in. `directionOf` says which side that is. `sameGroup` sets a run of one sender tighter, and `item.isLastInGroup` tells the builder which bubble keeps the tail. A reply that starts as a `UnaTypingIndicator` and becomes text keeps its id, so it is one bubble changing size, not two messages.

```dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A conversation the two buttons add to. A message that arrives opens its
/// height on a spring while it grows out of its tail corner; the reply
/// starts as three dots and becomes text in the same bubble.
class ChatListBasicExample extends StatefulWidget {
  const ChatListBasicExample({super.key});

  @override
  State<ChatListBasicExample> createState() => _ChatListBasicExampleState();
}

typedef _Message = ({int id, String? text, bool mine});

class _ChatListBasicExampleState extends State<ChatListBasicExample> {
  static const _lines = [
    'Did the research summary come through?',
    'It did, thank you. Reading it now.',
    'The part about onboarding is what we needed for Thursday.',
    'Quote it in the deck if you like.',
  ];

  var _messages = <_Message>[
    (id: 0, text: 'Morning!', mine: false),
    (id: 1, text: 'Morning. Coffee first.', mine: true),
  ];
  var _next = 2;
  Timer? _reply;

  @override
  void dispose() {
    _reply?.cancel();
    super.dispose();
  }

  // The list is controlled: replace the list, and it animates the change.
  void _send() => setState(() {
    final text = _lines[_next % _lines.length];
    _messages = [..._messages, (id: _next++, text: text, mine: true)];
  });

  void _receive() {
    if (_reply != null) return;
    // No text yet: they are typing.
    final id = _next++;
    setState(
      () => _messages = [..._messages, (id: id, text: null, mine: false)],
    );
    _reply = Timer(const Duration(milliseconds: 1400), () {
      _reply = null;
      setState(() {
        _messages = [
          for (final message in _messages)
            if (message.id == id)
              (id: id, text: _lines[id % _lines.length], mine: false)
            else
              message,
        ];
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: UnaColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: GapSize.md,
        children: [
          SizedBox(
            height: 320,
            child: UnaChatList<_Message>(
              messages: _messages,
              idOf: (message) => message.id,
              directionOf: (message) => message.mine
                  ? UnaChatBubbleDirection.outgoing
                  : UnaChatBubbleDirection.incoming,
              // A run of one sender is set tighter and shares one tail.
              sameGroup: (a, b) => a.mine == b.mine,
              itemBuilder: (context, item) {
                final (id: _, :text, :mine) = item.message;
                return UnaChatBubble(
                  direction: mine
                      ? UnaChatBubbleDirection.outgoing
                      : UnaChatBubbleDirection.incoming,
                  showTail: item.isLastInGroup,
                  child: mine
                      ? Text(text!)
                      : UnaStreamingText(
                          text ?? '',
                          streaming: text == null,
                          placeholder: const UnaTypingIndicator(),
                        ),
                );
              },
            ),
          ),
          UnaRow(
            mainAxisAlignment: MainAxisAlignment.end,
            gap: GapSize.sm,
            children: [
              UnaButton.outline(
                onPressed: _receive,
                child: const Text('Receive'),
              ),
              UnaButton(onPressed: _send, child: const Text('Send')),
            ],
          ),
        ],
      ),
    );
  }
}
```

## Following a streamed reply

While the reader is within `UnaChatListTheme.followDistance` of the end, the list follows content that grows. Scroll back while the reply is still being written and the view holds exactly where it is. A `UnaChatListController` reports `atEnd` and `unseenCount` and scrolls back with `scrollToEnd`, which is what the round button does; pass `showJumpToLatest: false` to hide it or a `jumpToLatestBuilder` for your own.

```dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A reply streamed into the newest bubble. The list follows it down while
/// you are at the end; scroll up while it writes and the view holds still,
/// with a button back to the latest.
class ChatListStreamExample extends StatefulWidget {
  const ChatListStreamExample({super.key});

  @override
  State<ChatListStreamExample> createState() => _ChatListStreamExampleState();
}

class _ChatListStreamExampleState extends State<ChatListStreamExample> {
  static const _answer =
      'A list that is anchored to its end behaves like a conversation: what '
      'arrives pushes the rest up, and the newest line is always the one '
      'you are reading. That holds while a reply is still being written, a '
      'few words at a time. Scroll back and it lets go, because now you '
      'are reading something else, and it keeps that exactly where it is '
      'until you come back to the end.';

  // Each reply keeps its text in a controller, so a bubble that is
  // scrolled out of the lazy list and built again loses nothing.
  final _replies = <UnaStreamingTextController>[];
  Timer? _timer;

  bool get _writing => _replies.isNotEmpty && !_replies.last.isDone;

  @override
  void dispose() {
    _timer?.cancel();
    for (final reply in _replies) {
      reply.dispose();
    }
    super.dispose();
  }

  void _ask() {
    final reply = UnaStreamingTextController();
    setState(() => _replies.add(reply));
    // A stand-in for a model: a few words at a time, unevenly.
    final words = _answer.split(' ');
    var word = 0;
    void more() {
      if (word >= words.length) return setState(reply.complete);
      final count = 1 + (word * 7) % 5;
      reply.append('${words.skip(word).take(count).join(' ')} ');
      word += count;
      _timer = Timer(Duration(milliseconds: 40 + (word * 37) % 160), more);
    }

    _timer = Timer(const Duration(milliseconds: 600), more);
  }

  void _stop() {
    _timer?.cancel();
    // What has arrived stays, as a finished message.
    setState(_replies.last.stop);
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: UnaColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: GapSize.md,
        children: [
          SizedBox(
            height: 320,
            child: UnaChatList<int>(
              // Questions are even, the replies to them odd.
              messages: [for (var i = 0; i < _replies.length * 2; i++) i],
              idOf: (index) => index,
              directionOf: (index) => index.isEven
                  ? UnaChatBubbleDirection.outgoing
                  : UnaChatBubbleDirection.incoming,
              itemBuilder: (context, item) => item.message.isEven
                  ? const UnaChatBubble(
                      direction: UnaChatBubbleDirection.outgoing,
                      child: Text('How does the list follow a reply?'),
                    )
                  : UnaChatBubble(
                      child: UnaStreamingText.controller(
                        _replies[item.message ~/ 2],
                        placeholder: const UnaTypingIndicator(),
                      ),
                    ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _writing
                ? UnaButton.outline(onPressed: _stop, child: const Text('Stop'))
                : UnaButton(onPressed: _ask, child: const Text('Ask')),
          ),
        ],
      ),
    );
  }
}
```

## An assistant

The question just asked is the `pinnedId`: it glides to the top of the view and stays there while the answer streams in below it, a `UnaMarkdown` (from `una_markdown`) that is still `streaming`. Once the answer is taller than the view the list follows its end; a scroll by the reader lets go of the pin. A `UnaMarkdownSelectionArea` around the list lets a selection run across the answers.

```dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_markdown/una_markdown.dart';

/// A conversation with an assistant. The question just asked is pinned to
/// the top while its answer streams in below it as Markdown; once the
/// answer outgrows the view, the list follows its end.
class ChatListAssistantExample extends StatefulWidget {
  const ChatListAssistantExample({super.key});

  @override
  State<ChatListAssistantExample> createState() =>
      _ChatListAssistantExampleState();
}

class _Turn {
  _Turn(this.id, this.question);

  final int id;
  final String question;
  String answer = '';
  bool done = false;
}

class _ChatListAssistantExampleState extends State<ChatListAssistantExample> {
  static const _questions = [
    'How do I keep a reply in view while it streams?',
    'And how do I load older messages?',
  ];

  static const _answer = '''
Give the list the id of the question as its **`pinnedId`**:

1. The question glides to the top of the view.
2. The answer grows below it, with the rest of the view kept for it.
3. Once the answer is taller than the view, the list follows its end.

```dart
UnaChatList<Turn>(
  messages: turns,
  idOf: (turn) => turn.id,
  pinnedId: asking?.id,
  itemBuilder: (context, item) => ...,
)
```

> [!TIP]
> Scroll while it writes and the pin lets go: the view stays where you
> put it.
''';

  final _turns = <_Turn>[];
  Timer? _timer;

  bool get _writing => _turns.isNotEmpty && !_turns.last.done;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _ask() {
    final turn = _Turn(_turns.length, _questions[_turns.length % 2]);
    setState(() => _turns.add(turn));
    // A stand-in for a model: a few characters at a time, unevenly.
    var at = 0;
    void more() {
      if (at >= _answer.length) return setState(() => turn.done = true);
      at = (at + 6 + (at * 7) % 11).clamp(0, _answer.length);
      setState(() => turn.answer = _answer.substring(0, at));
      _timer = Timer(Duration(milliseconds: 30 + (at * 13) % 60), more);
    }

    _timer = Timer(const Duration(milliseconds: 500), more);
  }

  @override
  Widget build(BuildContext context) {
    // Each turn is two messages: the question (an even id) and its answer.
    final messages = [
      for (final turn in _turns) ...[turn.id * 2, turn.id * 2 + 1],
    ];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: UnaColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: GapSize.md,
        children: [
          SizedBox(
            height: 380,
            child: UnaMarkdownSelectionArea(
              child: UnaChatList<int>(
                messages: messages,
                idOf: (id) => id,
                // The newest question, while its answer is being written.
                pinnedId: _writing ? _turns.last.id * 2 : null,
                alignment: UnaChatListAlignment.top,
                directionOf: (id) => id.isEven
                    ? UnaChatBubbleDirection.outgoing
                    : UnaChatBubbleDirection.incoming,
                itemBuilder: (context, item) {
                  final turn = _turns[item.message ~/ 2];
                  if (item.message.isEven) {
                    return UnaChatBubble(
                      direction: UnaChatBubbleDirection.outgoing,
                      child: Text(turn.question),
                    );
                  }
                  // An assistant's answer is the page's, not a bubble.
                  return turn.answer.isEmpty
                      ? const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: UnaTypingIndicator(),
                        )
                      : UnaMarkdown(turn.answer, streaming: !turn.done);
                },
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: UnaButton(
              onPressed: _writing ? null : _ask,
              child: const Text('Ask'),
            ),
          ),
        ],
      ),
    );
  }
}
```

## A long history

`onStartReached` asks for an older page as the reader nears the oldest message loaded, once for each length of the list; added at the start, the page appears without moving the view by a pixel. `UnaChatListController.scrollTo` goes to any message that is loaded, at an `alignment` between the top and the bottom of the view, skipping most of the way without building what it passes. `initialId` opens the list on a message instead of the newest.

```dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A long history, loaded a page at a time as you scroll up, and a way to
/// any message in it, however far back.
class ChatListHistoryExample extends StatefulWidget {
  const ChatListHistoryExample({super.key});

  @override
  State<ChatListHistoryExample> createState() => _ChatListHistoryExampleState();
}

class _ChatListHistoryExampleState extends State<ChatListHistoryExample> {
  static const _total = 400;
  static const _page = 40;

  final _chat = UnaChatListController();

  // The newest page to start with; older ones come in front of it.
  late var _messages = [for (var i = _total - _page; i < _total; i++) i];
  bool _loading = false;

  @override
  void dispose() {
    _chat.dispose();
    super.dispose();
  }

  Future<void> _loadOlder() async {
    final first = _messages.first;
    if (_loading || first == 0) return;
    setState(() => _loading = true);
    // A stand-in for a request.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() {
      _messages = [
        for (var i = (first - _page).clamp(0, first); i < first; i++) i,
        ..._messages,
      ];
      _loading = false;
    });
  }

  Future<void> _goTo(int id) async {
    // A message not loaded yet is loaded first.
    if (id < _messages.first) {
      setState(() => _messages = [for (var i = id; i < _total; i++) i]);
      await WidgetsBinding.instance.endOfFrame;
    }
    await _chat.scrollTo(id, alignment: .5);
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: UnaColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: GapSize.md,
        children: [
          SizedBox(
            height: 320,
            child: UnaChatList<int>(
              messages: _messages,
              idOf: (id) => id,
              controller: _chat,
              onStartReached: _loadOlder,
              header: _messages.first == 0
                  ? const Center(child: Text('The start of the conversation'))
                  : const Center(child: UnaSpinner()),
              directionOf: (id) => id % 3 == 0
                  ? UnaChatBubbleDirection.outgoing
                  : UnaChatBubbleDirection.incoming,
              itemBuilder: (context, item) => UnaChatBubble(
                direction: item.message % 3 == 0
                    ? UnaChatBubbleDirection.outgoing
                    : UnaChatBubbleDirection.incoming,
                child: Text('Message ${item.message + 1}'),
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              UnaButton.outline(
                onPressed: () => _goTo(0),
                child: const Text('First message'),
              ),
              UnaButton.outline(
                onPressed: () => _goTo(_total - 100),
                child: const Text('Message 300'),
              ),
              UnaButton.outline(
                onPressed: _chat.scrollToEnd,
                child: const Text('Latest'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```
