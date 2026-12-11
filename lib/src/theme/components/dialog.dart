import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/liquid_glass/liquid_glass_theme.dart';
import 'package:una/src/utils/position.dart';

part 'dialog.g.theme.dart';

/// {@template UnaDialogTheme}
/// Theme for the `UnaDialog` widget.
/// {@endtemplate}
@themeGen
@immutable
class UnaDialogTheme with _$UnaDialogTheme {
  /// {@macro UnaDialogTheme}
  const UnaDialogTheme({
    bool canMerge = true,
    this.liquidGlass,
    this.showCloseButton,
    this.closeIcon,
    this.closeIconPosition,
    this.borderRadius,
    this.backgroundColor,
    this.padding,
    this.gap,
    this.constraints,
    this.insetPadding,
    this.border,
    this.shadows,
    this.filter,
    this.actionsAxis,
    this.actionsMainAxisSize,
    this.actionsMainAxisAlignment,
    this.actionsVerticalDirection,
    this.titleStyle,
    this.descriptionStyle,
    this.titleTextAlign,
    this.descriptionTextAlign,
    this.alignment,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.scrollable,
    this.scrollPadding,
    this.actionsGap,
    this.useSafeArea,
    this.titlePinned,
    this.descriptionPinned,
    this.actionsPinned,
    this.barrierColor,
    this.barrierBlurSigma,
    this.barrierBlurInMobileBrowser,
  }) : _canMerge = canMerge;

  @ignore
  final bool _canMerge;

  @override
  bool get canMerge => _canMerge;

  /// Whether dialogs draw with Liquid Glass, over
  /// `UnaThemeData.liquidGlass.mode`; null follows the theme.
  final LiquidGlassMode? liquidGlass;

  /// {@macro UnaDialog.showCloseButton}
  final bool? showCloseButton;

  /// {@macro UnaDialog.closeIcon}
  ///
  /// A theme is compared on every rebuild, so a widget given here has to be
  /// a constant.
  final Widget? closeIcon;

  /// The position of the close icon within the dialog. Null puts it 8
  /// points from the top and the end edge.
  final Position? closeIconPosition;

  /// The border radius of the dialog’s corners. The theme's is the
  /// style's `dialogRadius` step of the radius scale.
  final BorderRadius? borderRadius;

  /// The background color of the dialog. The theme's is the colour
  /// scheme's `popover`, shadcn's `bg-popover`.
  final Color? backgroundColor;

  /// The padding inside the dialog, surrounding all content. The theme's
  /// is the style's `dialogPadding` on every side.
  final EdgeInsetsGeometry? padding;

  /// The gap between content elements (title, description, child,
  /// actions). The theme's is the style's `dialogGap`.
  final double? gap;

  /// Constraints applied to the dialog’s layout. The theme's are a maximum
  /// width of 512, shadcn's `sm:max-w-lg`.
  final BoxConstraints? constraints;

  /// The room kept clear between the dialog and the edges of the screen,
  /// on top of the safe area: the dialog floats inside it, on a phone as
  /// on a desktop. Defaults to 40 at the sides and 24 above and below,
  /// Flutter's own; `EdgeInsets.zero` lets a phone's dialog reach both
  /// sides.
  final EdgeInsetsGeometry? insetPadding;

  /// The axis along which actions are arranged (horizontal or vertical).
  /// Follows the theme's form factor if not specified.
  final Axis? actionsAxis;

  /// The main axis size of the actions layout. Null is
  /// [MainAxisSize.min].
  final MainAxisSize? actionsMainAxisSize;

  /// The main axis alignment of the actions. Null is
  /// [MainAxisAlignment.end].
  final MainAxisAlignment? actionsMainAxisAlignment;

  /// The vertical direction of the actions layout when vertical.
  /// Follows the theme's form factor if not specified.
  final VerticalDirection? actionsVerticalDirection;

  /// The border surrounding the dialog. The theme's is a hairline of the
  /// scheme's `foreground` at the style's `dialogBorderOpacity` (or its
  /// `surfaceBorderOpacity` where it has none; the `…Dark` ones in dark
  /// mode).
  final BoxBorder? border;

  /// The list of box shadows applied to the dialog for elevation. The
  /// theme's are the style's `dialogShadow`, or `Shadows.lg` where the
  /// style has none.
  final List<BoxShadow>? shadows;

  /// A filter applied to what is behind the dialog, for a translucent
  /// [backgroundColor]: the blur of a glass surface. Null, the default,
  /// applies none.
  final ImageFilter? filter;

  /// The text style for the title. The theme's is the style's `title`
  /// role over the text theme's `large`.
  final TextStyle? titleStyle;

  /// The text style for the description. The theme's is the style's
  /// `body` role over the text theme's `muted`.
  final TextStyle? descriptionStyle;

  /// The text alignment for the title.
  /// Follows the theme's form factor if not specified.
  final TextAlign? titleTextAlign;

  /// The text alignment for the description.
  /// Follows the theme's form factor if not specified.
  final TextAlign? descriptionTextAlign;

  /// The alignment of the dialog within its parent container. The
  /// theme's is [Alignment.center].
  final Alignment? alignment;

  /// The main axis alignment of the dialog’s column content. The theme's
  /// is [MainAxisAlignment.start].
  final MainAxisAlignment? mainAxisAlignment;

  /// The cross axis alignment of the dialog’s column content. The theme's
  /// is [CrossAxisAlignment.start].
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@macro UnaDialog.scrollable}
  final bool? scrollable;

  /// The padding applied when the dialog content is scrollable.
  ///
  /// If not specified, no additional padding is applied to the scrollable
  /// content.
  final EdgeInsetsGeometry? scrollPadding;

  /// The gap between action buttons, 8 by default.
  final double? actionsGap;

  /// {@macro UnaDialog.useSafeArea}
  final bool? useSafeArea;

  /// {@macro UnaDialog.titlePinned}
  final bool? titlePinned;

  /// {@macro UnaDialog.descriptionPinned}
  final bool? descriptionPinned;

  /// {@macro UnaDialog.actionsPinned}
  final bool? actionsPinned;

  /// The colour of the barrier behind the dialog. Defaults to shadcn's
  /// `bg-black/10`, which reads because the barrier is also blurred.
  final Color? barrierColor;

  /// {@macro UnaDialog.barrierBlurSigma}
  final double? barrierBlurSigma;

  /// Whether the barrier is blurred in a phone's browser too (on the web,
  /// in iOS or Android, an iPad included). Off by default: there the blur
  /// behind a dialog or a sheet cost frames, so the page behind is only
  /// tinted, with
  /// [barrierColor] deepened two and a half times to make up for it. A
  /// computer's browser and a native app blur as [barrierBlurSigma] says.
  final bool? barrierBlurInMobileBrowser;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaDialogTheme? lerp(
    UnaDialogTheme? a,
    UnaDialogTheme? b,
    double t,
  ) => _$UnaDialogTheme.lerp(a, b, t);

  // The generated `==` compares lists by identity, so a theme built with a
  // non-const list would never equal its own rebuild, and UnaAnimatedTheme
  // would re-lerp on every frame. Compare the lists by value, then let the
  // generated `==` compare everything else against a copy that shares them.
  @override
  bool operator ==(Object other) =>
      other is UnaDialogTheme &&
      listEquals(shadows, other.shadows) &&
      super == other.copyWith(shadows: shadows);

  // Equal themes must hash alike, and the lists may differ in identity.
  @override
  int get hashCode => Object.hash(
    runtimeType,
    Object.hashAll(shadows ?? const []),
  );
}
