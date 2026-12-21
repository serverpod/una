# una_markdown

Markdown for [una](https://pub.dev/packages/una): `UnaMarkdown` renders an
assistant's replies in the app theme, while they stream in, and
`UnaMarkdownSelectionArea` lets a selection run across several of them.

GitHub-flavoured Markdown: headings, lists and task lists, fenced code,
tables, quotes and alerts, links, images, footnotes, `<details>` and inline
maths. It takes the ambient text style, so inside a `UnaChatBubble` it
writes in the bubble's ink. What is unfinished at the end of a streaming
reply (a `**` waiting for its pair, half a link) is held back rather than
shown raw, and only the last block is parsed again as more arrives.

It is a package of its own because its parser,
[`markdown_kit`](https://pub.dev/packages/markdown_kit), needs Flutter 3.50,
where una itself runs on Flutter 3.47.

## Use

```bash
flutter pub add una una_markdown
```

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_markdown/una_markdown.dart';

class Reply extends StatelessWidget {
  const Reply({required this.text, required this.streaming, super.key});

  final String text;
  final bool streaming;

  @override
  Widget build(BuildContext context) {
    return UnaChatBubble(
      child: UnaMarkdown(text, streaming: streaming),
    );
  }
}
```

It is themed by una: `UnaMarkdownTheme`, set on `UnaThemeData.markdownTheme`
or per widget with `style:`. The
[component library](https://una.serverpod.dev/) has its page, with examples,
and una's skill for coding agents covers it.

## Licence

MIT, as una. See [LICENSE](LICENSE).
