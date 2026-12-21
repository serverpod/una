import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_markdown/una_markdown.dart';

/// An assistant's reply streamed in a few characters at a time. What is
/// not finished yet — a `**` waiting for its pair, half a link, a table's
/// first row — is held back, so the reply never shows its own syntax.
class MarkdownStreamExample extends StatefulWidget {
  const MarkdownStreamExample({super.key});

  @override
  State<MarkdownStreamExample> createState() => _MarkdownStreamExampleState();
}

class _MarkdownStreamExampleState extends State<MarkdownStreamExample> {
  static const _reply = '''
Here is a **short plan** for the release, with the [changelog](https://example.com/changelog) to follow:

| Step | Owner | When |
| --- | --- | --- |
| Freeze the branch | Ada | Monday |
| Run the *full* suite | CI | Tuesday |
| Publish | Omar | Wednesday |

```sh
flutter pub publish --dry-run
```

> Anything that fails on Tuesday moves the release by a day.
''';

  String _received = '';
  Timer? _timer;

  bool get _streaming => _received.length < _reply.length;

  @override
  void initState() {
    super.initState();
    _play();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _play() {
    _timer?.cancel();
    setState(() => _received = '');
    // A stand-in for a model: uneven chunks at uneven intervals.
    void more() {
      final at = _received.length;
      if (at >= _reply.length) return;
      final next = (at + 3 + (at * 7) % 9).clamp(0, _reply.length);
      setState(() => _received = _reply.substring(0, next));
      _timer = Timer(Duration(milliseconds: 25 + (at * 31) % 70), more);
    }

    _timer = Timer(const Duration(milliseconds: 300), more);
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: UnaColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: GapSize.md,
        children: [
          SizedBox(
            height: 400,
            child: Align(
              alignment: Alignment.topCenter,
              child: UnaChatBubble(
                maxWidth: double.infinity,
                child: _received.isEmpty
                    ? const UnaTypingIndicator()
                    : UnaMarkdown(_received, streaming: _streaming),
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: UnaButton.outline(
              onPressed: _play,
              child: const Text('Replay'),
            ),
          ),
        ],
      ),
    );
  }
}
