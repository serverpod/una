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
