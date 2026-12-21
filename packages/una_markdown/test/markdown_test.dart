import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown_kit/markdown_kit.dart' as md;
import 'package:una/una.dart';
import 'package:una_markdown/una_markdown.dart';

import 'una_harness.dart';

/// The text of every paragraph `markdown_kit` laid out, in order.
List<InlineSpan> _paragraphs(WidgetTester tester) => [
  for (final paragraph in tester.widgetList<md.SelectableParagraph>(
    find.byType(md.SelectableParagraph),
  ))
    paragraph.text,
];

String _text(WidgetTester tester) =>
    _paragraphs(tester).map((span) => span.toPlainText()).join('\n');

/// The style of the first run of [text] in any paragraph.
TextStyle? _styleOf(WidgetTester tester, String text) {
  TextStyle? found;
  for (final span in _paragraphs(tester)) {
    TextStyle? inherited;
    span.visitChildren((child) {
      if (found != null) return false;
      if (child is TextSpan) {
        inherited = child.style ?? inherited;
        if (child.text != null && child.text!.contains(text)) {
          found = child.style ?? inherited;
          return false;
        }
      }
      return true;
    });
    if (found != null) break;
  }
  return found;
}

md.MarkdownThemeData _markdownTheme(WidgetTester tester) =>
    tester.widget<md.MarkdownView>(find.byType(md.MarkdownView).first).theme!;

void main() {
  testWidgets('renders headings, emphasis, lists, code and tables', (
    tester,
  ) async {
    await pumpUna(
      tester,
      const SingleChildScrollView(
        child: UnaMarkdown('''
# Title

Some **bold** and *slanted* text with `code`.

- one
- two

```dart
void main() {}
```

| a | b |
| - | - |
| 1 | 2 |
'''),
      ),
    );
    final text = _text(tester);
    expect(text, contains('Title'));
    expect(text, contains('bold'));
    expect(text, contains('void main() {}'));
    // The syntax is gone.
    expect(text, isNot(contains('**')));
    expect(text, isNot(contains('```')));
    expect(find.text('dart'), findsOneWidget);

    final theme = UnaTheme.of(tester.element(find.byType(UnaMarkdown)));
    expect(_styleOf(tester, 'Title')!.fontSize, theme.textTheme.h3.fontSize);
    expect(_styleOf(tester, 'bold')!.fontWeight, FontWeight.w700);
    expect(_styleOf(tester, 'slanted')!.fontStyle, FontStyle.italic);
  });

  testWidgets('writes in the ambient ink, and links take the primary colour '
      'only on the page', (tester) async {
    const red = Color(0xffcc0000);
    await pumpUna(
      tester,
      const Column(
        children: [
          UnaMarkdown('On the [page](https://a.b).'),
          DefaultTextStyle(
            style: TextStyle(color: red, fontSize: 13),
            child: UnaMarkdown('In a [bubble](https://a.b).'),
          ),
        ],
      ),
    );
    final theme = UnaTheme.of(tester.element(find.byType(UnaMarkdown).first));
    expect(_styleOf(tester, 'page')!.color, theme.colorScheme.primary);
    expect(_styleOf(tester, 'bubble')!.color, red);
    expect(_styleOf(tester, 'In a')!.color, red);
    expect(_styleOf(tester, 'In a')!.fontSize, 13);
    final bubble = tester
        .widget<md.MarkdownView>(find.byType(md.MarkdownView).last)
        .theme!;
    // Code is washed in the bubble's ink, not the page's.
    expect(
      bubble.codeBlockStyle.backgroundColor,
      red.withValues(alpha: red.a * .06),
    );
  });

  testWidgets('a reply still streaming holds back what is unfinished', (
    tester,
  ) async {
    Widget reply(String text, {required bool streaming}) => SizedBox(
      width: 400,
      child: UnaMarkdown(text, streaming: streaming),
    );
    await pumpUna(tester, reply('Here is **so', streaming: true));
    expect(_text(tester), isNot(contains('**')));

    await pumpUna(
      tester,
      reply('Here is **something** [a li', streaming: true),
    );
    expect(_text(tester), contains('something'));
    expect(_text(tester), isNot(contains('[a li')));
    expect(_styleOf(tester, 'something')!.fontWeight, FontWeight.w700);

    await pumpUna(
      tester,
      reply('Here is **something** [a link](https://a.b).', streaming: false),
    );
    expect(_text(tester), contains('a link'));
  });

  testWidgets('a code block copies its code', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpUna(
      tester,
      const SizedBox(width: 400, child: UnaMarkdown('```\nprint(1);\n```')),
    );
    final button = find.bySemanticsLabel('Copy code');
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.pump();
    expect(copied, 'print(1);');
    expect(find.bySemanticsLabel('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.bySemanticsLabel('Copy code'), findsOneWidget);

    await pumpUna(
      tester,
      const SizedBox(
        width: 400,
        child: UnaMarkdown(
          '```\nprint(1);\n```',
          style: UnaMarkdownTheme(showCodeCopyButton: false),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Copy code'), findsNothing);
  });

  testWidgets('a link calls onLinkTap with its destination', (tester) async {
    final tapped = <String>[];
    await pumpUna(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: UnaMarkdown(
          '[here](https://example.com/x)',
          onLinkTap: tapped.add,
        ),
      ),
    );
    await tester.tap(find.byType(md.SelectableParagraph));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tapped, ['https://example.com/x']);
  });

  testWidgets('a highlighter colours code blocks', (tester) async {
    const keyword = Color(0xff0000ff);
    await pumpUna(
      tester,
      SizedBox(
        width: 400,
        child: UnaMarkdown(
          '```dart\nfinal x = 1;\n```',
          codeHighlighter: (context, code, language, style) {
            expect(language, 'dart');
            return [
              TextSpan(
                text: code.substring(0, 5),
                style: const TextStyle(color: keyword),
              ),
              TextSpan(text: code.substring(5)),
            ];
          },
        ),
      ),
    );
    expect(_styleOf(tester, 'final')!.color, keyword);
  });

  testWidgets('the derived theme is made once per theme and ink', (
    tester,
  ) async {
    Widget markdown(String text) =>
        Column(children: [UnaMarkdown(text), UnaMarkdown('$text!')]);
    await pumpUna(tester, markdown('a'));
    final first = _markdownTheme(tester);
    await pumpUna(tester, markdown('b'));
    expect(identical(_markdownTheme(tester), first), isTrue);
    final views = tester.widgetList<md.MarkdownView>(
      find.byType(md.MarkdownView),
    );
    expect(identical(views.first.theme, views.last.theme), isTrue);
    expect(identical(views.first.builders, views.last.builders), isFalse);
  });

  testWidgets('the theme reaches it, and a style overrides the theme', (
    tester,
  ) async {
    await pumpUna(
      tester,
      const UnaMarkdown(
        '# Big\n\nbody',
        style: UnaMarkdownTheme(blockSpacing: 30),
      ),
      theme: UnaThemeData(
        markdownTheme: const UnaMarkdownTheme(
          h1Style: TextStyle(fontSize: 40),
          blockSpacing: 20,
        ),
      ),
    );
    expect(_styleOf(tester, 'Big')!.fontSize, 40);
    expect(_markdownTheme(tester).blockSpacing, 30);
  });

  testWidgets("a long press selects, and una's toolbar offers Copy", (
    tester,
  ) async {
    await pumpUna(
      tester,
      const Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          child: UnaMarkdown('Some words to select here.'),
        ),
      ),
    );
    final at =
        tester.getTopLeft(find.byType(md.SelectableParagraph)) +
        const Offset(20, 8);
    final gesture = await tester.startGesture(at);
    await tester.pump(const Duration(milliseconds: 700));
    await gesture.up();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(UnaTextSelectionToolbar), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('bold and italic come from their own face of a font '
      'registered per weight', (tester) async {
    await pumpUna(
      tester,
      const UnaMarkdown('Some **bold** and *slanted* text, and ### no'),
      theme: UnaThemeData(
        textTheme: UnaTextTheme.fromGoogleFont(_perWeightFont),
      ),
    );
    final bold = _styleOf(tester, 'bold')!;
    expect(bold.fontWeight, FontWeight.w700);
    expect(bold.fontFamily, 'Fake_700');
    final slanted = _styleOf(tester, 'slanted')!;
    expect(slanted.fontFamily, 'Fake_400i');
  });

  testWidgets('a selection area spans several', (tester) async {
    await pumpUna(
      tester,
      const UnaMarkdownSelectionArea(
        child: Column(children: [UnaMarkdown('one'), UnaMarkdown('two')]),
      ),
    );
    final scopes = find.byType(md.MarkdownSelectionScope);
    // One scope, the area's: the replies join it rather than making their
    // own.
    expect(scopes, findsOneWidget);
  });
}

TextStyle _perWeightFont({
  TextStyle? textStyle,
  Color? color,
  Color? backgroundColor,
  double? fontSize,
  FontWeight? fontWeight,
  FontStyle? fontStyle,
  double? letterSpacing,
  double? wordSpacing,
  TextBaseline? textBaseline,
  double? height,
  Locale? locale,
  Paint? foreground,
  Paint? background,
  List<Shadow>? shadows,
  List<FontFeature>? fontFeatures,
  TextDecoration? decoration,
  Color? decorationColor,
  TextDecorationStyle? decorationStyle,
  double? decorationThickness,
}) {
  final weight = fontWeight ?? textStyle?.fontWeight ?? FontWeight.w400;
  final style = fontStyle ?? textStyle?.fontStyle ?? FontStyle.normal;
  final italic = style == FontStyle.italic ? 'i' : '';
  return (textStyle ?? const TextStyle()).copyWith(
    fontFamily: 'Fake_${weight.value}$italic',
    fontWeight: weight,
    fontStyle: style,
  );
}
