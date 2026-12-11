// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'markdown.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$UnaMarkdownTheme {
  bool get canMerge => true;

  static UnaMarkdownTheme? lerp(
    UnaMarkdownTheme? a,
    UnaMarkdownTheme? b,
    double t,
  ) {
    if (identical(a, b)) {
      return a;
    }

    if (a == null) {
      return t == 1.0 ? b : null;
    }

    if (b == null) {
      return t == 0.0 ? a : null;
    }

    return UnaMarkdownTheme(
      textStyle: TextStyle.lerp(a.textStyle, b.textStyle, t),
      h1Style: TextStyle.lerp(a.h1Style, b.h1Style, t),
      h2Style: TextStyle.lerp(a.h2Style, b.h2Style, t),
      h3Style: TextStyle.lerp(a.h3Style, b.h3Style, t),
      h4Style: TextStyle.lerp(a.h4Style, b.h4Style, t),
      h5Style: TextStyle.lerp(a.h5Style, b.h5Style, t),
      h6Style: TextStyle.lerp(a.h6Style, b.h6Style, t),
      codeTextStyle: TextStyle.lerp(a.codeTextStyle, b.codeTextStyle, t),
      codeBlockColor: Color.lerp(a.codeBlockColor, b.codeBlockColor, t),
      codeBlockBorderRadius: BorderRadius.lerp(
        a.codeBlockBorderRadius,
        b.codeBlockBorderRadius,
        t,
      ),
      codeBlockPadding: EdgeInsetsGeometry.lerp(
        a.codeBlockPadding,
        b.codeBlockPadding,
        t,
      ),
      inlineCodeColor: Color.lerp(a.inlineCodeColor, b.inlineCodeColor, t),
      linkColor: Color.lerp(a.linkColor, b.linkColor, t),
      blockSpacing: lerpDouble$(a.blockSpacing, b.blockSpacing, t),
      listIndent: lerpDouble$(a.listIndent, b.listIndent, t),
      showCodeCopyButton: t < 0.5 ? a.showCodeCopyButton : b.showCodeCopyButton,
    );
  }

  UnaMarkdownTheme copyWith({
    TextStyle? textStyle,
    TextStyle? h1Style,
    TextStyle? h2Style,
    TextStyle? h3Style,
    TextStyle? h4Style,
    TextStyle? h5Style,
    TextStyle? h6Style,
    TextStyle? codeTextStyle,
    Color? codeBlockColor,
    BorderRadius? codeBlockBorderRadius,
    EdgeInsetsGeometry? codeBlockPadding,
    Color? inlineCodeColor,
    Color? linkColor,
    double? blockSpacing,
    double? listIndent,
    bool? showCodeCopyButton,
  }) {
    final _this = (this as UnaMarkdownTheme);

    return UnaMarkdownTheme(
      textStyle: textStyle ?? _this.textStyle,
      h1Style: h1Style ?? _this.h1Style,
      h2Style: h2Style ?? _this.h2Style,
      h3Style: h3Style ?? _this.h3Style,
      h4Style: h4Style ?? _this.h4Style,
      h5Style: h5Style ?? _this.h5Style,
      h6Style: h6Style ?? _this.h6Style,
      codeTextStyle: codeTextStyle ?? _this.codeTextStyle,
      codeBlockColor: codeBlockColor ?? _this.codeBlockColor,
      codeBlockBorderRadius:
          codeBlockBorderRadius ?? _this.codeBlockBorderRadius,
      codeBlockPadding: codeBlockPadding ?? _this.codeBlockPadding,
      inlineCodeColor: inlineCodeColor ?? _this.inlineCodeColor,
      linkColor: linkColor ?? _this.linkColor,
      blockSpacing: blockSpacing ?? _this.blockSpacing,
      listIndent: listIndent ?? _this.listIndent,
      showCodeCopyButton: showCodeCopyButton ?? _this.showCodeCopyButton,
    );
  }

  UnaMarkdownTheme merge(UnaMarkdownTheme? other) {
    final _this = (this as UnaMarkdownTheme);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(
      textStyle: _this.textStyle?.merge(other.textStyle) ?? other.textStyle,
      h1Style: _this.h1Style?.merge(other.h1Style) ?? other.h1Style,
      h2Style: _this.h2Style?.merge(other.h2Style) ?? other.h2Style,
      h3Style: _this.h3Style?.merge(other.h3Style) ?? other.h3Style,
      h4Style: _this.h4Style?.merge(other.h4Style) ?? other.h4Style,
      h5Style: _this.h5Style?.merge(other.h5Style) ?? other.h5Style,
      h6Style: _this.h6Style?.merge(other.h6Style) ?? other.h6Style,
      codeTextStyle:
          _this.codeTextStyle?.merge(other.codeTextStyle) ??
          other.codeTextStyle,
      codeBlockColor: other.codeBlockColor,
      codeBlockBorderRadius: other.codeBlockBorderRadius,
      codeBlockPadding: other.codeBlockPadding,
      inlineCodeColor: other.inlineCodeColor,
      linkColor: other.linkColor,
      blockSpacing: other.blockSpacing,
      listIndent: other.listIndent,
      showCodeCopyButton: other.showCodeCopyButton,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    if (other.runtimeType != runtimeType) {
      return false;
    }

    final _this = (this as UnaMarkdownTheme);
    final _other = (other as UnaMarkdownTheme);

    return _other.textStyle == _this.textStyle &&
        _other.h1Style == _this.h1Style &&
        _other.h2Style == _this.h2Style &&
        _other.h3Style == _this.h3Style &&
        _other.h4Style == _this.h4Style &&
        _other.h5Style == _this.h5Style &&
        _other.h6Style == _this.h6Style &&
        _other.codeTextStyle == _this.codeTextStyle &&
        _other.codeBlockColor == _this.codeBlockColor &&
        _other.codeBlockBorderRadius == _this.codeBlockBorderRadius &&
        _other.codeBlockPadding == _this.codeBlockPadding &&
        _other.inlineCodeColor == _this.inlineCodeColor &&
        _other.linkColor == _this.linkColor &&
        _other.blockSpacing == _this.blockSpacing &&
        _other.listIndent == _this.listIndent &&
        _other.showCodeCopyButton == _this.showCodeCopyButton;
  }

  @override
  int get hashCode {
    final _this = (this as UnaMarkdownTheme);

    return Object.hash(
      runtimeType,
      _this.textStyle,
      _this.h1Style,
      _this.h2Style,
      _this.h3Style,
      _this.h4Style,
      _this.h5Style,
      _this.h6Style,
      _this.codeTextStyle,
      _this.codeBlockColor,
      _this.codeBlockBorderRadius,
      _this.codeBlockPadding,
      _this.inlineCodeColor,
      _this.linkColor,
      _this.blockSpacing,
      _this.listIndent,
      _this.showCodeCopyButton,
    );
  }
}
