import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/markdown/markdown_basic.dart';
import 'package:example/docs/examples/markdown/markdown_stream.dart';

final markdownDoc = ComponentDoc(
  slug: 'markdown',
  title: 'Markdown',
  description:
      'Markdown as an assistant writes it. `UnaMarkdown` renders GitHub-'
      'flavoured Markdown in the app theme: headings, lists and task lists, '
      'fenced code, tables, quotes, alerts, links, images and footnotes. It '
      'can be selected and copied, and it shows a reply while it is still '
      'streaming in. It takes the ambient text style, so inside a '
      '`UnaChatBubble` it writes in the bubble\'s ink, with code, tables '
      'and quotes washed in it. It is a package of its own, `una_markdown` '
      '(`flutter pub add una_markdown`, then '
      '`import \'package:una_markdown/una_markdown.dart\'`), which needs '
      'Flutter 3.50 where una itself runs on 3.47; its theme, '
      '`UnaMarkdownTheme`, is una\'s.',
  examples: [
    ComponentExample(
      id: 'markdown_basic',
      title: 'A document',
      description:
          'Select any of it with a mouse or a long press, and copy it as '
          'text or as Markdown from the selection toolbar or menu. A code '
          'block has a button that copies its code '
          '(`UnaMarkdownTheme.showCodeCopyButton`), and `codeHighlighter` '
          'colours it. Links do nothing until `onLinkTap` says what they '
          'open. una bundles no fonts, so code is in the platform\'s '
          'monospace face unless `UnaMarkdownTheme.codeTextStyle` names one.',
      minPreviewHeight: 640,
      builder: (_) => const MarkdownBasicExample(),
    ),
    ComponentExample(
      id: 'markdown_stream',
      title: 'A reply streaming in',
      description:
          'Pass the whole text received so far each time more arrives, with '
          '`streaming: true` until it is complete. Only the block at the end '
          'is parsed again, so a long reply costs no more per chunk than a '
          'short one. What is unfinished at the end is held back rather '
          'than shown raw: a `**` waiting for its pair, half a link, the '
          'first row of a table. Put a `UnaMarkdownSelectionArea` around a '
          'conversation to select across its replies.',
      minPreviewHeight: 480,
      builder: (_) => const MarkdownStreamExample(),
    ),
  ],
);
