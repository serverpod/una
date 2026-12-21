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
