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
