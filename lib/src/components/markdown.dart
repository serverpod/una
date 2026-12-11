import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:markdown_kit/markdown_kit.dart' as md;
import 'package:una/src/components/button.dart';
import 'package:una/src/components/icon_button.dart';
import 'package:una/src/components/selection_context_menu.dart';
import 'package:una/src/components/text_selection.dart';
import 'package:una/src/i18n/localizations_delegate.dart';
import 'package:una/src/icons/phosphor_icon.dart';
import 'package:una/src/icons/phosphor_icons_regular.dart';
import 'package:una/src/theme/components/button.dart';
import 'package:una/src/theme/components/markdown.dart';
import 'package:una/src/theme/data.dart';
import 'package:una/src/theme/text_theme/theme.dart';
import 'package:una/src/theme/theme.dart';

/// Colours the code of a fenced block: returns the spans of [code] in
/// [style], with colours or weights of their own.
///
/// The spans must hold exactly the characters of [code], in order — the
/// selection counts on it; spans that add or drop any are ignored and the
/// code is shown plain. [language] is the fence's info string (`dart` in
/// ```` ```dart ````), or null.
typedef UnaMarkdownCodeHighlighter = List<InlineSpan> Function(
  BuildContext context,
  String code,
  String? language,
  TextStyle style,
);

/// Builds an image of a Markdown document, `![alt](source)`.
typedef UnaMarkdownImageBuilder = Widget Function(
  BuildContext context,
  String source,
  String alt,
);

/// Markdown, as an assistant writes it: rendered with the app's theme,
/// selectable, and able to show a reply while it is still streaming in.
///
/// ```dart
/// UnaChatBubble(
///   child: UnaMarkdown(reply.text, streaming: !reply.done),
/// )
/// ```
///
/// It reads GitHub-flavoured Markdown — headings, lists and task lists,
/// fenced code, tables, quotes and alerts (`> [!NOTE]`), links, images,
/// footnotes, `<details>` and inline maths — and takes its look from the
/// app theme and the ambient `DefaultTextStyle`: inside a `UnaChatBubble`
/// it writes in the bubble's ink, with code, tables and quotes washed in
/// it, so it reads on an outgoing bubble as on the page. A
/// `UnaMarkdownTheme` (`UnaThemeData.markdownTheme`, or [style]) changes
/// any of it.
///
/// **Streaming.** Give it the whole text received so far, each time more
/// arrives, with [streaming] true until the reply is complete. The text is
/// parsed a block at a time and only the block at the end is parsed again,
/// so a long reply costs no more per chunk than a short one; and what is not
/// finished yet is held back rather than shown raw — a `**` whose closing
/// pair has not arrived, half a link, a table's first row — so the reply
/// never flickers through its own syntax.
///
/// **Selection.** With [selectable] the text can be selected with a mouse
/// or a long press, and copied as text or as Markdown, from una's selection
/// toolbar (on a touch screen) or menu (on a desktop). Each `UnaMarkdown`
/// is selected on its own; put a [UnaMarkdownSelectionArea] around several
/// — a conversation — to select across them. Fenced code has a button that
/// copies it (`UnaMarkdownTheme.showCodeCopyButton`).
///
/// Links do nothing until [onLinkTap] says what they open. Images load from
/// `http` and `https` with `Image.network`; [imageBuilder] takes over for
/// anything else (a cache, assets, a placeholder). [codeHighlighter]
/// colours code blocks.
///
/// See also:
///
///  * `UnaChatList`, the conversation a reply goes in.
///  * `UnaStreamingText`, for plain text that is revealed as it arrives.
class UnaMarkdown extends StatefulWidget {
  /// Renders [data], a Markdown document.
  const UnaMarkdown(
    this.data, {
    this.streaming = false,
    this.selectable = true,
    this.onLinkTap,
    this.codeHighlighter,
    this.imageBuilder,
    this.style,
    super.key,
  });

  /// The Markdown source: the whole document, or the whole of it received
  /// so far.
  final String data;

  /// Whether [data] is still arriving: what is unfinished at its end is held
  /// back until the rest of it comes. Set it to false once the text is
  /// complete, and the end is shown as it is.
  final bool streaming;

  /// Whether the text can be selected and copied.
  final bool selectable;

  /// Called with a link's destination when it is tapped. Null leaves links
  /// as text that only looks like links.
  final ValueChanged<String>? onLinkTap;

  /// Colours the code of fenced blocks. Null shows it in one colour.
  final UnaMarkdownCodeHighlighter? codeHighlighter;

  /// Builds images. Null loads `http` and `https` images from the network
  /// and shows any other as its alternative text.
  final UnaMarkdownImageBuilder? imageBuilder;

  /// Overrides of the theme's `UnaMarkdownTheme`, merged over it.
  final UnaMarkdownTheme? style;

  @override
  State<UnaMarkdown> createState() => _UnaMarkdownState();
}

class _UnaMarkdownState extends State<UnaMarkdown> {
  // The builders are compared by their callbacks, and a change rebuilds
  // every block: they are made once, and again only when a callback the
  // widget was given changes.
  md.MarkdownBuilders? _builders;

  @override
  void didUpdateWidget(UnaMarkdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.onLinkTap == null) != (oldWidget.onLinkTap == null) ||
        (widget.codeHighlighter == null) !=
            (oldWidget.codeHighlighter == null) ||
        (widget.imageBuilder == null) != (oldWidget.imageBuilder == null) ||
        widget.codeHighlighter != oldWidget.codeHighlighter ||
        widget.imageBuilder != oldWidget.imageBuilder) {
      _builders = null;
    }
  }

  md.MarkdownBuilders get builders => _builders ??= md.MarkdownBuilders(
    codeBlockBuilder: _buildCodeBlock,
    codeHighlighter: widget.codeHighlighter == null ? null : _highlight,
    imageBuilder: widget.imageBuilder == null ? null : _image,
    // Read when tapped, so a new callback every build costs nothing.
    onLinkTap: widget.onLinkTap == null
        ? null
        : (url, title) => widget.onLinkTap?.call(url),
  );

  List<InlineSpan> _highlight(
    BuildContext context,
    md.CodeBlock block,
    TextStyle style,
  ) =>
      widget.codeHighlighter?.call(
        context,
        block.code,
        block.language,
        style,
      ) ??
      [TextSpan(text: block.code)];

  Widget _image(
    BuildContext context,
    md.ImageInline image,
    md.MarkdownThemeData theme,
  ) => widget.imageBuilder!(context, image.source, image.alt);

  static Widget _buildCodeBlock(
    BuildContext context,
    md.CodeBlock block,
    Widget code,
    md.MarkdownThemeData theme,
  ) => _CodeBlock(block: block, code: code, style: theme.codeBlockStyle);

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final markdownTheme = _themeOf(
      theme,
      DefaultTextStyle.of(context).style,
      widget.style,
      DefaultSelectionStyle.of(context).selectionColor,
    );
    final view = md.MarkdownView(
      data: widget.data,
      isStreaming: widget.streaming,
      selectable: widget.selectable,
      theme: markdownTheme,
      builders: builders,
      selectionColor: markdownTheme.selectionColor,
      contextMenuBuilder: _contextMenu,
      handleBuilder: _handle,
    );
    // Built blocks are kept while the text streams in, so what a code block
    // shows reaches it by inheritance, which rebuilds the kept ones.
    return _CodeBlockOptions(
      showCopyButton:
          widget.style?.showCodeCopyButton ??
          theme.markdownTheme.showCodeCopyButton ??
          true,
      child: view,
    );
  }
}

class _CodeBlockOptions extends InheritedWidget {
  const _CodeBlockOptions({required this.showCopyButton, required super.child});

  final bool showCopyButton;

  static bool showCopyButtonOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_CodeBlockOptions>()
          ?.showCopyButton ??
      true;

  @override
  bool updateShouldNotify(_CodeBlockOptions oldWidget) =>
      showCopyButton != oldWidget.showCopyButton;
}

/// Lets the reader select across every [UnaMarkdown] inside it, in reading
/// order — the replies of a conversation — and copy what they selected as
/// text or as Markdown.
///
/// Without one, each `UnaMarkdown` is a selection of its own.
class UnaMarkdownSelectionArea extends StatelessWidget {
  /// Joins the selections of the [UnaMarkdown]s in [child].
  const UnaMarkdownSelectionArea({
    required this.child,
    this.enabled = true,
    super.key,
  });

  /// The subtree, with the `UnaMarkdown`s in it.
  final Widget child;

  /// Whether a selection can be started. Turn it off while the content is
  /// being dragged or reordered.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return md.MarkdownSelectionScope(
      enabled: enabled,
      selectionColor:
          DefaultSelectionStyle.of(context).selectionColor ??
          UnaTheme.of(context).colorScheme.selection,
      contextMenuBuilder: _contextMenu,
      handleBuilder: _handle,
      child: child,
    );
  }
}

/// una's selection menu for a Markdown selection: the toolbar on a touch
/// screen, a context menu at the pointer on a desktop.
Widget _contextMenu(
  BuildContext context,
  md.MarkdownSelectionScopeState state,
) {
  final labels = UnaLocalizations.of(context).markdown;
  final items = [
    if (state.selectedPlainText.isNotEmpty)
      ContextMenuButtonItem(
        type: ContextMenuButtonType.copy,
        onPressed: () => unawaited(state.copySelection()),
      ),
    if (state.selectedMarkdown.isNotEmpty &&
        state.selectedMarkdown != state.selectedPlainText)
      ContextMenuButtonItem(
        label: labels.copyAsMarkdown,
        onPressed: () => unawaited(state.copySelectionAsMarkdown()),
      ),
    ContextMenuButtonItem(
      type: ContextMenuButtonType.selectAll,
      onPressed: state.selectAll,
    ),
  ];
  if (UnaTextSelectionControls.usesTouchSelection) {
    return UnaTextSelectionToolbar.buttonItems(
      anchors: state.contextMenuAnchors,
      buttonItems: items,
    );
  }
  return desktopSelectionMenu(
    context,
    anchors: state.contextMenuAnchors,
    buttonItems: items,
    afterPressed: (_) => state.hideToolbar(),
  );
}

/// una's selection handle — a stem down the selected line with a dot at its
/// outer end — drawn in the box `markdown_kit` places for a handle.
Widget _handle(
  BuildContext context,
  md.MarkdownSelectionHandleType type,
  double lineHeight,
  Color color,
) {
  final theme = UnaTheme.of(context);
  final selection = theme.textSelectionTheme;
  return CustomPaint(
    size: const Size.square(md.kMarkdownHandleMinHitSize),
    painter: _HandlePainter(
      start: type == md.MarkdownSelectionHandleType.start,
      lineHeight: lineHeight,
      // The selection colour is a wash; the handle is the caret's colour.
      color: selection.handleColor ?? theme.colorScheme.tint,
      dot: selection.handleSize ?? 12,
      stemWidth: selection.handleStemWidth ?? 2,
      apple:
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS,
    ),
  );
}

class _HandlePainter extends CustomPainter {
  const _HandlePainter({
    required this.start,
    required this.lineHeight,
    required this.color,
    required this.dot,
    required this.stemWidth,
    required this.apple,
  });

  final bool start;
  final double lineHeight;
  final Color color;
  final double dot;
  final double stemWidth;
  final bool apple;

  /// Where the bottom of the selection's edge is in the handle's box:
  /// `markdown_kit` offsets the box from it by platform (an iOS pin head is
  /// centred, an Android teardrop hangs to the side).
  Offset get _edge {
    const box = md.kMarkdownHandleMinHitSize;
    if (apple) {
      return start
          ? Offset(box / 2, lineHeight + box - 14)
          : const Offset(box / 2, 6);
    }
    return start ? const Offset(box * .75, 6) : const Offset(box * .25, 6);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final edge = _edge;
    final radius = dot / 2;
    final top = edge.dy - lineHeight;
    final center = start
        ? Offset(edge.dx, top - radius)
        : Offset(edge.dx, edge.dy + radius);
    // One path, so a translucent colour is not doubled where the stem
    // meets the dot.
    canvas.drawPath(
      Path()
        ..addOval(Rect.fromCircle(center: center, radius: radius))
        ..addRect(
          Rect.fromLTRB(
            edge.dx - stemWidth / 2,
            top,
            edge.dx + stemWidth / 2,
            edge.dy,
          ),
        ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) =>
      start != oldDelegate.start ||
      lineHeight != oldDelegate.lineHeight ||
      color != oldDelegate.color ||
      dot != oldDelegate.dot ||
      stemWidth != oldDelegate.stemWidth ||
      apple != oldDelegate.apple;
}

/// A fenced code block: the code on a wash of the ink, scrolling sideways
/// when it is wider than the reply, under a line with its language and a
/// button that copies it.
class _CodeBlock extends StatefulWidget {
  const _CodeBlock({
    required this.block,
    required this.code,
    required this.style,
  });

  final md.CodeBlock block;
  final Widget code;
  final md.MarkdownCodeBlockStyle style;

  @override
  State<_CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<_CodeBlock> {
  bool _copied = false;
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.block.code));
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final language = widget.block.language;
    final labels = UnaLocalizations.of(context).markdown;
    final hasLanguage = language != null && language.isNotEmpty;
    final showCopyButton = _CodeBlockOptions.showCopyButtonOf(context);
    final header = hasLanguage || showCopyButton;
    final padding = style.padding;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: style.borderRadius,
      ),
      child: ClipRRect(
        borderRadius: style.borderRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (header)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: padding.left,
                  end: padding.right / 2,
                  top: padding.top / 2,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: hasLanguage
                          ? Text(
                              language,
                              style: style.headerStyle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          : const SizedBox.shrink(),
                    ),
                    if (showCopyButton)
                      UnaIconButton.ghost(
                        size: UnaButtonSize.sm,
                        icon: PhosphorIcon(
                          _copied
                              ? PhosphorIconsRegular.check
                              : PhosphorIconsRegular.copy,
                        ),
                        semanticLabel: _copied
                            ? labels.copied
                            : labels.copyCode,
                        style: UnaButtonTheme(
                          foregroundColor: style.headerStyle.color,
                          hoverForegroundColor: style.textStyle.color,
                        ),
                        onPressed: _copy,
                      ),
                  ],
                ),
              ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: header ? padding.copyWith(top: 0) : padding,
              child: widget.code,
            ),
          ],
        ),
      ),
    );
  }
}

/// The `markdown_kit` theme for una's theme, an ink and overrides.
///
/// Derived once per theme, ambient text style and overrides: a new theme
/// object would rebuild every block of every reply on screen.
md.MarkdownThemeData _themeOf(
  UnaThemeData theme,
  TextStyle ambient,
  UnaMarkdownTheme? style,
  Color? selectionColor,
) {
  final cache = _themes[theme] ??= LinkedHashMap();
  final key = (ambient, style, selectionColor);
  final cached = cache.remove(key);
  if (cached != null) return cache[key] = cached;
  final made = _deriveTheme(theme, ambient, style, selectionColor);
  cache[key] = made;
  // A few inks at once: the page, the two sides of a conversation.
  if (cache.length > 8) cache.remove(cache.keys.first);
  return made;
}

final _themes =
    Expando<
      LinkedHashMap<
        (TextStyle, UnaMarkdownTheme?, Color?),
        md.MarkdownThemeData
      >
    >('UnaMarkdown themes');

md.MarkdownThemeData _deriveTheme(
  UnaThemeData theme,
  TextStyle ambient,
  UnaMarkdownTheme? overrides,
  Color? selectionColor,
) {
  final style = theme.markdownTheme.merge(overrides);
  final scheme = theme.colorScheme;
  final text = theme.textTheme;
  final ink = ambient.color ?? scheme.foreground;
  Color wash(double opacity) => ink.withValues(alpha: ink.a * opacity);

  final body = ambient.merge(style.textStyle);
  final size = body.fontSize ?? text.p.fontSize ?? 14;
  final medium = _weighted(text, ambient, FontWeight.w500);
  final semibold = _weighted(text, ambient, FontWeight.w600);
  final bold = _weighted(text, ambient, FontWeight.w700);
  TextStyle heading(TextStyle role, TextStyle? override) =>
      body.merge(role.copyWith(color: ink)).merge(override);

  final code = TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: md.kMarkdownMonospaceFallback,
    fontSize: (size * .9).roundToDouble(),
    height: 1.5,
    color: ink,
  ).merge(style.codeTextStyle);
  final linkColor =
      style.linkColor ?? (ink == scheme.foreground ? scheme.primary : ink);
  final radius = theme.radii.md;
  final small = theme.radii.sm.topLeft.x;
  final codePadding =
      style.codeBlockPadding?.resolve(TextDirection.ltr) ??
      const EdgeInsets.all(12);
  final caption = body
      .merge(text.caption.copyWith(color: wash(.6)))
      .copyWith(color: wash(.6));
  final hairline = wash(.12);

  md.MarkdownAlertStyle alert(Color accent) => md.MarkdownAlertStyle(
    accentColor: accent,
    backgroundColor: accent.withValues(alpha: accent.a * .08),
    borderColor: const Color(0x00000000),
    borderWidth: 0,
    barWidth: 3,
    borderRadius: theme.radii.sm,
    padding: EdgeInsets.symmetric(horizontal: size, vertical: size * .75),
    titleStyle: body.merge(semibold).copyWith(color: accent),
  );

  return md.MarkdownThemeData(
    bodyStyle: body,
    h1Style: heading(text.h3, style.h1Style),
    h2Style: heading(text.h4, style.h2Style),
    h3Style: heading(text.large, style.h3Style),
    h4Style: body.merge(semibold).merge(style.h4Style),
    h5Style: body.merge(semibold).merge(style.h5Style),
    h6Style: body
        .merge(semibold)
        .copyWith(color: wash(.7))
        .merge(style.h6Style),
    strongStyle: bold,
    emphasisStyle: _styled(text, ambient, FontStyle.italic),
    linkStyle: TextStyle(
      color: linkColor,
      decoration: TextDecoration.underline,
      decorationColor: linkColor.withValues(alpha: linkColor.a * .5),
    ),
    linkHoverStyle: TextStyle(
      color: linkColor,
      decoration: TextDecoration.underline,
      decorationColor: linkColor,
    ),
    inlineCodeStyle: md.MarkdownInlineCodeStyle(
      fontFamily: code.fontFamily,
      fontFamilyFallback: code.fontFamilyFallback,
      fontSize: code.fontSize,
      color: code.color,
      backgroundColor: style.inlineCodeColor ?? wash(.08),
      borderRadius: small,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    ),
    keyboardStyle: md.MarkdownInlineCodeStyle(
      fontFamily: code.fontFamily,
      fontFamilyFallback: code.fontFamilyFallback,
      fontSize: code.fontSize,
      color: code.color,
      backgroundColor: wash(.04),
      borderColor: hairline,
      borderWidth: 1,
      borderRadius: small,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    ),
    codeBlockStyle: md.MarkdownCodeBlockStyle(
      backgroundColor: style.codeBlockColor ?? wash(.06),
      borderColor: const Color(0x00000000),
      borderWidth: 0,
      borderRadius: style.codeBlockBorderRadius ?? radius,
      padding: codePadding,
      textStyle: code,
      headerStyle: caption,
      headerPadding: EdgeInsets.symmetric(horizontal: codePadding.left),
    ),
    blockquoteStyle: md.MarkdownBlockquoteStyle(
      barColor: wash(.2),
      barWidth: 3,
      padding: EdgeInsetsDirectional.only(start: size).resolve(
        TextDirection.ltr,
      ),
      textStyle: TextStyle(color: wash(.75)),
    ),
    alertStyles: {
      md.AlertKind.note: alert(linkColor),
      md.AlertKind.tip: alert(scheme.success),
      md.AlertKind.important: alert(linkColor),
      md.AlertKind.warning: alert(scheme.warning),
      md.AlertKind.caution: alert(scheme.destructive),
    },
    listBulletColor: wash(.6),
    listBulletSize: (size / 3).roundToDouble(),
    listIndent: style.listIndent ?? size * 1.5,
    listItemSpacing: (size / 4).roundToDouble(),
    listCheckboxFillColor: scheme.primary,
    listCheckboxCheckColor: scheme.primaryForeground,
    tableStyle: md.MarkdownTableStyle(
      borderColor: hairline,
      borderRadius: theme.radii.sm,
      headerBackground: wash(.05),
      headerTextStyle: body.merge(semibold),
      cellPadding: EdgeInsets.symmetric(
        horizontal: size * .75,
        vertical: size * .4,
      ),
    ),
    dividerColor: hairline,
    detailsStyle: md.MarkdownDetailsStyle(
      borderColor: hairline,
      borderRadius: theme.radii.sm,
      summaryStyle: body.merge(medium),
      iconColor: wash(.6),
    ),
    latexStyle: md.MarkdownLatexStyle(
      inlineStyle: body,
      blockStyle: body,
      blockBackgroundColor: wash(.04),
      blockBorderRadius: theme.radii.sm,
    ),
    footnoteStyle: md.MarkdownFootnoteStyle(
      refStyle: TextStyle(color: linkColor, fontSize: size * .75),
      labelStyle: caption,
      textStyle: caption,
      dividerColor: hairline,
    ),
    selectionColor: selectionColor ?? scheme.selection,
    blockSpacing: style.blockSpacing ?? size * .75,
  );
}

/// [weight], from the theme's own font where the ink is written in it: a
/// font registered per weight (`google_fonts`) has one family per weight,
/// and the weight alone would draw the regular face heavier.
TextStyle _weighted(UnaTextTheme text, TextStyle ambient, FontWeight weight) {
  final face = text.p.copyWith(fontWeight: weight);
  return TextStyle(
    fontWeight: weight,
    fontFamily: _sameFont(text, ambient) ? face.fontFamily : null,
  );
}

/// [style], from the theme's own font where the ink is written in it.
TextStyle _styled(UnaTextTheme text, TextStyle ambient, FontStyle style) {
  final face = text.p.copyWith(fontStyle: style);
  return TextStyle(
    fontStyle: style,
    fontFamily: _sameFont(text, ambient) ? face.fontFamily : null,
  );
}

/// Whether [ambient] is set in the text theme's font, at whatever weight.
bool _sameFont(UnaTextTheme text, TextStyle ambient) {
  final family = ambient.fontFamily;
  if (family == null) return text.p.fontFamily == null;
  for (final weight in FontWeight.values) {
    if (text.p.copyWith(fontWeight: weight).fontFamily == family) return true;
  }
  return false;
}
