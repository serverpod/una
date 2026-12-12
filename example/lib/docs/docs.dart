import 'dart:math' as math;

import 'package:example/common/code_style.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:syntax_highlight/syntax_highlight.dart';
import 'package:una/una.dart';

/// One documented component: what the sidebar lists and a doc page renders.
class ComponentDoc {
  const ComponentDoc({
    required this.slug,
    required this.title,
    required this.description,
    this.examples = const [],
    this.body,
  });

  /// Stable identifier, also the examples' directory name.
  final String slug;

  final String title;

  /// One or two sentences under the title.
  final String description;

  final List<ComponentExample> examples;

  /// Extra content below the examples (or instead of them).
  final WidgetBuilder? body;
}

/// One example on a doc page: a live preview plus its source file.
///
/// The source shown is the *actual file* the preview widget lives in —
/// `lib/docs/examples/<slug>/<id>.dart`, bundled as an asset — so the code on
/// screen can never drift from the code that runs.
class ComponentExample {
  const ComponentExample({
    required this.id,
    required this.title,
    this.description,
    required this.builder,
    this.minPreviewHeight = 220,
    this.padding = const EdgeInsets.all(32),
  });

  /// The example's file name without extension.
  final String id;

  final String title;
  final String? description;
  final WidgetBuilder builder;
  final double minPreviewHeight;
  final EdgeInsetsGeometry padding;

  String assetPath(String slug) => 'lib/docs/examples/$slug/$id.dart';
}

/// A titled section of the docs sidebar.
///
/// A section lists its [items] first, then its [categories], each a fold of
/// pages of its own: the component reference is one section with an
/// overview page and a category per kind of component.
class DocGroup {
  const DocGroup({
    required this.title,
    required this.items,
    this.categories = const [],
  });

  final String title;

  /// The pages listed directly under the section's heading.
  final List<ComponentDoc> items;

  /// The folds of pages after [items].
  final List<DocCategory> categories;

  /// Every page of the section, in sidebar order.
  List<ComponentDoc> get pages => [
    ...items,
    for (final category in categories) ...category.items,
  ];
}

/// One kind of component — actions, overlays, lists — as the sidebar folds
/// it and the overview page shows it.
class DocCategory {
  const DocCategory({
    required this.title,
    required this.icon,
    required this.description,
    required this.items,
  });

  final String title;
  final IconData icon;

  /// One sentence saying what the category's components are for.
  final String description;

  /// The pages, alphabetical by title.
  final List<ComponentDoc> items;

  /// This category with only [items].
  DocCategory withItems(List<ComponentDoc> items) => DocCategory(
    title: title,
    icon: icon,
    description: description,
    items: items,
  );
}

/// Loads the Dart grammar and highlighter theme once, before the app runs.
class CodeHighlighter {
  CodeHighlighter._();

  static Highlighter? _dart;

  static Future<void> ensureInitialized() async {
    if (_dart != null) return;
    await Highlighter.initialize(['dart']);
    // Code blocks are always dark, like shadcn's docs, so only the dark
    // highlighter theme is needed.
    final theme = await HighlighterTheme.loadDarkTheme();
    _dart = Highlighter(language: 'dart', theme: theme);
  }

  /// Tokenized sources, keyed by the source itself.
  ///
  /// Highlighting runs a TextMate grammar over a whole file and builds a
  /// multi-thousand-node span tree. [CodeBlock] is a StatelessWidget that
  /// depends on [UnaTheme], and [UnaTabs] keeps unselected tabs mounted, so
  /// without this every code block on a page — visible or not — was
  /// re-tokenized on every theme notification. The corpus is the bundled
  /// examples, so the map is bounded by the docs themselves.
  static final _cache = <String, TextSpan>{};

  static TextSpan highlight(String code) {
    final highlighter = _dart;
    if (highlighter == null) {
      // Not cached: the grammar is still loading and this is the raw fallback.
      return TextSpan(text: code);
    }
    return _cache[code] ??= highlighter.highlight(code);
  }
}

/// A dark, syntax-highlighted code block with a copy button.
///
/// Dark in both themes, like shadcn's docs: a code block is a terminal-like
/// artefact, not part of the themed page.
class CodeBlock extends StatelessWidget {
  const CodeBlock({super.key, required this.code, this.maxHeight = 480});

  /// Renders the bundled source file at [assetPath].
  static Widget asset(String assetPath, {double maxHeight = 480}) =>
      _AssetCodeBlock(assetPath: assetPath, maxHeight: maxHeight);

  final String code;
  final double? maxHeight;

  static const _background = Color(0xFF09090B);
  static const _border = Color(0x1AFFFFFF);

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);

    Widget content = SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text.rich(
          CodeHighlighter.highlight(code.trimRight()),
          style: CodeStyle.block.copyWith(color: const Color(0xFFD4D4D8)),
        ),
      ),
    );

    if (maxHeight != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight!),
        child: content,
      );
    }

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _background,
        borderRadius: theme.radii.lg,
        border: Border.all(color: _border),
      ),
      child: Stack(
        children: [
          content,
          PositionedDirectional(
            top: 8,
            end: 8,
            child: _CopyButton(code: code),
          ),
        ],
      ),
    );
  }
}

class _AssetCodeBlock extends StatefulWidget {
  const _AssetCodeBlock({required this.assetPath, required this.maxHeight});

  final String assetPath;
  final double maxHeight;

  @override
  State<_AssetCodeBlock> createState() => _AssetCodeBlockState();
}

class _AssetCodeBlockState extends State<_AssetCodeBlock> {
  late Future<String> _code;

  @override
  void initState() {
    super.initState();
    _code = rootBundle.loadString(widget.assetPath);
  }

  @override
  void didUpdateWidget(_AssetCodeBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.assetPath != oldWidget.assetPath) {
      _code = rootBundle.loadString(widget.assetPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _code,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return CodeBlock(
            code:
                '// Missing source asset: ${widget.assetPath}\n'
                '// Add its directory to the example pubspec assets.',
            maxHeight: widget.maxHeight,
          );
        }
        if (!snapshot.hasData) {
          return const SizedBox(
            height: 120,
            child: Center(child: UnaSpinner()),
          );
        }
        return CodeBlock(code: snapshot.data!, maxHeight: widget.maxHeight);
      },
    );
  }
}

class _CopyButton extends StatefulWidget {
  const _CopyButton({required this.code});

  final String code;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  bool copied = false;

  @override
  Widget build(BuildContext context) {
    return UnaIconButton.ghost(
      style: UnaButtonTheme(
        width: 28,
        height: 28,
        iconSize: 14,
        foregroundColor: const Color(0xFFA1A1AA),
        hoverBackgroundColor: const Color(0x1AFFFFFF),
        hoverForegroundColor: const Color(0xFFFAFAFA),
      ),
      icon: PhosphorIcon(
        copied ? PhosphorIconsRegular.check : PhosphorIconsRegular.copy,
      ),
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: widget.code));
        if (!mounted) return;
        setState(() => copied = true);
        Future<void>.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) setState(() => copied = false);
        });
      },
    );
  }
}

/// A titled prose section on a documentation page.
///
/// The written pages — installation, theming and so on — are assembled from
/// these: a heading followed by paragraphs, code blocks and lists, with the
/// page supplying the spacing between sections.
class DocSection extends StatelessWidget {
  const DocSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.h4),
        for (final child in children) ...[
          const SizedBox(height: 12),
          child,
        ],
      ],
    );
  }
}

/// A documentation paragraph.
///
/// Renders `backtick` spans as inline code — a mono face on the muted
/// surface — so identifiers read as identifiers without a full code block.
class DocParagraph extends StatelessWidget {
  const DocParagraph(this.text, {super.key});

  final String text;

  /// [text] split into plain and `code` spans.
  static List<InlineSpan> spans(BuildContext context, String text) {
    final theme = UnaTheme.of(context);
    final code = CodeStyle.inline.copyWith(
      color: theme.colorScheme.foreground,
      backgroundColor: theme.colorScheme.muted,
    );
    final parts = text.split('`');
    return [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty)
          TextSpan(text: parts[i], style: i.isOdd ? code : null),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Text.rich(
      TextSpan(children: spans(context, text)),
      style: theme.textTheme.p,
    );
  }
}

/// A bulleted list, with the same inline-code treatment as [DocParagraph].
class DocBullets extends StatelessWidget {
  const DocBullets({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•', style: theme.textTheme.p),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(children: DocParagraph.spans(context, item)),
                    style: theme.textTheme.p,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A small table of prose, with the same inline-code treatment as
/// [DocParagraph]. The first column is as wide as its content; the others
/// share the rest.
class DocTable extends StatelessWidget {
  const DocTable({super.key, required this.columns, required this.rows});

  /// The header of each column.
  final List<String> columns;

  /// One list per row, a cell per column.
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final border = BorderSide(color: theme.colorScheme.border);

    Widget cell(String text, {required bool header}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Text.rich(
        TextSpan(children: DocParagraph.spans(context, text)),
        style: header
            ? theme.textTheme.small.copyWith(
                color: theme.colorScheme.mutedForeground,
              )
            : theme.textTheme.small,
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.fromBorderSide(border),
        borderRadius: theme.radii.lg,
      ),
      child: Table(
        columnWidths: const {0: IntrinsicColumnWidth()},
        defaultVerticalAlignment: TableCellVerticalAlignment.top,
        border: TableBorder(horizontalInside: border),
        children: [
          TableRow(
            children: [for (final c in columns) cell(c, header: true)],
          ),
          for (final row in rows)
            TableRow(
              children: [for (final c in row) cell(c, header: false)],
            ),
        ],
      ),
    );
  }
}

/// The body of a written documentation page: sections separated by a
/// consistent gap.
class DocProse extends StatelessWidget {
  const DocProse({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 32),
          children[i],
        ],
      ],
    );
  }
}

/// The live-preview area of an example: a card, so the component stands on
/// the surface it is usually placed on (white in the default light theme)
/// rather than blending into the page around it.
class ExamplePreview extends StatelessWidget {
  const ExamplePreview({
    super.key,
    required this.child,
    this.minHeight = 220,
    this.padding = const EdgeInsets.all(32),
  });

  final Widget child;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    // On a phone the frame gives its width to the example: a 32-point inset
    // on each side would leave a 390-point screen with 260 for the preview.
    final effectivePadding = theme.formFactor == FormFactor.mobile
        ? padding.clamp(EdgeInsets.zero, const EdgeInsets.all(16))
        : padding;
    final vertical = effectivePadding
        .resolve(Directionality.of(context))
        .vertical;
    return SizedBox(
      width: double.infinity,
      child: UnaCard(
        // Nothing an example draws at its edge — a focus ring, a shadow —
        // is cut off by the card.
        style: UnaCardTheme(padding: effectivePadding, clipBehavior: Clip.none),
        // The preview must not inherit the page's text selection:
        // interactive examples handle their own gestures.
        child: SelectionContainer.disabled(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, minHeight - vertical),
            ),
            // The page's insets (its bars, the safe area) are not the
            // preview's: a card in the middle of the page lies under
            // neither, and a scroll view in an example would keep room for
            // them all the same, as a chat list does at its end.
            child: MediaQuery.removePadding(
              context: context,
              removeLeft: true,
              removeTop: true,
              removeRight: true,
              removeBottom: true,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// A titled example section: heading, optional description, and a
/// Preview / Code tab pair.
class DocExample extends StatefulWidget {
  const DocExample({
    super.key,
    required this.slug,
    required this.example,
  });

  final String slug;
  final ComponentExample example;

  @override
  State<DocExample> createState() => _DocExampleState();
}

class _DocExampleState extends State<DocExample> {
  String _tab = 'preview';

  String get slug => widget.slug;
  ComponentExample get example => widget.example;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(example.title, style: theme.textTheme.h4),
        if (example.description != null) ...[
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: DocParagraph.spans(context, example.description!),
              style: theme.textTheme.muted,
            ),
          ),
        ],
        const SizedBox(height: 12),
        UnaTabs<String>(
          value: _tab,
          onChanged: (value) => setState(() => _tab = value),
          tabAlignment: Alignment.centerLeft,
          tabs: [
            UnaTab(
              value: 'preview',
              content: ExamplePreview(
                minHeight: example.minPreviewHeight,
                padding: example.padding,
                child: Builder(builder: example.builder),
              ),
              child: const Text('Preview'),
            ),
            UnaTab(
              value: 'code',
              content: CodeBlock.asset(example.assetPath(slug)),
              child: const Text('Code'),
            ),
          ],
        ),
      ],
    );
  }
}

/// The standard documentation page: title, description, examples.
class ComponentDocPage extends StatelessWidget {
  const ComponentDocPage({super.key, required this.doc});

  final ComponentDoc doc;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    // The docs' own margin, tightened on a phone like every other page's.
    final margin = theme.formFactor == FormFactor.mobile ? 16.0 : 32.0;

    return UnaSelectionArea(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        // A stable key per component so switching pages resets the scroll.
        key: PageStorageKey('docs-${doc.slug}'),
        padding: EdgeInsets.symmetric(horizontal: margin, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(doc.title, style: theme.textTheme.h2),
                const SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: DocParagraph.spans(context, doc.description),
                    style: theme.textTheme.lead,
                  ),
                ),
                const SizedBox(height: 24),
                for (final example in doc.examples) ...[
                  DocExample(slug: doc.slug, example: example),
                  const SizedBox(height: 40),
                ],
                if (doc.body != null) Builder(builder: doc.body!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
