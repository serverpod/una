import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

part 'markdown.g.theme.dart';

/// The theme of `UnaMarkdown`: every value the widget does not set itself.
///
/// `UnaMarkdown` is in the `una_markdown` package, which needs Flutter 3.50;
/// its theme is una's, so it follows the app theme like every component.
///
/// Text styles here are merged over what `UnaMarkdown` derives from the app
/// theme, which is itself built on the ambient `DefaultTextStyle`: inside a
/// `UnaChatBubble` the Markdown takes the bubble's ink. Colours left null
/// are washes of that ink, so code, tables and quotes read on any surface.
@themeGen
@immutable
class UnaMarkdownTheme with _$UnaMarkdownTheme {
  /// Creates a theme; a null field falls back to the app theme's.
  const UnaMarkdownTheme({
    bool canMerge = true,
    this.textStyle,
    this.h1Style,
    this.h2Style,
    this.h3Style,
    this.h4Style,
    this.h5Style,
    this.h6Style,
    this.codeTextStyle,
    this.codeBlockColor,
    this.codeBlockBorderRadius,
    this.codeBlockPadding,
    this.inlineCodeColor,
    this.linkColor,
    this.blockSpacing,
    this.listIndent,
    this.showCodeCopyButton,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// The style of paragraphs and list items, merged over the ambient
  /// `DefaultTextStyle`.
  final TextStyle? textStyle;

  /// The style of a level-one heading (`# Title`). Defaults to the text
  /// theme's `h3`, a size suited to a reply rather than a page.
  final TextStyle? h1Style;

  /// The style of a level-two heading. Defaults to the text theme's `h4`.
  final TextStyle? h2Style;

  /// The style of a level-three heading. Defaults to the text theme's
  /// `large`.
  final TextStyle? h3Style;

  /// The style of a level-four heading. Defaults to the body, semibold.
  final TextStyle? h4Style;

  /// The style of a level-five heading. Defaults to the body, semibold.
  final TextStyle? h5Style;

  /// The style of a level-six heading. Defaults to the body, semibold, in a
  /// muted ink.
  final TextStyle? h6Style;

  /// The style of code, in a block and inline. Defaults to the platform's
  /// monospace face a size under the body: una bundles no fonts, so an app
  /// that wants its own (JetBrains Mono, Geist Mono) names it here.
  final TextStyle? codeTextStyle;

  /// The fill of a fenced code block. Defaults to a wash of the ink.
  final Color? codeBlockColor;

  /// The corners of a fenced code block. Defaults to the theme's `md`
  /// radius.
  final BorderRadius? codeBlockBorderRadius;

  /// The padding inside a fenced code block, around the code.
  final EdgeInsetsGeometry? codeBlockPadding;

  /// The fill behind inline code. Defaults to a wash of the ink.
  final Color? inlineCodeColor;

  /// The colour of a link. Defaults to the primary colour where the ink is
  /// the page's foreground, and to the ink itself on any other (a filled
  /// bubble), where the primary colour would not read; a link is always
  /// underlined.
  final Color? linkColor;

  /// The space between two blocks: paragraphs, lists, code.
  final double? blockSpacing;

  /// How far a list item is indented, its marker included.
  final double? listIndent;

  /// Whether a fenced code block has a button that copies its code, beside
  /// its language. Defaults to true.
  final bool? showCodeCopyButton;
}
