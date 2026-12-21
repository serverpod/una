# Markdown

Markdown as an assistant writes it. `UnaMarkdown` renders GitHub-flavoured Markdown in the app theme: headings, lists and task lists, fenced code, tables, quotes, alerts, links, images and footnotes. It can be selected and copied, and it shows a reply while it is still streaming in. It takes the ambient text style, so inside a `UnaChatBubble` it writes in the bubble's ink, with code, tables and quotes washed in it. It is a package of its own, `una_markdown` (`flutter pub add una_markdown`, then `import 'package:una_markdown/una_markdown.dart'`), which needs Flutter 3.50 where una itself runs on 3.47; its theme, `UnaMarkdownTheme`, is una's.

## A document

Select any of it with a mouse or a long press, and copy it as text or as Markdown from the selection toolbar or menu. A code block has a button that copies its code (`UnaMarkdownTheme.showCodeCopyButton`), and `codeHighlighter` colours it. Links do nothing until `onLinkTap` says what they open. una bundles no fonts, so code is in the platform's monospace face unless `UnaMarkdownTheme.codeTextStyle` names one.

```dart
import 'package:flutter/widgets.dart';
import 'package:una_markdown/una_markdown.dart';

/// GitHub-flavoured Markdown in the app's theme: headings, lists, code,
/// tables, quotes and alerts. Select any of it and copy it as text or as
/// Markdown; a code block copies its code with one tap.
class MarkdownBasicExample extends StatelessWidget {
  const MarkdownBasicExample({super.key});

  static const _document = '''
## Connecting to the server

Create **one client** for the whole app, and keep it for its lifetime:

```dart
final client = Client('https://api.example.com/')
  ..connectivityMonitor = FlutterConnectivityMonitor();
```

1. Sign in with `client.auth.signIn()` before calling anything else.
2. Keep the session in [secure storage](https://example.com/storage).
   - Refresh it when the app resumes.

- [x] Client created
- [ ] Signed in

| Call | Costs |
| --- | --- |
| `signIn` | one request |
| `refresh` | nothing, while the session is valid |

> [!WARNING]
> Never ship the admin key in an app.

Press <kbd>⌘</kbd> <kbd>K</kbd> to search the docs.
''';

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: const UnaMarkdown(_document),
    );
  }
}
```

## A reply streaming in

Pass the whole text received so far each time more arrives, with `streaming: true` until it is complete. Only the block at the end is parsed again, so a long reply costs no more per chunk than a short one. What is unfinished at the end is held back rather than shown raw: a `**` waiting for its pair, half a link, the first row of a table. Put a `UnaMarkdownSelectionArea` around a conversation to select across its replies.

```dart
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
```
