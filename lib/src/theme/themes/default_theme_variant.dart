import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/button.dart';
import 'package:una/src/components/select.dart';
import 'package:una/src/icons/phosphor_icons.dart';
import 'package:una/src/raw_components/portal.dart';
import 'package:una/src/theme/color_scheme/base.dart';
import 'package:una/src/theme/components/accordion.dart';
import 'package:una/src/theme/components/action_sheet.dart';
import 'package:una/src/theme/components/alert.dart';
import 'package:una/src/theme/components/app_bar.dart';
import 'package:una/src/theme/components/avatar.dart';
import 'package:una/src/theme/components/badge.dart';
import 'package:una/src/theme/components/board.dart';
import 'package:una/src/theme/components/bottom_navigation_bar.dart';
import 'package:una/src/theme/components/breadcrumb.dart';
import 'package:una/src/theme/components/button.dart';
import 'package:una/src/theme/components/button_sizes.dart';
import 'package:una/src/theme/components/calendar.dart';
import 'package:una/src/theme/components/card.dart';
import 'package:una/src/theme/components/carousel.dart';
import 'package:una/src/theme/components/chart.dart';
import 'package:una/src/theme/components/chat_bubble.dart';
import 'package:una/src/theme/components/chat_list.dart';
import 'package:una/src/theme/components/checkbox.dart';
import 'package:una/src/theme/components/chip.dart';
import 'package:una/src/theme/components/collapsible.dart';
import 'package:una/src/theme/components/command.dart';
import 'package:una/src/theme/components/context_menu.dart';
import 'package:una/src/theme/components/date_picker.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/components/default_keyboard_toolbar.dart';
import 'package:una/src/theme/components/dialog.dart';
import 'package:una/src/theme/components/divider.dart';
import 'package:una/src/theme/components/empty.dart';
import 'package:una/src/theme/components/floating_action_button.dart';
import 'package:una/src/theme/components/glass.dart';
import 'package:una/src/theme/components/icon_tile.dart';
import 'package:una/src/theme/components/indicator_badge.dart';
import 'package:una/src/theme/components/kbd.dart';
import 'package:una/src/theme/components/layout.dart';
import 'package:una/src/theme/components/list_section.dart';
import 'package:una/src/theme/components/list_tile.dart';
import 'package:una/src/theme/components/markdown.dart';
import 'package:una/src/theme/components/menubar.dart';
import 'package:una/src/theme/components/navigation_bar.dart';
import 'package:una/src/theme/components/navigation_menu.dart';
import 'package:una/src/theme/components/navigation_rail.dart';
import 'package:una/src/theme/components/otp_field.dart';
import 'package:una/src/theme/components/pagination.dart';
import 'package:una/src/theme/components/phosphor_icon.dart';
import 'package:una/src/theme/components/popover.dart';
import 'package:una/src/theme/components/progress_bar.dart';
import 'package:una/src/theme/components/radio.dart';
import 'package:una/src/theme/components/refresh_indicator.dart';
import 'package:una/src/theme/components/resizable.dart';
import 'package:una/src/theme/components/scroll_area.dart';
import 'package:una/src/theme/components/select.dart';
import 'package:una/src/theme/components/select_option.dart';
import 'package:una/src/theme/components/sheet.dart';
import 'package:una/src/theme/components/sidebar.dart';
import 'package:una/src/theme/components/skeleton.dart';
import 'package:una/src/theme/components/slider.dart';
import 'package:una/src/theme/components/spinner.dart';
import 'package:una/src/theme/components/stepper.dart';
import 'package:una/src/theme/components/streaming_text.dart';
import 'package:una/src/theme/components/swipe_actions.dart';
import 'package:una/src/theme/components/switch.dart';
import 'package:una/src/theme/components/table.dart';
import 'package:una/src/theme/components/tabs.dart';
import 'package:una/src/theme/components/text_field.dart';
import 'package:una/src/theme/components/text_selection.dart';
import 'package:una/src/theme/components/textarea.dart';
import 'package:una/src/theme/components/time_field.dart';
import 'package:una/src/theme/components/time_picker.dart';
import 'package:una/src/theme/components/timeline.dart';
import 'package:una/src/theme/components/toast.dart';
import 'package:una/src/theme/components/toggle.dart';
import 'package:una/src/theme/components/tooltip.dart';
import 'package:una/src/theme/components/wheel_picker.dart';
import 'package:una/src/theme/form_factor.dart';
import 'package:una/src/theme/radii.dart';
import 'package:una/src/theme/spacing.dart';
import 'package:una/src/theme/style.dart';
import 'package:una/src/theme/text_role.dart';
import 'package:una/src/theme/text_theme/text_styles_default.dart';
import 'package:una/src/theme/text_theme/theme.dart';
import 'package:una/src/theme/themes/base.dart';
import 'package:una/src/theme/themes/shadows.dart';
import 'package:una/src/utils/backdrop.dart';
import 'package:una/src/utils/border.dart';
import 'package:una/src/utils/extensions/text_style.dart';

/// The default [UnaThemeVariant]: shadcn/ui's v4 components, rendered in one
/// of its styles.
///
/// Shows focus as an outward ring. `UnaThemeData` uses it unless
/// `disableSecondaryBorder` is true.
class DefaultThemeVariant extends UnaThemeVariant {
  /// Creates the variant.
  ///
  /// [style] defaults to [StyleTokens.fluid], [formFactor] to
  /// [FormFactor.desktop] and [spacing] to the 4px step. A null
  /// [menuColorScheme] makes menus follow [colorScheme], and a null
  /// [menuTranslucent] makes them follow the style. [menuAccent] defaults
  /// to [UnaMenuAccent.subtle].
  DefaultThemeVariant({
    required this.colorScheme,
    required this.radius,
    required this.effectiveTextTheme,
    StyleTokens style = StyleTokens.fluid,
    this.formFactor = FormFactor.desktop,
    this.spacing = const Spacing(),
    this.menuColorScheme,
    this.menuTranslucent,
    this.menuAccent = UnaMenuAccent.subtle,
  }) : baseStyle = style,
       style = style.forFormFactor(formFactor);

  @override
  final UnaColorScheme colorScheme;

  /// The component ("md") radius. The rest of the scale derives from it.
  @override
  final BorderRadius radius;

  @override
  final UnaTextTheme effectiveTextTheme;

  /// The style this variant was created with, before its [formFactor] was
  /// applied.
  @override
  final StyleTokens baseStyle;

  /// [baseStyle]'s metrics for [formFactor]. Every component theme reads this.
  @override
  final StyleTokens style;

  @override
  final FormFactor formFactor;

  /// The spacing scale every padding and gap is a multiple of.
  @override
  final Spacing spacing;

  /// The palette menu surfaces draw from, when it differs from the page's.
  ///
  /// shadcn's theme editor offers an "Inverted" menu colour, implemented by
  /// giving every menu surface — select, dropdown, context menu, menubar —
  /// the `dark` class, i.e. the *whole* opposite-brightness token set. Pass
  /// that scheme here and the menu component themes are derived from it while
  /// everything else keeps using [colorScheme]. Null means menus follow the
  /// page.
  final UnaColorScheme? menuColorScheme;

  /// Whether menu surfaces are translucent.
  ///
  /// Null, the default, leaves it to the style: menus are glass when its
  /// [StyleTokens.popoverOpacity] is below 1, as in `una`, and solid
  /// otherwise. True is shadcn's "Translucent" finish whatever the style —
  /// the popover colour at 70% over a backdrop blur, with row highlights as
  /// a `foreground/10` wash so they read through the glass. False keeps
  /// menus solid even in a glass style.
  final bool? menuTranslucent;

  /// How strongly menus highlight their rows; see [UnaMenuAccent].
  ///
  /// It is carried here, as a choice, and read where the menu colours are
  /// derived ([menuItemHighlight]). It used to be written into the colour
  /// scheme instead — `accent = primary` — which recoloured everything
  /// else that draws with the accent: selected cards and chips, incoming
  /// chat bubbles, icon tiles.
  final UnaMenuAccent menuAccent;

  /// The radius scale derived from [radius].
  @override
  Radii get radii => Radii(radius, style.radiusScale);

  @override
  DefaultThemeVariant rebuild({
    UnaColorScheme? colorScheme,
    BorderRadius? radius,
    UnaTextTheme? effectiveTextTheme,
    StyleTokens? style,
    FormFactor? formFactor,
    Spacing? spacing,
    Object? menuColorScheme = unsetMenuColorScheme,
    Object? menuTranslucent = unsetMenuTranslucent,
    UnaMenuAccent? menuAccent,
  }) {
    return DefaultThemeVariant(
      colorScheme: colorScheme ?? this.colorScheme,
      radius: radius ?? this.radius,
      effectiveTextTheme: effectiveTextTheme ?? this.effectiveTextTheme,
      style: style ?? baseStyle,
      formFactor: formFactor ?? this.formFactor,
      spacing: spacing ?? this.spacing,
      // `null` is meaningful here (menus follow the page), so an explicit
      // sentinel distinguishes "not passed" from "reset to null".
      menuColorScheme: identical(menuColorScheme, unsetMenuColorScheme)
          ? this.menuColorScheme
          : menuColorScheme as UnaColorScheme?,
      menuTranslucent: identical(menuTranslucent, unsetMenuTranslucent)
          ? this.menuTranslucent
          : menuTranslucent as bool?,
      menuAccent: menuAccent ?? this.menuAccent,
    );
  }

  /// Sentinel for [rebuild]'s `menuColorScheme`: `null` there is meaningful
  /// ("menus follow the page"), so "leave unchanged" needs its own value.
  static const Object unsetMenuColorScheme = Object();

  /// Sentinel for [rebuild]'s `menuTranslucent`: `null` there is meaningful
  /// ("menus follow the style"), so "leave unchanged" needs its own value.
  static const Object unsetMenuTranslucent = _Unset();

  /// Scales a metric shadcn expresses in spacing units.
  ///
  /// Tailwind's `h-9` and `px-2.5` are multiples of `--spacing`, so they follow
  /// [spacing]; its bracketed literals — `h-[18.4px]`, `rounded-[4px]`,
  /// `p-[3px]` — do not. [StyleTokens] stores everything in the pixels it
  /// renders at the default 4px step, and this converts the unit-based ones
  /// when that step changes.
  double scaled(double value) => value * spacing.step / 4;

  /// Table headers and footers.
  ///
  /// Most styles simply bold the body size; `sera` sets them as small
  /// uppercase overlines, which is what [StyleTokens.overline] carries.
  TextStyle get _tableHeaderStyle => style.overline.uppercase
      ? style.overline.apply(effectiveTextTheme.muted)
      : style.body
            .apply(effectiveTextTheme.muted)
            .copyWith(fontWeight: style.label.fontWeight);

  /// The border a text field draws.
  ///
  /// Most styles box the field; `sera` underlines it, which is what
  /// [StyleTokens.underlinedFields] selects.
  /// The focus ring for an element with the given corner radius.
  ///
  /// `OutwardBorderPainter` inflates by `offset` and strokes inside it, so
  /// `offset == width` puts the stroke flush against the element; each
  /// *rounded* corner grows by the ring width so the two stay concentric,
  /// while square corners stay square (adding to them would round the ring
  /// on the square styles).
  UnaBorder ringFor(BorderRadius elementRadius) {
    Radius inflate(Radius corner) => corner == Radius.zero
        ? Radius.zero
        : Radius.elliptical(
            corner.x + style.ringWidth,
            corner.y + style.ringWidth,
          );
    return UnaBorder.all(
      width: style.ringWidth,
      color: colorScheme.ring.withValues(alpha: style.ringOpacity),
      borderRadius: BorderRadius.only(
        topLeft: inflate(elementRadius.topLeft),
        topRight: inflate(elementRadius.topRight),
        bottomLeft: inflate(elementRadius.bottomLeft),
        bottomRight: inflate(elementRadius.bottomRight),
      ),
      offset: style.ringWidth,
    );
  }

  /// Whether [scheme] is a dark palette.
  ///
  /// A variant is built from a scheme, not a [Brightness], so dark-only
  /// treatments (`dark:bg-input/30`, `dark:ring-foreground/10`) key off the
  /// background's luminance.
  static bool _schemeIsDark(UnaColorScheme scheme) =>
      scheme.background.computeLuminance() < .5;

  bool get _isDark => _schemeIsDark(colorScheme);

  /// A colour at a fraction of its own opacity — Tailwind's `input/30`.
  ///
  /// The dark `--input` is already a translucent white, and `bg-input/30`
  /// multiplies that alpha rather than replacing it, so 15% becomes 4.5%.
  static Color _wash(Color color, double factor) =>
      color.withValues(alpha: color.a * factor);

  /// Resolves one of the named washes a style can paint, against [scheme].
  Color? _fill(UnaSurfaceFill fill, UnaColorScheme scheme) => switch (fill) {
    UnaSurfaceFill.none => null,
    UnaSurfaceFill.background => scheme.background,
    UnaSurfaceFill.muted => scheme.muted,
    UnaSurfaceFill.muted50 => _wash(scheme.muted, .5),
    UnaSurfaceFill.input20 => _wash(scheme.input, .2),
    UnaSurfaceFill.input30 => _wash(scheme.input, .3),
    UnaSurfaceFill.input50 => _wash(scheme.input, .5),
    UnaSurfaceFill.input90 => _wash(scheme.input, .9),
    UnaSurfaceFill.glass => _wash(scheme.card, style.glassStrongOpacity),
    UnaSurfaceFill.secondary => scheme.secondary,
    UnaSurfaceFill.card => scheme.card,
  };

  /// A card's hairline outline, shadcn's `ring-foreground/10`.
  Color get cardBorderColor => _wash(
    colorScheme.foreground,
    _isDark
        ? style.cardBorderOpacityDark ?? style.cardBorderOpacity
        : style.cardBorderOpacity,
  );

  /// A popover or menu outline on the page palette.
  Color get surfaceBorderColor => _surfaceBorderColorOf(colorScheme);

  Color _surfaceBorderColorOf(UnaColorScheme scheme) => _wash(
    scheme.foreground,
    _schemeIsDark(scheme)
        ? style.surfaceBorderOpacityDark ?? style.surfaceBorderOpacity
        : style.surfaceBorderOpacity,
  );

  /// A dialog or sheet outline, which a few styles keep at a different
  /// opacity than their menus.
  Color get dialogBorderColor => _wash(
    colorScheme.foreground,
    _isDark
        ? style.dialogBorderOpacityDark ??
              style.dialogBorderOpacity ??
              style.surfaceBorderOpacityDark ??
              style.surfaceBorderOpacity
        : style.dialogBorderOpacity ?? style.surfaceBorderOpacity,
  );

  /// The fill an unchecked checkbox or radio carries.
  ///
  /// Most styles leave them transparent in light mode and wash them with
  /// `input/30` in dark; `luma` and `rhea` fill with `input/90` in both modes,
  /// and `sera` keeps them transparent everywhere. Both controls use the same
  /// value, which is what keeps a checkbox and a radio looking like the same
  /// family.
  Color get uncheckedControlFill =>
      _fill(
        _isDark ? style.controlFillDark : style.controlFill,
        colorScheme,
      ) ??
      const Color(0x00000000);

  /// The outline of a checkbox or radio: `border-input`, or transparent in
  /// the styles that fill their controls instead of outlining them.
  Color get controlBorderColor =>
      style.controlBorderless ? const Color(0x00000000) : colorScheme.input;

  // --- Menus ---------------------------------------------------------------

  /// The palette menu surfaces are derived from; see [menuColorScheme].
  UnaColorScheme get menuScheme => menuColorScheme ?? colorScheme;

  bool get _menuIsDark => _schemeIsDark(menuScheme);

  // --- Glass -----------------------------------------------------------

  /// [StyleTokens.popoverOpacity] for [scheme]'s brightness.
  double _popoverOpacityOf(UnaColorScheme scheme) => _schemeIsDark(scheme)
      ? style.popoverOpacityDark ?? style.popoverOpacity
      : style.popoverOpacity;

  /// The filter behind this style's glass.
  ImageFilter? get _glassFilter => Backdrop.filterFor(
    blur: style.glassBlur,
    saturation: style.glassSaturation,
  );

  /// The fill of a popover-style surface on the page palette: the popover
  /// colour, at the style's [StyleTokens.popoverOpacity].
  Color get popoverSurfaceColor =>
      _wash(colorScheme.popover, _popoverOpacityOf(colorScheme));

  /// The backdrop filter of a popover-style surface on the page palette, or
  /// null when the style keeps them solid.
  ImageFilter? get popoverFilter =>
      _popoverOpacityOf(colorScheme) < 1 ? _glassFilter : null;

  /// How opaque menu surfaces are; see [menuTranslucent].
  double get _menuOpacity => switch (menuTranslucent) {
    false => 1,
    // shadcn's `bg-popover/70`, or thinner still if the style already is.
    true => math.min(.7, _popoverOpacityOf(menuScheme)),
    null => _popoverOpacityOf(menuScheme),
  };

  /// The surface behind a menu's rows.
  Color get menuSurfaceColor => _wash(menuScheme.popover, _menuOpacity);

  /// A menu surface's hairline outline, on the menu palette.
  Color get menuSurfaceBorderColor => _surfaceBorderColorOf(menuScheme);

  /// How much of [scheme]'s foreground washes a highlighted row on it, or
  /// null when the row takes an opaque highlight instead.
  ///
  /// The style's [StyleTokens.menuHighlightOpacity] for the scheme's
  /// brightness — unless [menuAccent] is bold: that asks for a filled
  /// highlight, and gets one.
  double? _highlightWashOf(UnaColorScheme scheme) {
    if (menuAccent == UnaMenuAccent.bold) return null;
    return _schemeIsDark(scheme)
        ? style.menuHighlightOpacityDark ?? style.menuHighlightOpacity
        : style.menuHighlightOpacity;
  }

  /// The opacity of the wash behind a highlighted menu row, or null when
  /// the row is filled with the accent.
  ///
  /// shadcn's translucent finish washes with `foreground/10`; otherwise it
  /// is the style's say (see [_highlightWashOf]).
  double? get _menuHighlightWash =>
      menuTranslucent ?? false ? .1 : _highlightWashOf(menuScheme);

  /// The highlight behind a hovered or open menu row.
  ///
  /// `focus:bg-accent` in a style that says nothing else, and the menu
  /// palette's primary with a bold [menuAccent]. A style with a
  /// [StyleTokens.menuHighlightOpacity] — `una`, whose menus are glass
  /// — and shadcn's translucent finish wash the row with the menu's
  /// foreground instead, so the highlight sits *in* the glass rather than
  /// on it as an opaque, near-white slab.
  Color get menuItemHighlight {
    final wash = _menuHighlightWash;
    if (wash != null) return _wash(menuScheme.foreground, wash);
    return menuAccent == UnaMenuAccent.bold
        ? menuScheme.primary
        : menuScheme.accent;
  }

  /// The text and icon colour on [menuItemHighlight]:
  /// `focus:text-accent-foreground` on the accent, the primary's foreground
  /// on a bold highlight, and the row's resting colour on a wash.
  Color get menuItemHighlightForeground {
    if (_menuHighlightWash != null) return menuScheme.popoverForeground;
    return menuAccent == UnaMenuAccent.bold
        ? menuScheme.primaryForeground
        : menuScheme.accentForeground;
  }

  /// The backdrop filter of menu surfaces: null while they are solid, the
  /// style's glass when the style has one, and otherwise shadcn's
  /// `backdrop-blur-2xl backdrop-saturate-150` — CSS's `blur(40px)` is a
  /// Gaussian with sigma 20.
  ImageFilter? get menuFilter {
    if (_menuOpacity >= 1) return null;
    final styleIsGlass =
        style.popoverOpacity < 1 || (style.popoverOpacityDark ?? 1) < 1;
    return styleIsGlass
        ? _glassFilter
        : Backdrop.filterFor(blur: 20, saturation: 1.5);
  }

  /// A menu row's height: its vertical padding around one line of body text.
  ///
  /// shadcn sizes rows implicitly (`py-1.5 text-sm` is 6 + 20 + 6 = 32);
  /// a fixed 32 was only ever correct for the default style.
  double get menuItemHeight =>
      2 * scaled(style.itemPaddingY) + _lineHeightOf(style.body);

  /// The rendered line height of [role], following Tailwind's default line
  /// heights (`text-sm` is 14/20, `text-xs` is 12/16) when the role does not
  /// set one.
  double _lineHeightOf(TextRole role) {
    final ratio = role.height ?? (role.fontSize <= 12 ? 16 / 12 : 20 / 14);
    return role.fontSize * ratio;
  }

  /// What a field paints behind itself: `bg-transparent` with a dark
  /// `input/30` wash by default, a stronger wash in the filled styles.
  Color? get fieldFillColor => _fill(
    _isDark ? style.fieldFillDark : style.fieldFill,
    colorScheme,
  );

  /// A field's outline colour: `border-input`, or transparent in the styles
  /// that fill their fields instead of outlining them.
  Color get fieldBorderColor =>
      style.fieldBorderless ? const Color(0x00000000) : colorScheme.input;

  /// The border a multi-line field draws.
  ///
  /// Same treatment as [fieldBorder] but on [StyleTokens.textareaRadius],
  /// which stays moderate even in the pill-shaped styles.
  UnaBorder get textareaBorder => style.underlinedFields
      ? fieldBorder
      : UnaBorder.all(
          width: 1,
          color: fieldBorderColor,
          borderRadius: radii.resolve(style.textareaRadius),
        );

  /// The border a single-line field draws: `border-input` on the control
  /// radius, or a bottom rule only in the underlined styles.
  UnaBorder get fieldBorder => style.underlinedFields
      ? UnaBorder(
          bottom: UnaBorderSide(width: 1, color: colorScheme.input),
          borderRadius: BorderRadius.zero,
        )
      : UnaBorder.all(
          width: 1,
          color: fieldBorderColor,
          borderRadius: controlRadius,
        );

  /// The inner inset the focus treatment reserves inside a control's border.
  ///
  /// This variant shows focus as an outward ring, which needs no room inside
  /// the control, so there is none. The no-secondary-border variant recolours
  /// a 2px inner border instead and reserves that thickness here, so focusing
  /// never shifts the content.
  @protected
  EdgeInsetsGeometry? focusReserve(double borderWidth) => null;

  /// The radius controls use, per [style].
  BorderRadius get controlRadius => radii.resolve(style.buttonRadius);

  /// Applies [StyleTokens.surfaceRadiusCap] to a resolved radius —
  /// `rhea`'s `rounded-[min(var(--radius-4xl),24px)]`.
  BorderRadius _capped(BorderRadius resolved) {
    final cap = style.surfaceRadiusCap;
    if (cap == null) return resolved;
    Radius clamp(Radius r) =>
        Radius.elliptical(math.min(r.x, cap), math.min(r.y, cap));
    return BorderRadius.only(
      topLeft: clamp(resolved.topLeft),
      topRight: clamp(resolved.topRight),
      bottomLeft: clamp(resolved.bottomLeft),
      bottomRight: clamp(resolved.bottomRight),
    );
  }

  /// The radius cards use, per [style].
  BorderRadius get cardRadius => _capped(radii.resolve(style.cardRadius));

  /// The radius dialogs and sheets use, per [style].
  BorderRadius get dialogRadius => _capped(radii.resolve(style.dialogRadius));

  /// The radius popovers, select and menu surfaces use, per [style].
  BorderRadius get popoverRadius => radii.resolve(style.popoverRadius);

  /// The radius command palettes use, per [style].
  BorderRadius get commandRadius => _capped(radii.resolve(style.commandRadius));

  /// The radius rows inside a surface use, per [style].
  BorderRadius get itemRadius => radii.resolve(style.itemRadius);

  /// The calendar's `--cell-radius`, per [style].
  BorderRadius get _calendarCellRadius =>
      radii.resolve(style.calendarCellRadius);

  @override
  UnaButtonTheme primaryButtonTheme() {
    return UnaButtonTheme(
      textStyle: style.label.apply(effectiveTextTheme.small),
      backgroundColor: colorScheme.primary,
      // `hover:bg-primary/80`.
      hoverBackgroundColor: _wash(colorScheme.primary, .8),
      foregroundColor: colorScheme.primaryForeground,
      hoverForegroundColor: colorScheme.primaryForeground,
      decoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: controlRadius,
          width: 0,
          padding: focusReserve(0),
        ),
      ),
      gap: scaled(style.buttonGap),
      expands: false,
    );
  }

  @override
  UnaButtonTheme secondaryButtonTheme() {
    final fill =
        _fill(style.secondaryButtonFill, colorScheme) ?? colorScheme.secondary;
    return UnaButtonTheme(
      textStyle: style.label.apply(effectiveTextTheme.small),
      backgroundColor: fill,
      // `hover:bg-[color-mix(in_oklch,var(--secondary),var(--foreground)_5%)]`:
      // a nudge towards the foreground rather than towards transparency, so
      // the hover reads on any page colour.
      hoverBackgroundColor: Color.lerp(
        fill,
        colorScheme.foreground,
        .05,
      ),
      foregroundColor: colorScheme.secondaryForeground,
      hoverForegroundColor: colorScheme.secondaryForeground,
      decoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: controlRadius,
          width: 0,
          padding: focusReserve(0),
        ),
      ),
      gap: scaled(style.buttonGap),
      expands: false,
    );
  }

  @override
  UnaButtonTheme destructiveButtonTheme() {
    // The destructive button is a *soft* tint, not a solid fill:
    // `bg-destructive/10 text-destructive hover:bg-destructive/20`, one step
    // stronger in dark mode (`dark:bg-destructive/20 dark:hover:bg-destructive/30`).
    return UnaButtonTheme(
      textStyle: style.label.apply(effectiveTextTheme.small),
      backgroundColor: _wash(colorScheme.destructive, _isDark ? .2 : .1),
      hoverBackgroundColor: _wash(colorScheme.destructive, _isDark ? .3 : .2),
      foregroundColor: colorScheme.destructive,
      hoverForegroundColor: colorScheme.destructive,
      decoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: controlRadius,
          width: 0,
          padding: focusReserve(0),
        ),
        // `focus-visible:ring-destructive/20 dark:focus-visible:ring-destructive/40`.
        secondaryFocusedBorder: UnaBorder.all(
          width: style.ringWidth,
          color: _wash(colorScheme.destructive, _isDark ? .4 : .2),
          borderRadius: controlRadius.add(
            BorderRadius.circular(style.ringWidth),
          ),
          offset: style.ringWidth,
        ),
      ),
      gap: scaled(style.buttonGap),
      expands: false,
    );
  }

  @override
  UnaButtonTheme outlineButtonTheme() {
    // `border-border bg-background hover:bg-muted hover:text-foreground`,
    // with `dark:bg-input/30 dark:border-input dark:hover:bg-input/50` — and
    // per-style fills, which is what the [UnaSurfaceFill] tokens carry.
    final fill = _fill(
      _isDark ? style.outlineButtonFillDark : style.outlineButtonFill,
      colorScheme,
    );
    final hoverFill = _fill(
      _isDark ? style.outlineButtonHoverFillDark : style.outlineButtonHoverFill,
      colorScheme,
    );
    return UnaButtonTheme(
      textStyle: style.label.apply(effectiveTextTheme.small),
      backgroundColor: fill,
      // A scheme whose hover colour is a wash (blue's `muted` is 4% of the
      // foreground) would turn an opaque button see-through on hover — over
      // a photograph the picture shows through. The wash goes over the
      // button's own fill instead.
      hoverBackgroundColor:
          fill != null && hoverFill != null && fill.a == 1 && hoverFill.a < 1
          ? Color.alphaBlend(hoverFill, fill)
          : hoverFill,
      foregroundColor: colorScheme.foreground,
      hoverForegroundColor: colorScheme.foreground,
      shadows: style.controlShadow,
      decoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: controlRadius,
          color: style.outlineButtonStrongBorder
              ? colorScheme.borderStrong
              : _isDark && style.outlineButtonDarkInputBorder
              ? colorScheme.input
              : colorScheme.border,
          width: 1,
          padding: focusReserve(1),
        ),
      ),
      gap: scaled(style.buttonGap),
      expands: false,
    );
  }

  @override
  UnaButtonTheme ghostButtonTheme() {
    // `hover:bg-muted hover:text-foreground dark:hover:bg-muted/50`. The rest
    // colour is simply the inherited body colour — using the primary here
    // painted ghost content in the accent hue on themed palettes.
    return UnaButtonTheme(
      textStyle: style.label.apply(effectiveTextTheme.small),
      hoverBackgroundColor: _isDark
          ? _wash(colorScheme.muted, .5)
          : colorScheme.muted,
      foregroundColor: colorScheme.foreground,
      hoverForegroundColor: colorScheme.foreground,
      decoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: controlRadius,
          width: 0,
          padding: focusReserve(0),
        ),
      ),
      gap: scaled(style.buttonGap),
      expands: false,
    );
  }

  @override
  UnaButtonTheme glassButtonTheme() {
    // What lies on the glass: the foreground, and a wash of it under the
    // pointer and the finger, so the response reads over any picture. The
    // glass is drawn by the button (`UnaGlassTheme`, Liquid Glass where the
    // app draws it), and it is round: a capsule with a label, a circle
    // without, as glass controls are on iOS.
    return UnaButtonTheme(
      textStyle: style.label.apply(effectiveTextTheme.small),
      hoverBackgroundColor: _wash(colorScheme.foreground, .08),
      pressedBackgroundColor: _wash(colorScheme.foreground, .14),
      foregroundColor: colorScheme.foreground,
      hoverForegroundColor: colorScheme.foreground,
      decoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: radii.full,
          width: 0,
          padding: focusReserve(0),
        ),
      ),
      gap: scaled(style.buttonGap),
      expands: false,
    );
  }

  @override
  UnaButtonTheme linkButtonTheme() {
    return UnaButtonTheme(
      textStyle: style.label.apply(effectiveTextTheme.small),
      foregroundColor: colorScheme.primary,
      hoverForegroundColor: colorScheme.primary,
      // `sera` underlines its links at rest; every style underlines on hover.
      textDecoration: style.linkUnderline ? TextDecoration.underline : null,
      hoverTextDecoration: TextDecoration.underline,
      gap: scaled(style.buttonGap),
      expands: false,
    );
  }

  @override
  UnaButtonSizesTheme buttonSizesTheme() {
    // Matches shadcn/ui's button sizes: default `h-9 px-4 py-2`,
    // sm `h-8 px-3`, lg `h-10 px-6`, icon `size-9`. The icon sizes are the
    // style's `[&_svg:not([class*='size-'])]:size-*`, which is why the square
    // sizes carry their own rather than reusing sm/lg.
    return UnaButtonSizesTheme(
      regular: UnaButtonSizeTheme(
        height: scaled(style.buttonHeight),
        padding: EdgeInsets.symmetric(horizontal: scaled(style.buttonPaddingX)),
        iconSize: scaled(style.buttonIconSize),
      ),
      sm: UnaButtonSizeTheme(
        height: scaled(style.buttonHeightSm),
        padding: EdgeInsets.symmetric(
          horizontal: scaled(style.buttonPaddingXSm),
        ),
        iconSize: scaled(style.buttonIconSizeSm),
      ),
      lg: UnaButtonSizeTheme(
        height: scaled(style.buttonHeightLg),
        padding: EdgeInsets.symmetric(
          horizontal: scaled(style.buttonPaddingXLg),
        ),
        iconSize: scaled(style.buttonIconSizeLg),
      ),
      icon: UnaButtonSizeTheme(
        height: scaled(style.iconButtonSize),
        width: scaled(style.iconButtonSize),
        padding: EdgeInsets.zero,
        iconSize: scaled(style.iconButtonIconSize),
      ),
      iconSm: UnaButtonSizeTheme(
        height: scaled(style.iconButtonSizeSm),
        width: scaled(style.iconButtonSizeSm),
        padding: EdgeInsets.zero,
        iconSize: scaled(style.iconButtonIconSizeSm),
      ),
      iconLg: UnaButtonSizeTheme(
        height: scaled(style.iconButtonSizeLg),
        width: scaled(style.iconButtonSizeLg),
        padding: EdgeInsets.zero,
        iconSize: scaled(style.iconButtonIconSizeLg),
      ),
    );
  }

  @override
  UnaBadgeTheme primaryBadgeTheme() {
    if (style.flatBadges) {
      return _flatBadgeTheme(colorScheme.foreground);
    }
    // No hover: the reference only restyles badges rendered as links
    // (`[a]:hover:bg-primary/80`); a plain badge is inert.
    return UnaBadgeTheme(
      // `[&>svg]:size-3`.
      iconSize: scaled(style.badgeIconSize),
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.primaryForeground,
      borderRadius: _badgeBorderRadius,
      padding: _badgePadding,
      textStyle: style.caption.apply(effectiveTextTheme.small),
    );
  }

  @override
  UnaBadgeTheme secondaryBadgeTheme() {
    if (style.flatBadges) {
      return _flatBadgeTheme(colorScheme.mutedForeground);
    }
    final fill =
        _fill(style.secondaryBadgeFill, colorScheme) ?? colorScheme.secondary;
    return UnaBadgeTheme(
      // `[&>svg]:size-3`.
      iconSize: scaled(style.badgeIconSize),
      backgroundColor: fill,
      foregroundColor: style.secondaryBadgeSubtle
          ? colorScheme.foregroundSubtle
          : colorScheme.secondaryForeground,
      borderRadius: _badgeBorderRadius,
      padding: _badgePadding,
      textStyle: style.caption.apply(effectiveTextTheme.small),
    );
  }

  @override
  UnaBadgeTheme destructiveBadgeTheme() {
    if (style.flatBadges) {
      return _flatBadgeTheme(colorScheme.destructive);
    }
    // A soft tint like the destructive button:
    // `bg-destructive/10 text-destructive dark:bg-destructive/20`.
    return UnaBadgeTheme(
      // `[&>svg]:size-3`.
      iconSize: scaled(style.badgeIconSize),
      backgroundColor: _wash(colorScheme.destructive, _isDark ? .2 : .1),
      foregroundColor: colorScheme.destructive,
      borderRadius: _badgeBorderRadius,
      padding: _badgePadding,
      textStyle: style.caption.apply(effectiveTextTheme.small),
    );
  }

  @override
  UnaBadgeTheme outlineBadgeTheme() {
    if (style.flatBadges) {
      return _flatBadgeTheme(colorScheme.foreground);
    }
    return UnaBadgeTheme(
      // `[&>svg]:size-3`.
      iconSize: scaled(style.badgeIconSize),
      foregroundColor: colorScheme.foreground,
      borderRadius: _badgeBorderRadius,
      borderColor: colorScheme.border,
      padding: _badgePadding,
      textStyle: style.caption.apply(effectiveTextTheme.small),
    );
  }

  /// Badge geometry: `rounded-4xl px-2 py-0.5` — a pill (null) in every
  /// style except the square ones.
  BorderRadius? get _badgeBorderRadius => switch (style.badgeRadius) {
    final token? => radii.resolve(token),
    null when style.buttonRadius == RadiusToken.none => BorderRadius.zero,
    null => null,
  };

  EdgeInsetsGeometry get _badgePadding {
    final horizontal = scaled(style.badgePaddingX);
    // A fixed-height badge centres its label, so only the sides are padded.
    final height = style.badgeHeight;
    if (height == null) {
      return EdgeInsets.symmetric(
        horizontal: horizontal,
        vertical: spacing(.5),
      );
    }
    final vertical = (scaled(height) - _lineHeightOf(style.caption)) / 2;
    return EdgeInsets.symmetric(
      horizontal: horizontal,
      vertical: vertical < 0 ? 0 : vertical,
    );
  }

  /// `sera`'s badges are bare uppercase captions: no fill, border or padding.
  UnaBadgeTheme _flatBadgeTheme(Color foreground) => UnaBadgeTheme(
    // `[&>svg]:size-3`.
    iconSize: scaled(style.badgeIconSize),
    foregroundColor: foreground,
    borderRadius: BorderRadius.zero,
    padding: EdgeInsets.zero,
    textStyle: style.caption.apply(effectiveTextTheme.small),
  );

  @override
  UnaAvatarTheme avatarTheme() {
    return UnaAvatarTheme(
      // `size-8`, with `size-10` as the large step.
      size: Size.square(style.avatarSize),
      shape: const CircleBorder(),
      backgroundColor: colorScheme.muted,
    );
  }

  @override
  UnaBreadcrumbTheme breadcrumbTheme() {
    return UnaBreadcrumbTheme(
      // No default `ellipsis` widget: [UnaBreadcrumbEllipsis] already renders
      // the same icon from `ellipsisSize` and `colorScheme.mutedForeground`,
      // and nothing reads this field. Defaulting it to a non-const Widget gave
      // UnaBreadcrumbTheme identity equality, which propagated all the way up
      // and made every UnaThemeData unequal to every other.
      spacing: 10,
      ellipsisSize: 16,
      separatorSize: 14,
      itemTextStyle: style.body
          .apply(effectiveTextTheme.small)
          .fallback(color: colorScheme.mutedForeground),
      lastItemTextColor: colorScheme.foreground,
      linkTextStyle: style.body
          .apply(effectiveTextTheme.small)
          .fallback(color: colorScheme.mutedForeground),
      linkNormalTextColor: colorScheme.mutedForeground,
      linkHoverTextColor: colorScheme.foreground,
      mainAxisAlignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      dropdownMenuBackgroundColor: colorScheme.popover,
      dropdownMenuPadding: spacing.all(1),
      dropdownTextStyle: style.body
          .apply(effectiveTextTheme.small)
          .fallback(
            color: colorScheme.foreground,
          ),
      dropdownItemPadding: spacing.symmetric(horizontal: 3, vertical: 2.5),
      dropdownMenuAnchor: const AnchorAuto(
        offset: Offset(0, 4),
        targetAnchor: AlignmentDirectional.bottomStart,
        followerAnchor: AlignmentDirectional.bottomEnd,
        fallback: AnchorAuto(
          offset: Offset(0, -4),
          targetAnchor: AlignmentDirectional.topStart,
          followerAnchor: AlignmentDirectional.topEnd,
        ),
      ),
      dropdownArrowGap: 4,
    );
  }

  double get _tooltipOpacity => _isDark
      ? style.tooltipOpacityDark ?? style.tooltipOpacity
      : style.tooltipOpacity;

  @override
  UnaTooltipTheme tooltipTheme() {
    return UnaTooltipTheme(
      // The tooltip pops out of its trigger on the motion tokens, read
      // where it is built.
      // `px-3 py-1.5` — fixed across the styles, unlike the popover's.
      padding: spacing.symmetric(horizontal: 3, vertical: 1.5),
      // The inverted surface: `bg-foreground text-background`, with no
      // border and no shadow, at the tooltip's own radius (`rounded-md`,
      // tighter than the popover's in most styles).
      decoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: radii.resolve(style.tooltipRadius),
          width: 0,
        ),
        // Glass in a style with a tooltip opacity below 1.
        color: _wash(colorScheme.foreground, _tooltipOpacity),
      ),
      filter: _tooltipOpacity < 1 ? _glassFilter : null,
      // `text-xs` on the inverted surface.
      textStyle: effectiveTextTheme.muted.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.normal,
        color: colorScheme.background,
      ),
      // `max-w-xs`.
      maxWidth: 320,
      showArrow: true,
      // `size-2.5 rotate-45 rounded-[2px]`; the square styles keep the tip
      // sharp (`rounded-none`).
      arrowSize: scaled(10),
      arrowRadius: style.itemRadius == RadiusToken.none ? 0 : 2,
      anchor: const AnchorAuto(
        offset: Offset(0, -4),
        followerAnchor: Alignment.topCenter,
        targetAnchor: Alignment.topCenter,
        fallback: AnchorAuto(
          offset: Offset(0, 4),
        ),
      ),
    );
  }

  @override
  UnaPopoverTheme popoverTheme() {
    return UnaPopoverTheme(
      // A popover — and every menu, select list and picker built on one —
      // arrives and leaves on the motion tokens, read where it is built so
      // `UnaThemeData(motion:)` and reduced motion reach it.
      shadows: style.popoverShadow,
      textStyle: style.body.apply(effectiveTextTheme.muted),
      padding: EdgeInsets.all(scaled(style.popoverPadding)),
      decoration: UnaDecoration(
        color: popoverSurfaceColor,
        shadows: style.popoverShadow,
        border: UnaBorder.all(
          borderRadius: popoverRadius,
          color: surfaceBorderColor,
          width: 1,
        ),
      ),
      filter: popoverFilter,
      // For a popover that asks for an arrow (`UnaPopover(showArrow: true)`,
      // `UnaHoverCard`): the tooltip's shape a step larger, for a surface
      // with wider corners — about 7 tall on a foot of 16.
      arrowSize: scaled(14),
      arrowRadius: style.itemRadius == RadiusToken.none ? 0 : 2,
      anchor: const AnchorAuto(
        offset: Offset(0, 4),
        fallback: AnchorAuto(
          offset: Offset(0, -4),
          followerAnchor: Alignment.topCenter,
          targetAnchor: Alignment.topCenter,
        ),
      ),
    );
  }

  @override
  UnaDecoration decorationTheme() {
    return UnaDecoration(
      secondaryBorder: UnaBorder.all(
        width: 0,
      ),
      // shadcn/ui's focus ring is `focus-visible:ring-[3px] ring-ring/50`:
      // a 3px ring at 50% opacity sitting directly against the element, with
      // no gap. Tailwind paints it as a box-shadow with zero offset and 3px
      // spread.
      //
      // OutwardBorderPainter inflates the rect by `offset` and strokes
      // inside it, so `offset == width` makes the stroke occupy exactly
      // [0, 3] outside the element. The previous `offset: 4` with a 2px stroke
      // left 2px of blank space between element and ring — the visible "gap".
      // The outer radius is the element radius plus the ring width so the two
      // stay concentric.
      secondaryFocusedBorder: ringFor(controlRadius),
      labelStyle: style.body
          .apply(effectiveTextTheme.muted)
          .copyWith(
            height: 1.375,
            color: colorScheme.foreground,
          ),
      errorStyle: style.body
          .apply(effectiveTextTheme.muted)
          .copyWith(
            fontWeight: FontWeight.w500,
            color: colorScheme.destructive,
          ),
      labelPadding: spacing.only(bottom: 2),
      descriptionStyle: style.body.apply(effectiveTextTheme.muted),
      descriptionPadding: spacing.only(top: 2),
      errorPadding: spacing.only(top: 2),
      errorLabelStyle: style.body
          .apply(effectiveTextTheme.muted)
          .copyWith(
            fontWeight: FontWeight.w500,
            color: colorScheme.destructive,
          ),
    );
  }

  /// The text theme used when the caller gives none: the [TextDefaultTheme]
  /// styles in the platform font.
  static UnaTextTheme get defaultTextTheme {
    return UnaTextTheme.custom(
      h1Large: TextDefaultTheme.h1Large(),
      h1: TextDefaultTheme.h1(),
      h2: TextDefaultTheme.h2(),
      h3: TextDefaultTheme.h3(),
      h4: TextDefaultTheme.h4(),
      p: TextDefaultTheme.p(),
      blockquote: TextDefaultTheme.blockquote(),
      table: TextDefaultTheme.table(),
      list: TextDefaultTheme.list(),
      lead: TextDefaultTheme.lead(),
      large: TextDefaultTheme.large(),
      small: TextDefaultTheme.small(),
      muted: TextDefaultTheme.muted(),
      caption: TextDefaultTheme.caption(),
    );
  }

  @override
  UnaSelectTheme selectTheme() {
    return UnaSelectTheme(
      minWidth: UnaSelect.defaultMinWidth,
      maxHeight: UnaSelect.defaultMaxHeight,
      // The reference pins the trigger at the field height
      // (`data-[size=default]:h-9` and friends), which is what keeps it level
      // with inputs and buttons on a row; its `py-2` never gets to act on a
      // single-line trigger, so only the horizontal padding is real.
      minHeight: scaled(style.inputHeight),
      padding: EdgeInsets.symmetric(
        horizontal: scaled(style.selectPaddingX),
      ),
      decoration: UnaDecoration(
        color: fieldFillColor,
        shadows: style.controlShadow,
        // The same border treatment as a text field — `sera` underlines its
        // select triggers too (`border-transparent border-b-input px-0`).
        border: fieldBorder,
      ),
      optionsPadding: EdgeInsets.all(scaled(style.menuPadding)),
      anchor: const AnchorAuto(
        offset: Offset(0, 4),
        fallback: AnchorAuto(
          offset: Offset(0, -4),
          followerAnchor: Alignment.topCenter,
          targetAnchor: Alignment.topCenter,
        ),
      ),
      searchPadding: EdgeInsets.all(scaled(style.popoverPadding) * .75),
      // The options list is a menu surface, so it draws from the menu palette
      // rather than inheriting the page popover's decoration.
      popoverDecoration: UnaDecoration(
        color: menuSurfaceColor,
        shadows: style.popoverShadow,
        border: UnaBorder.all(
          borderRadius: popoverRadius,
          color: menuSurfaceBorderColor,
          width: 1,
        ),
      ),
      filter: menuFilter,
    );
  }

  @override
  UnaSelectOptionTheme selectOptionTheme() {
    // `focus:bg-accent focus:text-accent-foreground`, with every descendant —
    // check icon included — following the highlight's foreground.
    return UnaSelectOptionTheme(
      padding: EdgeInsets.symmetric(
        horizontal: scaled(style.itemPaddingX),
        vertical: scaled(style.itemPaddingY),
      ),
      borderRadius: itemRadius,
      textStyle: style.body
          .apply(effectiveTextTheme.muted)
          .copyWith(color: menuScheme.popoverForeground),
      selectedTextStyle: style.body
          .apply(effectiveTextTheme.muted)
          .copyWith(color: menuItemHighlightForeground),
      hoveredBackgroundColor: menuItemHighlight,
      selectedIconColor: menuScheme.popoverForeground,
      selectedHoveredIconColor: menuItemHighlightForeground,
    );
  }

  @override
  UnaCardTheme cardTheme() {
    return UnaCardTheme(
      backgroundColor: _wash(
        colorScheme.card,
        _isDark
            ? style.cardOpacityDark ?? style.cardOpacity
            : style.cardOpacity,
      ),
      blur: style.cardBlur ? style.glassBlur : 0,
      saturation: style.cardBlur ? style.glassSaturation : 1,
      padding: EdgeInsets.all(scaled(style.cardPadding)),
      border: UnaBorder.all(color: cardBorderColor, width: 1),
      borderRadius: cardRadius,
      shadows: _isDark
          ? style.cardShadowDark ?? style.cardShadow
          : style.cardShadow,
      gap: scaled(style.cardGap),
      // `gap-(--card-spacing)`: sections sit a full card padding apart.
      sectionGap: scaled(style.cardPadding),
      titleStyle: style.title.apply(effectiveTextTheme.large),
      descriptionStyle: style.body.apply(effectiveTextTheme.muted),
      rowMainAxisSize: MainAxisSize.min,
      rowCrossAxisAlignment: CrossAxisAlignment.start,
      rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
      columnMainAxisSize: MainAxisSize.min,
      columnCrossAxisAlignment: CrossAxisAlignment.start,
      columnMainAxisAlignment: MainAxisAlignment.start,
    );
  }

  @override
  UnaCarouselTheme carouselTheme() {
    return UnaCarouselTheme(
      spacing: scaled(style.gapMd),
      // An icon button's size, so on a phone the arrows are touch targets.
      arrowSize: scaled(style.iconButtonSize),
      arrowIconSize: 16,
      arrowInset: scaled(style.gapSm),
      // Opaque: an arrow floats over whatever the pages show.
      arrowColor: colorScheme.popover,
      arrowHoverColor: Color.alphaBlend(colorScheme.muted, colorScheme.popover),
      arrowForegroundColor: colorScheme.popoverForeground,
      arrowBorderColor: surfaceBorderColor,
      indicatorInset: scaled(style.gapSm),
      dotSize: 6,
      activeDotExtent: 18,
      dotSpacing: 6,
      dotColor: _wash(colorScheme.foreground, .2),
      activeDotColor: colorScheme.tint,
      // Over a photograph: the page's palette says nothing about what is
      // underneath, so these are fixed.
      overlayColor: const Color(0x8A09090B),
      overlayDotColor: const Color(0x80FFFFFF),
      overlayActiveDotColor: const Color(0xFFFFFFFF),
      overlayPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    );
  }

  @override
  UnaSwitchTheme switchTheme() {
    final width = style.switchWidth;
    final height = style.switchHeight;
    // The thumb is inset by whatever is left over, so a style that specifies
    // a bigger thumb automatically gets a tighter track.
    final margin = (height - style.switchThumbSize) / 2;
    final radius = BorderRadius.all(Radius.circular(height / 2));
    return UnaSwitchTheme(
      width: width,
      height: height,
      margin: margin,
      thumbColor: colorScheme.background,
      // `not-data-selected:bg-input dark:not-data-selected:bg-input/80`;
      // the filled styles use their control wash instead.
      uncheckedTrackColor: style.controlBorderless
          ? _wash(colorScheme.input, .9)
          : _isDark
          ? _wash(colorScheme.input, .8)
          : colorScheme.input,
      checkedTrackColor: colorScheme.primary,
      padding: spacing.directional(start: 2),
      decoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: radius.add(radius / 2),
          width: 0,
        ),
        // UnaBorder.merge takes `other`'s radius and offset
        // unconditionally, so an override has to restate both or they fall
        // back to null.
        secondaryFocusedBorder: UnaBorder.all(
          borderRadius: radius
              .add(radius / 2)
              .add(
                const BorderRadius.all(Radius.circular(3)),
              ),
          width: 3,
          offset: 3,
        ),
      ),
    );
  }

  @override
  UnaCheckboxTheme checkboxTheme() {
    final checkboxRadius = BorderRadius.all(
      Radius.circular(style.checkboxRadius),
    );
    return UnaCheckboxTheme(
      size: scaled(style.checkboxSize),
      color: colorScheme.primary,
      uncheckedColor: uncheckedControlFill,
      padding: spacing.directional(start: 2),
      checkboxPadding: spacing.only(top: 0.25),
      decoration: UnaDecoration(
        shadows: style.controlShadow,
        border: UnaBorder.all(
          color: controlBorderColor,
          borderRadius: checkboxRadius,
          width: 1,
        ),
      ),
      // `data-checked:border-primary`: the outline follows the fill, so a
      // checked box has no pale halo around it.
      checkedDecoration: UnaDecoration(
        shadows: style.controlShadow,
        border: UnaBorder.all(
          color: colorScheme.primary,
          borderRadius: checkboxRadius,
          width: 1,
        ),
      ),
    );
  }

  @override
  UnaTextFieldTheme textFieldTheme() {
    return UnaTextFieldTheme(
      style: style.field.apply(effectiveTextTheme.muted),
      placeholderStyle: style.field.apply(effectiveTextTheme.muted),
      inputPadding: EdgeInsets.zero,
      decoration: UnaDecoration(
        color: fieldFillColor,
        shadows: style.controlShadow,
        border: fieldBorder,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: scaled(style.inputPaddingX),
        vertical: scaled(style.inputPaddingY),
      ),
      constraints: BoxConstraints(minHeight: scaled(style.inputHeight)),
      // The field has a fixed height, so its text sits in the middle of it.
      // The default is top-aligned, which left the text riding high once the
      // height stopped being derived from the padding.
      alignment: AlignmentDirectional.centerStart,
      placeholderAlignment: AlignmentDirectional.centerStart,
      gap: 8,
    );
  }

  @override
  UnaTextSelectionTheme textSelectionTheme() {
    return UnaTextSelectionTheme(
      // The tint, not the primary: a handle is drawn straight on the page
      // and the primary is tuned as a button fill (see `UnaColorScheme.tint`).
      handleColor: colorScheme.tint,
      // Literals, like a caret's width: a handle is a mark on the text, not
      // a control that follows the spacing step.
      handleSize: 12,
      handleStemWidth: 2,
      // A touch target wherever it shows; a menu row's height when that is
      // taller.
      toolbarHeight: math.max(menuItemHeight, 40),
      toolbarDecoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: popoverRadius,
          color: menuSurfaceBorderColor,
          width: 1,
        ),
      ),
      toolbarItemPadding: EdgeInsets.symmetric(
        horizontal: scaled(style.itemPaddingX) + scaled(style.menuPadding),
      ),
      toolbarTextStyle: style.body
          .apply(effectiveTextTheme.muted)
          .copyWith(color: menuScheme.popoverForeground),
      toolbarDividerColor: menuSurfaceBorderColor,
      // The wash a menu row takes, wherever the style has one: the toolbar
      // is a menu laid on its side.
      toolbarPressedColor: _menuHighlightWash != null
          ? menuItemHighlight
          : _wash(menuScheme.foreground, _menuIsDark ? .1 : .06),
      toolbarGap: 8,
      magnifierSize: const Size(88, 48),
      magnifierScale: 1.25,
      magnifierBorderRadius: const BorderRadius.all(Radius.circular(9999)),
      magnifierBorderColor: colorScheme.borderStrong,
      magnifierShadows: _isDark
          ? style.floatingShadowDark ?? style.floatingShadow
          : style.floatingShadow,
    );
  }

  @override
  UnaRadioTheme radioTheme() {
    // The radio itself is a circle, so its ring is fully rounded too.
    final focusRing = UnaBorder.all(
      borderRadius: const BorderRadius.all(Radius.circular(9999)),
      width: style.ringWidth,
      color: colorScheme.ring.withValues(alpha: style.ringOpacity),
      offset: style.ringWidth,
    );
    // `sera` keeps the outline form when selected — foreground border and
    // dot, no fill; every other style fills with the primary and cuts the
    // dot out of it in the primary foreground.
    final outlined = style.radioCheckedOutline;
    return UnaRadioTheme(
      size: scaled(style.radioSize),
      // The dot is `size-2`; `luma` and `rhea` grow it a step in dark mode,
      // where their filled controls would otherwise swallow it.
      circleSize: scaled(
        _isDark && style.controlBorderless && !outlined ? 10 : 8,
      ),
      color: outlined ? colorScheme.foreground : colorScheme.primaryForeground,
      padding: spacing.directional(start: 2),
      decoration: UnaDecoration(
        shape: BoxShape.circle,
        color: uncheckedControlFill,
        border: UnaBorder.all(
          color: controlBorderColor,
          width: 1,
        ),
        secondaryFocusedBorder: focusRing,
      ),
      checkedDecoration: UnaDecoration(
        shape: BoxShape.circle,
        color: outlined ? null : colorScheme.primary,
        border: UnaBorder.all(
          color: outlined
              ? colorScheme.foreground
              : style.controlBorderless
              ? const Color(0x00000000)
              : colorScheme.primary,
          width: 1,
        ),
        secondaryFocusedBorder: focusRing,
      ),
      spacing: 4,
      alignment: WrapAlignment.start,
      runAlignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.start,
      axis: Axis.vertical,
      radioPadding: spacing.only(top: 0.25),
    );
  }

  /// [color] as the icon of a toast: itself where it reads on the toast's
  /// surface, and otherwise moved towards the surface's ink until it does.
  ///
  /// A status colour is tuned as a fill — the dark palette's destructive
  /// carries white text — and a glass toast takes on whatever is behind it,
  /// so the same red that reads on a dark popover is lost on one lying over
  /// a white photograph. 3:1, WCAG's figure for a graphic, over the page,
  /// over black and over white.
  Color _toastIconColor(Color color) {
    final surface = popoverSurfaceColor;
    final fills = [
      Color.alphaBlend(surface, colorScheme.background),
      Color.alphaBlend(surface, const Color(0xff000000)),
      Color.alphaBlend(surface, const Color(0xffffffff)),
    ];
    double contrast(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
    }

    final ink = colorScheme.popoverForeground;
    for (var step = 0; step < 10; step++) {
      final candidate = Color.lerp(color, ink, step / 10)!;
      if (fills.every((fill) => contrast(candidate, fill) >= 3)) {
        return candidate;
      }
    }
    return ink;
  }

  @override
  UnaToastTheme toastTheme() {
    return UnaToastTheme(
      // A toast is a popover surface (sonner's `bg-popover
      // text-popover-foreground`), not the page's: on the page colour a
      // toast is text adrift on the page. In a style whose popovers are
      // glass, so is the toast.
      backgroundColor: popoverSurfaceColor,
      filter: popoverFilter,
      border: UnaBorder.all(color: surfaceBorderColor, width: 1),
      // Sonner's `--border-radius: var(--radius)`.
      borderRadius: _capped(radii.resolve(RadiusToken.lg)),
      // shadcn gives a toast the sheet's shadow. On a dark page that shadow
      // is all but lost, so a style with a deeper one for dark floating
      // chrome lends it here.
      shadows: _isDark
          ? style.floatingShadowDark ?? style.sheetShadow
          : style.sheetShadow,
      padding: spacing.all(4),
      gap: scaled(12),
      titleStyle: style.label
          .apply(effectiveTextTheme.muted)
          .copyWith(
            color: colorScheme.popoverForeground,
          ),
      descriptionStyle: style.body
          .apply(effectiveTextTheme.muted)
          .copyWith(
            color: colorScheme.popoverForeground.withValues(alpha: .9),
          ),
      // A status toast says what it is with its icon and a wash of its
      // colour over the surface, as sonner's `richColors` does: stronger
      // in dark, where a light wash on a dark surface is all but lost.
      iconSize: 18,
      statusTintOpacity: _isDark ? .16 : .10,
      successColor: _toastIconColor(colorScheme.success),
      warningColor: _toastIconColor(colorScheme.warning),
      destructiveColor: _toastIconColor(colorScheme.destructive),
      loadingColor: _toastIconColor(colorScheme.mutedForeground),
      duration: const Duration(seconds: 5),
    );
  }

  /// The alert box shared by both variants: `bg-card` on a plain `border` —
  /// the destructive variant recolours its *text*, not its outline — at the
  /// alert's own radius (`rounded-lg`, a step below the card's in most
  /// styles). `sera` runs a 2px accent bar down the left edge
  /// (`after:-left-px after:w-0.5`), drawn here as a thicker left side in
  /// [accent]; non-uniform side colours are safe because [UnaBoxBorder]
  /// paints them.
  UnaDecoration _alertDecoration({required Color accent}) {
    final radius = radii.resolve(style.alertRadius);
    final padding = EdgeInsets.symmetric(
      horizontal: scaled(style.alertPaddingX),
      vertical: scaled(style.alertPaddingY),
    );
    final side = UnaBorderSide(color: colorScheme.border, width: 1);
    return UnaDecoration(
      color: colorScheme.card,
      border: style.alertAccentBar
          ? UnaBorder(
              borderRadius: radius,
              padding: padding,
              top: side,
              right: side,
              bottom: side,
              left: UnaBorderSide(color: accent, width: scaled(2)),
            )
          : UnaBorder.all(
              color: colorScheme.border,
              borderRadius: radius,
              padding: padding,
              width: 1,
            ),
    );
  }

  /// The icon's inset: the column gap to the text (`has-[>svg]:gap-x-2.5`)
  /// plus the downward nudge (`*:[svg]:translate-y-0.5`) that lines the
  /// glyph up with the title's cap height.
  EdgeInsetsGeometry get _alertIconPadding => EdgeInsetsDirectional.only(
    end: scaled(style.alertIconGap),
    top: scaled(style.alertIconOffset),
  );

  @override
  UnaAlertTheme primaryAlertTheme() {
    return UnaAlertTheme(
      iconPadding: _alertIconPadding,
      decoration: _alertDecoration(accent: colorScheme.foreground),
      iconColor: colorScheme.cardForeground,
      iconSize: scaled(style.alertIconSize),
      gap: scaled(style.alertGap),
      titleStyle: style.body
          .apply(effectiveTextTheme.p)
          .copyWith(
            color: colorScheme.cardForeground,
            fontWeight: style.label.fontWeight,
          ),
      descriptionStyle: style.body
          .apply(effectiveTextTheme.muted)
          .copyWith(color: colorScheme.mutedForeground),
      // The tinted variants are this alert in another colour: an icon in
      // the scheme's status colour on an opaque wash of it over the card.
      successColor: colorScheme.success,
      successBackgroundColor: Color.alphaBlend(
        colorScheme.successMuted,
        colorScheme.card,
      ),
      warningColor: colorScheme.warning,
      warningBackgroundColor: Color.alphaBlend(
        _wash(colorScheme.warning, .1),
        colorScheme.card,
      ),
      infoColor: colorScheme.tint,
      infoBackgroundColor: Color.alphaBlend(
        _wash(colorScheme.tint, .1),
        colorScheme.card,
      ),
    );
  }

  @override
  UnaAlertTheme destructiveAlertTheme() {
    return UnaAlertTheme(
      iconPadding: _alertIconPadding,
      decoration: _alertDecoration(accent: colorScheme.destructive),
      iconColor: colorScheme.destructive,
      iconSize: scaled(style.alertIconSize),
      gap: scaled(style.alertGap),
      titleStyle: style.body
          .apply(effectiveTextTheme.p)
          .copyWith(
            color: colorScheme.destructive,
            fontWeight: style.label.fontWeight,
          ),
      // `*:data-[slot=alert-description]:text-destructive/90`.
      descriptionStyle: style.body
          .apply(effectiveTextTheme.muted)
          .copyWith(
            color: colorScheme.destructive.withValues(alpha: 0.9),
          ),
    );
  }

  @override
  UnaDialogTheme primaryDialogTheme() {
    return UnaDialogTheme(
      // No `showCloseButton`: a dialog has no close button unless it asks for
      // one. A sheet keeps its own; see [sheetTheme].
      borderRadius: dialogRadius,
      // A dialog sits on the popover surface (`bg-popover`), which in dark
      // mode is a step lighter than the page, with the same hairline ring as
      // the other floating surfaces.
      backgroundColor: colorScheme.popover,
      border: Border.all(color: dialogBorderColor),
      // A dialog scales up and leaves on the motion tokens, read by
      // `showUnaDialog`.
      constraints: const BoxConstraints(maxWidth: 512),
      // shadcn's overlay is `bg-black/10` with `backdrop-blur-xs`: the blur is
      // what separates the dialog from the page, so the tint can stay light
      // and the palette behind it stays recognisable in both modes.
      barrierColor: const Color(0x1a000000),
      barrierBlurSigma: 2,
      shadows: style.dialogShadow.isEmpty ? Shadows.lg : style.dialogShadow,
      padding: EdgeInsets.all(scaled(style.dialogPadding)),
      gap: scaled(style.dialogGap),
      titleStyle: style.title.apply(effectiveTextTheme.large),
      descriptionStyle: style.body.apply(effectiveTextTheme.muted),
      alignment: Alignment.center,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      actionsGap: 8,
    );
  }

  @override
  UnaDialogTheme alertDialogTheme() {
    return UnaDialogTheme(
      backgroundColor: colorScheme.popover,
      border: Border.all(color: dialogBorderColor),
      borderRadius: dialogRadius,
      // A dialog scales up and leaves on the motion tokens, read by
      // `showUnaDialog`.
      constraints: const BoxConstraints(maxWidth: 512),
      // shadcn's overlay is `bg-black/10` with `backdrop-blur-xs`: the blur is
      // what separates the dialog from the page, so the tint can stay light
      // and the palette behind it stays recognisable in both modes.
      barrierColor: const Color(0x1a000000),
      barrierBlurSigma: 2,
      shadows: style.dialogShadow.isEmpty ? Shadows.lg : style.dialogShadow,
      padding: EdgeInsets.all(scaled(style.dialogPadding)),
      gap: scaled(style.dialogGap),
      titleStyle: style.title.apply(effectiveTextTheme.large),
      descriptionStyle: style.body.apply(effectiveTextTheme.muted),
      alignment: Alignment.center,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
    );
  }

  @override
  UnaSliderTheme sliderTheme() {
    return UnaSliderTheme(
      mouseCursor: SystemMouseCursors.click,
      disabledMouseCursor: SystemMouseCursors.forbidden,
      min: 0,
      max: 1,
      // The thumb is `bg-white` in both modes, outlined with the primary;
      // `sera` fills it with the primary instead.
      thumbColor: style.sliderThumbFilled
          ? colorScheme.primary
          : const Color(0xffffffff),
      thumbBorderColor: style.sliderThumbFilled
          ? const Color(0x00000000)
          : colorScheme.primary,
      disabledThumbColor: style.sliderThumbFilled
          ? _wash(colorScheme.primary, .5)
          : const Color(0xffffffff),
      disabledThumbBorderColor: style.sliderThumbFilled
          ? const Color(0x00000000)
          : _wash(colorScheme.primary, .5),
      activeTrackColor: colorScheme.primary,
      // `bg-muted`, not the secondary: an accent theme tints the secondary
      // pair, and the track must stay neutral.
      inactiveTrackColor: _fill(style.sliderTrackFill, colorScheme),
      disabledActiveTrackColor: _wash(colorScheme.primary, .5),
      disabledInactiveTrackColor: _wash(
        _fill(style.sliderTrackFill, colorScheme) ?? colorScheme.muted,
        .5,
      ),
      trackHeight: scaled(style.sliderTrackHeight),
      thumbRadius: scaled(style.sliderThumbSize) / 2,
    );
  }

  @override
  UnaSheetTheme sheetTheme() {
    return UnaSheetTheme(
      // shadcn's sheet and drawer are `bg-background` with a `border`
      // hairline, not the popover surface a dialog sits on.
      backgroundColor: colorScheme.background,
      border: Border.all(color: colorScheme.border),
      // The open edge of a sheet from the top or bottom (the drawer's
      // `rounded-t-*`); a sheet from a side stays square.
      borderRadius: dialogRadius,
      shadows: _isDark
          ? style.floatingShadowDark ?? style.sheetShadow
          : style.sheetShadow,
      // Laid out like a dialog.
      padding: EdgeInsets.all(scaled(style.dialogPadding)),
      gap: scaled(style.dialogGap),
      actionsGap: 8,
      titleStyle: style.title.apply(effectiveTextTheme.large),
      descriptionStyle: style.body.apply(effectiveTextTheme.muted),
      // Like a dialog, a sheet has no close button by default: a tap
      // outside, a drag or the back gesture dismisses it.
      dragHandleColor: _wash(colorScheme.foreground, .2),
      dragHandleWidth: 36,
      dragHandleHeight: 4,
    );
  }

  @override
  UnaActionSheetTheme actionSheetTheme() {
    final label = style.body
        .apply(effectiveTextTheme.p)
        .copyWith(color: colorScheme.foreground);
    return UnaActionSheetTheme(
      padding: EdgeInsets.all(scaled(8)),
      // A row is a touch target first: a control's height and a little
      // air, never under 44.
      rowHeight: math.max(scaled(style.buttonHeight) + scaled(8), 44),
      rowPadding: EdgeInsets.symmetric(
        horizontal: scaled(style.listTilePaddingX),
        vertical: scaled(8),
      ),
      rowBorderRadius: itemRadius,
      gap: scaled(style.listTileGap),
      iconSize: scaled(20),
      labelStyle: label,
      // The default action, and Cancel, stand out by weight.
      defaultLabelStyle: label.copyWith(fontWeight: FontWeight.w600),
      titleStyle: style.label
          .apply(effectiveTextTheme.small)
          .copyWith(color: colorScheme.foreground),
      messageStyle: style.body
          .apply(effectiveTextTheme.muted)
          .copyWith(color: colorScheme.mutedForeground),
      headerPadding: EdgeInsets.fromLTRB(
        scaled(16),
        scaled(8),
        scaled(16),
        scaled(12),
      ),
      foregroundColor: colorScheme.foreground,
      destructiveColor: colorScheme.destructive,
      // As a ghost button's hover: `bg-muted`.
      highlightColor: colorScheme.muted,
      dividerColor: colorScheme.border,
      cancelColor: colorScheme.secondary,
      cancelGap: scaled(8),
      dialogConstraints: const BoxConstraints(maxWidth: 320),
    );
  }

  @override
  UnaProgressBarTheme progressBarTheme() {
    return UnaProgressBarTheme(
      height: scaled(style.progressHeight),
      color: style.progressTinted ? colorScheme.tint : colorScheme.primary,
      // `bg-muted`, not the secondary, for the same reason as the slider —
      // unless the style says otherwise.
      trackColor:
          _fill(style.progressTrackFill, colorScheme) ?? colorScheme.muted,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
    );
  }

  @override
  UnaRefreshIndicatorTheme refreshIndicatorTheme() {
    return UnaRefreshIndicatorTheme(
      size: scaled(40),
      strokeWidth: 2.5,
      color: colorScheme.tint,
      // The popover's colour, opaque: a circle this small that travels with
      // a finger is not worth a backdrop filter per frame.
      backgroundColor: colorScheme.popover,
      borderColor: surfaceBorderColor,
      triggerDistance: 80,
      displacement: scaled(style.gapMd),
    );
  }

  @override
  UnaAccordionTheme accordionTheme() {
    // An item opens on the motion tokens' surface spring.
    return UnaAccordionTheme(
      icon: const PhosphorIcon(PhosphorIconsRegular.caretDown),
      padding: spacing.symmetric(vertical: 4),
      underlineTitleOnHover: true,
      maintainState: false,
      titleStyle: style.label
          .apply(effectiveTextTheme.list)
          .copyWith(
            fontWeight: FontWeight.w500,
          ),
    );
  }

  @override
  UnaTableTheme tableTheme() {
    return UnaTableTheme(
      diagonalDragBehavior: DiagonalDragBehavior.none,
      dragStartBehavior: DragStartBehavior.start,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
      cellAlignment: Alignment.centerLeft,
      cellHeight: 48,
      // Horizontal only: shadcn's `p-2` sits on a cell that grows with its
      // content, while UnaTable rows have a fixed height, so vertical
      // padding there just squeezes the content out.
      cellPadding: EdgeInsets.symmetric(
        horizontal: scaled(style.tableCellPadding),
      ),
      cellStyle: style.body.apply(effectiveTextTheme.muted),
      cellHeaderStyle: _tableHeaderStyle,
      cellFooterStyle: _tableHeaderStyle,
      // `hover:bg-muted/50`: a wash *of* the muted colour, which in a
      // scheme like blue is itself only a few percent of the foreground.
      rowHoverColor: _wash(colorScheme.muted, style.tableHoverOpacity),
      // `data-[state=selected]:bg-muted`, or one clear step past the hover
      // in the scheme's tint: 8% of it on a light surface, 14% on a dark
      // one, where a wash has to be heavier to show.
      rowSelectedColor: style.tableSelectionTinted
          ? _wash(colorScheme.tint, _isDark ? .14 : .08)
          : colorScheme.muted,
      // The footer is `bg-muted/50` and takes the row's hover on top.
      footerColor: _wash(colorScheme.muted, .5),
      footerHoverColor: colorScheme.muted.withValues(
        alpha: math.min(
          1,
          colorScheme.muted.a * (.5 + style.tableHoverOpacity),
        ),
      ),
    );
  }

  @override
  UnaResizableTheme resizableTheme() {
    return UnaResizableTheme(
      showHandle: false,
      dividerThickness: 1,
      dividerSize: 8,
      dividerColor: colorScheme.border,
      resetOnDoubleTap: true,
      handleDecoration: UnaDecoration(
        color: colorScheme.border,
        border: UnaBorder.all(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          width: 0,
        ),
        disableSecondaryBorder: true,
      ),
      handleSize: 10,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      verticalDirection: VerticalDirection.down,
    );
  }

  @override
  UnaTabsTheme tabsTheme() {
    final listRadius = radii.resolve(style.tabsListRadius);
    // Concentric corners: the tab's radius is the list's less the padding
    // between them, so the two curves share a centre.
    Radius inset(Radius r) {
      final x = r.x - style.tabsListPadding;
      final y = r.y - style.tabsListPadding;
      return Radius.elliptical(x < 0 ? 0 : x, y < 0 ? 0 : y);
    }

    final tabRadius = style.concentricTabs
        ? BorderRadius.only(
            topLeft: inset(listRadius.topLeft),
            topRight: inset(listRadius.topRight),
            bottomLeft: inset(listRadius.bottomLeft),
            bottomRight: inset(listRadius.bottomRight),
          )
        : radii.resolve(style.tabRadius);
    final tabHeight = style.tabHeight;
    final verticalPadding = tabHeight == null
        ? scaled(style.tabPaddingY)
        : ((scaled(tabHeight) - _lineHeightOf(style.label)) / 2).clamp(
            0.0,
            double.infinity,
          );
    // shadcn's selected tab is `bg-background` on a `bg-muted` strip. There
    // the page is white, as a card is; in una's schemes the page is a grey
    // a step under the cards, nearly the strip's own colour, and the
    // selected tab vanished into it. So the page colour stands for the
    // surface a card has in light, and in dark (where shadcn lifts it with
    // `bg-input/30`) for a wash a step above the strip.
    final selectedFill = style.tabSelectedFill == UnaSurfaceFill.background
        ? (_isDark
              ? Color.alphaBlend(
                  _wash(colorScheme.input, 1.3),
                  colorScheme.card,
                )
              : colorScheme.card)
        : _fill(style.tabSelectedFill, colorScheme) ?? colorScheme.background;
    return UnaTabsTheme(
      dragStartBehavior: DragStartBehavior.start,
      padding: EdgeInsets.all(style.tabsListPadding),
      // The strip is `bg-muted rounded-lg p-[3px]`; each tab sits one radius
      // step inside it (`rounded-md`).
      decoration: UnaDecoration(
        color: _fill(style.tabsListFill, colorScheme) ?? colorScheme.muted,
        border: UnaBorder.all(
          borderRadius: listRadius,
          width: 0,
          color: colorScheme.ring,
        ),
      ),
      tabDecoration: UnaDecoration(
        border: UnaBorder.all(borderRadius: tabRadius, width: 0),
      ),
      gap: 8,
      tabsGap: scaled(style.tabsGap),
      tabHeight: tabHeight == null ? null : scaled(tabHeight),
      expandContent: false,
      tabBackgroundColor: const Color(0x00000000),
      tabSelectedBackgroundColor: selectedFill,
      tabHoverBackgroundColor: const Color(0x00000000),
      tabSelectedHoverBackgroundColor: selectedFill,
      tabPadding: EdgeInsets.symmetric(
        horizontal: scaled(style.tabPaddingX),
        vertical: verticalPadding,
      ),
      tabTextStyle: style.label.apply(effectiveTextTheme.small),
      tabForegroundColor: style.tabUnselectedMuted
          ? colorScheme.mutedForeground
          : colorScheme.foreground,
      tabHoverForegroundColor: colorScheme.foreground,
      tabSelectedForegroundColor: colorScheme.foreground,
      // `data-active:shadow-sm`; most styles drop it.
      tabSelectedShadows: style.tabSelectedShadow,
    );
  }

  @override
  UnaTextTheme textTheme() {
    // shadcn's typography examples are a fixed prose scale — they do not
    // change with the style preset. Style roles reach components through their
    // own theme slots (`style.label.apply(...)` on buttons, menus, and so on),
    // not by rewriting these entries.
    final t = effectiveTextTheme;
    final display = style.display;
    final headline = style.headline;
    final subtitle = style.subtitle;
    final small = style.small;
    // `muted` is a colour as much as a size: shadcn's is
    // `text-sm text-muted-foreground`. Components build on the raw
    // `effectiveTextTheme`, so this only reaches
    // `UnaTheme.of(context).textTheme`. The scheme's colour is a default: a
    // text theme that states its own muted colour keeps it.
    final muted = (small?.apply(t.muted) ?? t.muted).fallback(
      color: colorScheme.mutedForeground,
    );
    // Fine print is the caption role's size, line height and tracking in
    // the muted colour, at the text theme's own (regular) weight: the role's
    // medium weight is for badges and navigation labels, and metadata set
    // in it stops receding.
    final captionRole = style.caption;
    final caption = TextRole(
      fontSize: captionRole.fontSize,
      letterSpacing: captionRole.letterSpacing,
      height: captionRole.height,
    ).apply(t.caption).fallback(color: colorScheme.mutedForeground);
    if (display == null &&
        headline == null &&
        subtitle == null &&
        small == null) {
      return t.copyWith(muted: muted, caption: caption);
    }
    // A style that names these roles owns the whole scale, so its body role
    // sets the paragraph size too — that is what moves running text from 14
    // to 15 on a phone.
    return t.copyWith(
      h1: display?.apply(t.h1),
      h3: headline?.apply(t.h3),
      h4: style.title.apply(t.h4),
      p: style.body.apply(t.p),
      list: style.body.apply(t.list),
      large: subtitle?.apply(t.large),
      small: small?.apply(t.small),
      muted: muted,
      caption: caption,
    );
  }

  /// The bar opacity for this scheme's brightness.
  double get _barOpacity =>
      _isDark ? style.barOpacityDark ?? style.barOpacity : style.barOpacity;

  double get _glassOpacity => _isDark
      ? style.glassOpacityDark ?? style.glassOpacity
      : style.glassOpacity;

  @override
  UnaGlassTheme glassTheme() {
    return UnaGlassTheme(
      blur: style.glassBlur,
      saturation: style.glassSaturation,
      color: colorScheme.card,
      opacity: _glassOpacity,
      strongOpacity: style.glassStrongOpacity,
      borderColor: colorScheme.border,
      borderWidth: 1,
      borderRadius: cardRadius,
    );
  }

  @override
  UnaAppBarTheme appBarTheme() {
    final opacity = _barOpacity;
    return UnaAppBarTheme(
      height: scaled(style.appBarHeight),
      backgroundColor: _wash(colorScheme.bar, opacity),
      foregroundColor: colorScheme.foreground,
      borderColor: colorScheme.border,
      blur: opacity < 1 ? style.glassBlur : 0,
      saturation: opacity < 1 ? style.glassSaturation : 1,
      padding: EdgeInsets.symmetric(horizontal: scaled(style.pagePaddingX)),
      // The bar's *content* is as wide as the page's padding box: a logo
      // sits one page margin outside the first card, and a 280-point
      // search field only fits at that width. The
      // cap applies outside the bar's own padding, hence the addition.
      maxWidth: style.pageMaxWidth + 2 * scaled(style.pagePaddingX),
      gap: scaled(style.gapXl),
      titleStyle: style.title.apply(effectiveTextTheme.large),
      centerTitle: false,
      surfaceBehavior: UnaAppBarSurfaceBehavior.always,
      // The headline of the app type scale; a style without one keeps the
      // prose scale's third heading. `display` is too big for a bar.
      largeTitleStyle:
          (style.headline?.apply(effectiveTextTheme.h3) ??
                  effectiveTextTheme.h3)
              .copyWith(color: colorScheme.foreground),
    );
  }

  @override
  UnaFloatingActionButtonTheme floatingActionButtonTheme() {
    // As round as the action in the floating bottom bar; a square style
    // keeps its corners.
    final square = cardRadius == BorderRadius.zero;
    return UnaFloatingActionButtonTheme(
      size: scaled(style.fabSize),
      sizeSm: scaled(style.fabSizeSm),
      sizeLg: scaled(style.fabSizeLg),
      iconSize: scaled(style.navigationIconSize),
      iconSizeSm: scaled(style.navigationIconSize - 4),
      iconSizeLg: scaled(style.navigationIconSize + 4),
      padding: scaled(style.gapLg + style.gapXs),
      gap: scaled(style.gapSm),
      borderRadius: square ? BorderRadius.zero : radii.full,
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.primaryForeground,
      // Over the card: a scheme's secondary may be a translucent wash, and
      // a floating button is not something to read the page through.
      secondaryBackgroundColor: Color.alphaBlend(
        colorScheme.secondary,
        colorScheme.card.withValues(alpha: 1),
      ),
      secondaryForegroundColor: colorScheme.secondaryForeground,
      glassForegroundColor: colorScheme.foreground,
      shadows: _isDark
          ? style.floatingShadowDark ?? style.floatingShadow
          : style.floatingShadow,
      labelStyle: style.label.apply(effectiveTextTheme.small),
    );
  }

  @override
  UnaNavigationBarTheme navigationBarTheme() {
    return UnaNavigationBarTheme(
      itemWidth: scaled(style.navigationItemWidth),
      iconSize: scaled(style.navigationIconSize),
      gap: scaled(4),
      labelStyle: style.caption
          .apply(effectiveTextTheme.small)
          .copyWith(height: 1),
      foregroundColor: colorScheme.mutedForeground,
      selectedIconColor: colorScheme.tint,
      selectedLabelColor: colorScheme.foreground,
      hoverColor: colorScheme.foreground,
      indicatorColor: colorScheme.tint,
      indicatorHeight: style.navigationIndicatorHeight,
      indicatorInset: scaled(12),
    );
  }

  @override
  UnaNavigationMenuTheme navigationMenuTheme() {
    // A highlight in the panel is a menu row's: a wash of the foreground
    // where the style's floating surfaces are glass, and otherwise the
    // `bg-muted` the reference's newer styles hover with. It is worked out
    // in the page's palette, not the menus': the panel is a popover.
    final wash = _isDark
        ? style.menuHighlightOpacityDark ?? style.menuHighlightOpacity
        : style.menuHighlightOpacity;
    final hover = wash != null
        ? _wash(colorScheme.popoverForeground, wash)
        : colorScheme.muted;
    return UnaNavigationMenuTheme(
      // `gap-1` between entries, `mt-1.5` under the row, `p-2` in the
      // panel and around a link.
      gap: scaled(4),
      // `data-[state=open]:bg-muted/50`, or the wash on the bar.
      selectedColor: wash != null
          ? _wash(colorScheme.foreground, wash)
          : _wash(colorScheme.muted, _isDark ? .5 : 1),
      panelOffset: scaled(6),
      panelPadding: EdgeInsets.all(scaled(8)),
      panelMargin: scaled(8),
      linkPadding: EdgeInsets.all(scaled(8)),
      linkBorderRadius: itemRadius,
      linkGap: scaled(4),
      linkHoverColor: hover,
      linkSelectedColor: _wash(hover, .5),
      linkTitleStyle: effectiveTextTheme.small.copyWith(
        color: colorScheme.popoverForeground,
      ),
      linkDescriptionStyle: effectiveTextTheme.muted.copyWith(
        color: colorScheme.mutedForeground,
      ),
      sheetLabelStyle: style.overline
          .apply(effectiveTextTheme.muted)
          .copyWith(color: colorScheme.mutedForeground),
      openDelay: const Duration(milliseconds: 120),
      closeDelay: const Duration(milliseconds: 180),
    );
  }

  @override
  UnaNavigationRailTheme navigationRailTheme() {
    // The top bar's destinations, turned on their side: the same icon,
    // label and line, on the same bar surface.
    final opacity = _barOpacity;
    return UnaNavigationRailTheme(
      width: scaled(72),
      extendedWidth: scaled(220),
      itemHeight: scaled(style.appBarHeight),
      extendedItemHeight: math.max(scaled(44), scaled(style.buttonHeight)),
      iconSize: scaled(style.navigationIconSize),
      gap: scaled(4),
      padding: scaled(style.gapSm),
      labelStyle: style.caption
          .apply(effectiveTextTheme.small)
          .copyWith(height: 1),
      extendedLabelStyle: style.body.apply(effectiveTextTheme.small),
      foregroundColor: colorScheme.mutedForeground,
      selectedIconColor: colorScheme.tint,
      selectedLabelColor: colorScheme.foreground,
      hoverColor: colorScheme.foreground,
      indicatorColor: colorScheme.tint,
      indicatorWidth: style.navigationIndicatorHeight,
      indicatorInset: scaled(12),
      backgroundColor: _wash(colorScheme.bar, opacity),
      borderColor: colorScheme.border,
      // Translucent, as the bars are, but not frosted: the rail lies beside
      // the page, on its flat fill, where a backdrop filter would cost a
      // layer every frame and show nothing. Cards are left unblurred for
      // the same reason. A theme that puts content under it opts in.
      blur: 0,
      saturation: 1,
      actionSize: math.max(scaled(44), scaled(style.buttonHeight)),
      actionBackgroundColor: colorScheme.primary,
      actionForegroundColor: colorScheme.primaryForeground,
    );
  }

  @override
  UnaBottomNavigationBarTheme bottomNavigationBarTheme() {
    // The bars' opacity, or thinner where the style asks for it — never
    // thicker, and solid when the bars are: `barOpacity` stays the one
    // switch between glass bars and solid ones.
    final barOpacity = _barOpacity;
    final ownOpacity = _isDark
        ? style.bottomNavigationOpacityDark ?? style.bottomNavigationOpacity
        : style.bottomNavigationOpacity;
    final opacity = barOpacity >= 1 || ownOpacity == null
        ? barOpacity
        : math.min(barOpacity, ownOpacity);
    // On a dark scheme the bar and the page are a shade apart and a shadow
    // does not show between them, so a style can lift the bar's fill
    // toward the foreground, outline it in a brighter hairline and light
    // the hairline's top edge.
    final lift = _isDark
        ? style.bottomNavigationLiftDark ?? style.bottomNavigationLift
        : style.bottomNavigationLift;
    final borderOpacity = _isDark
        ? style.bottomNavigationBorderOpacityDark ??
              style.bottomNavigationBorderOpacity
        : style.bottomNavigationBorderOpacity;
    final rimOpacity = _isDark
        ? style.bottomNavigationRimOpacityDark ??
              style.bottomNavigationRimOpacity
        : style.bottomNavigationRimOpacity;
    final fill = lift > 0
        ? Color.alphaBlend(_wash(colorScheme.foreground, lift), colorScheme.bar)
        : colorScheme.bar;
    return UnaBottomNavigationBarTheme(
      floating: style.bottomNavigationFloating,
      itemWidth: scaled(style.bottomNavigationItemWidth),
      itemHeight: scaled(style.bottomNavigationItemHeight),
      iconSize: scaled(style.bottomNavigationIconSize),
      actionIconSize: scaled(22),
      padding: EdgeInsets.all(scaled(style.bottomNavigationPadding)),
      margin: EdgeInsets.only(bottom: scaled(22)),
      gap: scaled(4),
      borderRadius: radii.full,
      backgroundColor: _wash(fill, opacity),
      borderColor: borderOpacity == null
          ? colorScheme.border
          : _wash(colorScheme.foreground, borderOpacity),
      rimColor: rimOpacity == null
          ? null
          : _wash(colorScheme.foreground, rimOpacity),
      shadows: _isDark
          ? style.floatingShadowDark ?? style.floatingShadow
          : style.floatingShadow,
      blur: opacity < 1 ? style.glassBlur : 0,
      saturation: opacity < 1 ? style.glassSaturation : 1,
      foregroundColor: colorScheme.foregroundSubtle,
      selectedForegroundColor: colorScheme.tint,
      selectedBackgroundColor: colorScheme.accent,
      actionBackgroundColor: colorScheme.primary,
      actionForegroundColor: colorScheme.primaryForeground,
      showLabels: false,
      labelStyle: style.caption
          .apply(effectiveTextTheme.small)
          .copyWith(height: 1),
    );
  }

  @override
  UnaChipTheme chipTheme() {
    return UnaChipTheme(
      height: scaled(style.chipHeight),
      padding: EdgeInsets.symmetric(horizontal: scaled(style.chipPaddingX)),
      gap: scaled(style.chipGap),
      iconSize: scaled(style.chipIconSize),
      borderRadius: radii.resolve(style.chipRadius),
      borderWidth: 1,
      textStyle: (style.small ?? style.body)
          .apply(effectiveTextTheme.small)
          .copyWith(fontWeight: FontWeight.w500, height: 1),
      backgroundColor: _fill(UnaSurfaceFill.glass, colorScheme),
      hoverBackgroundColor: colorScheme.muted,
      foregroundColor: colorScheme.foregroundSubtle,
      borderColor: colorScheme.border,
      selectedBackgroundColor: colorScheme.accent,
      selectedForegroundColor: colorScheme.accentForeground,
      selectedBorderColor: colorScheme.accentBorder,
      showCheckmark: false,
      groupSpacing: scaled(style.gapSm),
      groupRunSpacing: scaled(style.gapSm),
      groupFade: 24,
    );
  }

  @override
  UnaListSectionTheme listSectionTheme() {
    final tileX = scaled(style.cardPadding);
    return UnaListSectionTheme(
      margin: EdgeInsets.zero,
      // The card's own fill and corners: null here, so a `UnaCardTheme`
      // override reaches the sections too.
      headerStyle: style.overline
          .apply(effectiveTextTheme.muted)
          .copyWith(color: colorScheme.mutedForeground),
      // No footer style: the footer is the text theme's caption, which the
      // style's roles have been applied to.
      headerPadding: EdgeInsetsDirectional.only(
        start: tileX,
        end: tileX,
        bottom: scaled(style.gapSm),
      ),
      footerPadding: EdgeInsetsDirectional.only(
        start: tileX,
        end: tileX,
        top: scaled(style.gapSm),
      ),
      // Rows line up with a card's content: the card padding at the sides.
      tilePadding: EdgeInsets.symmetric(
        horizontal: tileX,
        vertical: scaled(style.listTilePaddingY),
      ),
      // As tall as a button, which is a touch target on a phone.
      minTileHeight: scaled(style.buttonHeight),
      dividerColor: colorScheme.border,
      dividerThickness: 1,
      pressedColor: colorScheme.muted,
    );
  }

  @override
  UnaListTileTheme listTileTheme() {
    return UnaListTileTheme(
      padding: EdgeInsets.symmetric(
        horizontal: scaled(style.listTilePaddingX),
        vertical: scaled(style.listTilePaddingY),
      ),
      gap: scaled(style.listTileGap),
      titleGap: 0,
      borderRadius: radii.lg,
      titleStyle: (style.subtitle ?? style.label).apply(
        effectiveTextTheme.large,
      ),
      subtitleStyle: (style.small ?? style.body).apply(
        effectiveTextTheme.muted,
      ),
      hoverColor: colorScheme.muted,
      selectedColor: colorScheme.accent,
      valueStyle: (style.small ?? style.body).apply(effectiveTextTheme.muted),
      chevronColor: _wash(colorScheme.mutedForeground, .7),
      chevronSize: 16,
      destructiveColor: colorScheme.destructive,
    );
  }

  @override
  UnaChatBubbleTheme chatBubbleTheme() {
    return UnaChatBubbleTheme(
      radius: style.chatBubbleRadius,
      tailRadius: style.chatBubbleTailRadius,
      padding: EdgeInsets.symmetric(
        horizontal: scaled(style.chatBubblePaddingX),
        vertical: scaled(style.chatBubblePaddingY),
      ),
      textStyle: effectiveTextTheme.p.copyWith(fontSize: 15, height: 22 / 15),
      // A received message is a soft accent wash in the light, where the
      // accent is a pale solid; a dark accent is a saturated wash, so the
      // neutral fill reads better there.
      incomingColor: _isDark
          ? _wash(colorScheme.secondary, .8)
          : colorScheme.accent,
      incomingForegroundColor: colorScheme.foreground,
      outgoingColor: colorScheme.tint,
      outgoingForegroundColor: colorScheme.tintForeground,
      maxWidthFactor: .78,
    );
  }

  @override
  UnaChatListTheme chatListTheme() {
    return UnaChatListTheme(
      padding: EdgeInsets.all(scaled(style.gapMd)),
      spacing: scaled(style.gapSm + style.gapXs),
      groupSpacing: scaled(style.gapXs),
      // About two lines of text: a glance up does not let go of the end.
      followDistance: 48,
      maxStaggerSteps: 3,
      jumpToLatestMargin: scaled(style.gapSm),
    );
  }

  @override
  UnaSwipeActionsTheme swipeActionsTheme() {
    return UnaSwipeActionsTheme(
      // The row's edge over the actions, as a sheet of paper over another:
      // a soft falloff a few points wide, just enough to read as depth. A
      // dark page needs more of it to show at all.
      edgeShadowColor: _isDark
          ? const Color(0x52000000)
          : const Color(0x1f000000),
      edgeShadowWidth: scaled(10),
    );
  }

  @override
  UnaMarkdownTheme markdownTheme() {
    return UnaMarkdownTheme(
      codeBlockPadding: EdgeInsets.symmetric(
        horizontal: scaled(style.gapMd),
        vertical: scaled(style.gapSm + style.gapXs),
      ),
      blockSpacing: scaled(style.gapSm + style.gapXs),
      listIndent: scaled(style.gapXl),
      showCodeCopyButton: true,
    );
  }

  @override
  UnaStreamingTextTheme streamingTextTheme() {
    return const UnaStreamingTextTheme(
      revealRate: 90,
      catchUpDuration: Duration(milliseconds: 280),
      showCaret: true,
      caretWidth: 2,
      caretGap: 2,
      caretPulse: Duration(milliseconds: 1200),
    );
  }

  @override
  UnaIndicatorBadgeTheme indicatorBadgeTheme() {
    return UnaIndicatorBadgeTheme(
      size: 18,
      dotSize: 10,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      backgroundColor: colorScheme.destructive,
      foregroundColor: colorScheme.destructiveForeground,
      textStyle: effectiveTextTheme.small.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 18 / 11,
        letterSpacing: 0,
      ),
      ringColor: colorScheme.card,
      ringWidth: 2,
    );
  }

  @override
  UnaIconTileTheme iconTileTheme() {
    return UnaIconTileTheme(
      size: scaled(40),
      iconSize: scaled(22),
      borderRadius: style.cardRadius == RadiusToken.none
          ? BorderRadius.zero
          : radii.lg,
      backgroundColor: colorScheme.accent,
      foregroundColor: colorScheme.tint,
    );
  }

  @override
  PhosphorIconTheme phosphorIconTheme() {
    // The reference size is a size on the screen, chosen for the width of a
    // line in logical pixels: like a hairline, it does not follow the
    // spacing step.
    return PhosphorIconTheme(
      referenceSize: style.iconOpticalSize,
      strength: style.iconOpticalStrength,
    );
  }

  @override
  UnaTimelineTheme timelineTheme() {
    return UnaTimelineTheme(
      lineColor: colorScheme.borderStrong,
      lineWidth: 2,
      gap: scaled(14),
      spacing: scaled(20),
      lineGap: scaled(style.timelineLineGap),
    );
  }

  @override
  UnaChartTheme chartTheme() {
    // A bar's end follows the style's rows, capped so a thin bar in a round
    // style is still a bar and not a pill; a square style stays square.
    final barRadius = math.min(
      itemRadius.topLeft.x,
      radii.md.topLeft.x,
    );
    // The tooltip is a small popover: the popover's surface (glass where
    // the style's popovers are), at a radius no rounder than `rounded-lg`.
    final tooltipRadius = BorderRadius.all(
      Radius.circular(
        math.min(popoverRadius.topLeft.x, radii.lg.topLeft.x),
      ),
    );
    final captionRole = style.caption;
    // The caption role's size and tracking at the text theme's own weight,
    // in the muted colour (`UnaTextTheme.caption`), with figures that line up.
    final caption = TextRole(
      fontSize: captionRole.fontSize,
      letterSpacing: captionRole.letterSpacing,
      height: captionRole.height,
    ).apply(effectiveTextTheme.caption);
    const figures = [FontFeature.tabularFigures()];
    return UnaChartTheme(
      gridColor: colorScheme.border,
      gridWidth: 1,
      axisTextStyle: caption.copyWith(
        color: colorScheme.mutedForeground,
        fontFeatures: figures,
      ),
      axisGap: scaled(8),
      tickCount: 5,
      cursorColor: colorScheme.borderStrong,
      cursorWidth: 1,
      highlightColor: colorScheme.muted,
      lineWidth: 2,
      dotRadius: 3,
      activeDotRadius: 4.5,
      dotBorderColor: colorScheme.card,
      areaOpacity: _isDark ? .4 : .3,
      barRadius: barRadius,
      barGap: scaled(4),
      categoryGap: .2,
      maxBarThickness: scaled(48),
      segmentGap: 2,
      segmentRadius: math.min(barRadius, 6),
      holeRatio: .6,
      activeSegmentGrowth: scaled(6),
      tooltipDecoration: UnaDecoration(
        color: popoverSurfaceColor,
        shadows: style.popoverShadow,
        border: UnaBorder.all(
          borderRadius: tooltipRadius,
          color: surfaceBorderColor,
          width: 1,
        ),
      ),
      // `px-2.5 py-1.5`, shadcn's chart tooltip.
      tooltipPadding: spacing.symmetric(horizontal: 2.5, vertical: 1.5),
      tooltipLabelStyle: caption.copyWith(
        color: colorScheme.popoverForeground,
        fontWeight: FontWeight.w500,
      ),
      tooltipTextStyle: caption.copyWith(
        color: colorScheme.mutedForeground,
      ),
      tooltipValueStyle: caption.copyWith(
        color: colorScheme.popoverForeground,
        fontWeight: FontWeight.w500,
        fontFeatures: figures,
      ),
      tooltipOffset: scaled(12),
      legendTextStyle: caption.copyWith(color: colorScheme.mutedForeground),
      legendSwatchSize: scaled(10),
      legendSpacing: scaled(16),
      height: scaled(240),
      sparklineLineWidth: 1.5,
      sparklineSize: Size(scaled(96), scaled(32)),
    );
  }

  @override
  UnaBoardTheme boardTheme() {
    final mobile = formFactor == FormFactor.mobile;
    // The column wraps its items concentrically: its radius is theirs plus
    // the padding between the two. A square style stays square.
    final inset = scaled(8);
    final square = cardRadius == BorderRadius.zero;
    final itemRadius = square ? BorderRadius.zero : radii.xl;
    final columnRadius = square
        ? BorderRadius.zero
        : itemRadius + BorderRadius.circular(inset);
    final destructive = colorScheme.destructive;
    return UnaBoardTheme(
      columnWidth: scaled(mobile ? 360 : 288),
      columnMinWidth: scaled(240),
      columnMaxWidth: scaled(400),
      columnViewportFraction: mobile ? .86 : null,
      columnGap: scaled(mobile ? style.gapMd : style.gapLg),
      itemGap: scaled(style.gapSm),
      padding: EdgeInsets.zero,
      columnPadding: EdgeInsets.fromLTRB(inset, scaled(2), inset, inset),
      headerPadding: EdgeInsetsDirectional.fromSTEB(
        scaled(16),
        scaled(12),
        scaled(8),
        scaled(8),
      ),
      footerPadding: EdgeInsets.fromLTRB(inset, 0, inset, inset),
      columnBorderRadius: columnRadius,
      // A soft well for the cards to sit in: a wash of the foreground, so
      // it reads on the page and on a card alike, in both brightnesses.
      columnColor: _wash(colorScheme.foreground, _isDark ? .06 : .04),
      columnBorderColor: _wash(colorScheme.foreground, _isDark ? .06 : .03),
      targetColumnColor: Color.alphaBlend(
        colorScheme.tint.withValues(alpha: _isDark ? .1 : .06),
        _wash(colorScheme.foreground, _isDark ? .06 : .04),
      ),
      targetColumnBorderColor: colorScheme.tint.withValues(alpha: .35),
      refusedColumnColor: destructive.withValues(alpha: _isDark ? .12 : .06),
      refusedColumnBorderColor: destructive.withValues(alpha: .45),
      headerTextStyle: style.label
          .apply(effectiveTextTheme.small)
          .copyWith(color: colorScheme.foreground),
      countTextStyle: effectiveTextTheme.small.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      countColor: _wash(colorScheme.foreground, _isDark ? .1 : .07),
      countForegroundColor: colorScheme.mutedForeground,
      fullCountColor: destructive.withValues(alpha: _isDark ? .22 : .12),
      fullCountForegroundColor: destructive,
      itemColor: colorScheme.card.withValues(alpha: 1),
      itemPadding: EdgeInsets.all(scaled(12)),
      itemBorderRadius: itemRadius,
      itemShadows: _isDark ? Shadows.none : Shadows.xs,
      placeholderColor: colorScheme.tint.withValues(alpha: _isDark ? .14 : .08),
      placeholderBorderColor: colorScheme.tint.withValues(alpha: .4),
      emptyHeight: scaled(72),
      dragScale: 1.03,
      landScale: .98,
      // Under four degrees at a brisk sideways drag: a card in the hand,
      // not a card that has come loose.
      dragTilt: .065,
      dragShadows: style.floatingShadow,
      highlightColor: colorScheme.tint,
      highlightDuration: style.motion.slow * 1.5,
      autoScrollExtent: scaled(mobile ? 48 : 64),
      autoScrollSpeed: 900,
      snap: mobile,
    );
  }

  @override
  LayoutTheme layoutTheme() {
    return LayoutTheme(
      pagePadding: EdgeInsets.symmetric(
        horizontal: scaled(style.pagePaddingX),
        vertical: scaled(style.pagePaddingY),
      ),
      pageMaxWidth: style.pageMaxWidth,
      gapXs: scaled(style.gapXs),
      gapSm: scaled(style.gapSm),
      gapMd: scaled(style.gapMd),
      gapLg: scaled(style.gapLg),
      gapXl: scaled(style.gapXl),
    );
  }

  @override
  UnaContextMenuTheme contextMenuTheme() => UnaContextMenuTheme(
    constraints: BoxConstraints(minWidth: scaled(style.menuMinWidth)),
    // The surface's `p-1`, split so a row's highlight stops at the padding on
    // every side: the surface takes the vertical half and each item wraps
    // itself in the horizontal half.
    padding: EdgeInsets.symmetric(vertical: scaled(style.menuPadding)),
    itemPadding: EdgeInsets.symmetric(horizontal: scaled(style.menuPadding)),
    leadingPadding: spacing.directional(end: 2),
    trailingPadding: spacing.directional(start: 2),
    showDelay: const Duration(milliseconds: 100),
    height: menuItemHeight,
    buttonVariant: UnaButtonVariant.ghost,
    itemDecoration: UnaDecoration(
      border: UnaBorder.all(borderRadius: itemRadius, width: 0),
      secondaryBorder: UnaBorder.none,
      secondaryFocusedBorder: UnaBorder.none,
    ),
    decoration: UnaDecoration(
      color: menuSurfaceColor,
      shadows: style.popoverShadow,
      border: UnaBorder.all(
        borderRadius: popoverRadius,
        color: menuSurfaceBorderColor,
        width: 1,
      ),
    ),
    filter: menuFilter,
    textStyle: style.body
        .apply(effectiveTextTheme.muted)
        .copyWith(color: menuScheme.popoverForeground),
    selectedTextStyle: style.body
        .apply(effectiveTextTheme.muted)
        .copyWith(color: menuItemHighlightForeground),
    trailingTextStyle: style.caption
        .apply(effectiveTextTheme.muted)
        .copyWith(
          height: 1,
          color: menuScheme.mutedForeground,
        ),
    selectedTrailingTextStyle: style.caption
        .apply(effectiveTextTheme.muted)
        .copyWith(
          height: 1,
          color: menuItemHighlightForeground,
        ),
    selectedBackgroundColor: menuItemHighlight,
    destructiveForegroundColor: menuTranslucent ?? false
        ? menuItemHighlightForeground
        : menuScheme.destructive,
    destructiveSelectedBackgroundColor: menuTranslucent ?? false
        ? menuItemHighlight
        : _wash(menuScheme.destructive, _menuIsDark ? .2 : .1),
    // The box of a check mark; an icon's size in a row, so a checkable row
    // and one with a leading icon keep their labels on one line.
    indicatorSize: 16,
    // A group's heading: the caption role in the menu's muted colour, on
    // the rows' own horizontal padding so it lines up with their labels.
    // A phone's rows are padded to be touch targets; a heading is not one.
    labelTextStyle: style.caption
        .apply(effectiveTextTheme.muted)
        .copyWith(color: menuScheme.mutedForeground),
    labelPadding: EdgeInsets.symmetric(
      horizontal: scaled(style.itemPaddingX),
      vertical: scaled(math.min(style.itemPaddingY, 8)),
    ),
    // shadcn's `tracking-widest` (.1em) on the trailing text.
    shortcutTextStyle: style.caption
        .apply(effectiveTextTheme.muted)
        .copyWith(
          height: 1,
          letterSpacing: style.caption.fontSize * .1,
          color: menuScheme.mutedForeground,
        ),
    // The hairline between groups, on the menu's palette, with the
    // surface's own padding above and below (`my-1` under `p-1`).
    dividerColor: menuScheme.border,
    dividerMargin: EdgeInsets.symmetric(vertical: scaled(style.menuPadding)),
  );

  @override
  UnaCalendarTheme calendarTheme() => UnaCalendarTheme(
    dayButtonDecoration: UnaDecoration(
      // Day cells sit on a tight grid, so the ring is kept to 2px rather than
      // the global 3px to avoid neighbouring cells colliding; its opacity is
      // the style's, as every other ring's.
      secondaryFocusedBorder: UnaBorder.all(
        width: 2,
        offset: 2,
        borderRadius: _calendarCellRadius.add(
          const BorderRadius.all(Radius.circular(2)),
        ),
        color: colorScheme.ring.withValues(alpha: style.ringOpacity),
      ),
    ),
    showNavigation: true,
    yearSelectorMinWidth: 64,
    monthSelectorMinWidth: 64,
    // Horizontal only: the trigger height is pinned (`h-8` and friends), so
    // vertical padding could only push past it — same story as the select
    // trigger's inert `py-2`.
    yearSelectorPadding: spacing.symmetric(horizontal: 2),
    monthSelectorPadding: spacing.symmetric(horizontal: 2),
    // `size-(--cell-size)`: navigation buttons, day cells and the caption
    // row all share the cell size.
    navigationButtonSize: scaled(style.calendarCellSize),
    navigationButtonIconSize: scaled(style.iconButtonIconSize),
    navigationButtonPadding: EdgeInsets.zero,
    navigationButtonDisabledOpacity: .5,
    decoration: UnaDecoration(
      border: UnaBorder.all(
        borderRadius: radius,
        padding: EdgeInsets.all(scaled(style.calendarPadding)),
        color: colorScheme.border,
        width: 1,
      ),
    ),
    spacingBetweenMonths: 16,
    runSpacingBetweenMonths: 16,
    // The caption row is `h-(--cell-size)`, but `mira`'s dropdown triggers
    // are a step taller than its cells, so the header makes room for both.
    headerHeight: math.max(
      scaled(style.calendarCellSize),
      scaled(style.calendarCaptionHeight),
    ),
    headerPadding: spacing.only(bottom: 4),
    captionLayoutGap: 6,
    headerTextStyle: style.label.apply(effectiveTextTheme.small),
    // No monthConstraints here: the widget derives the month width from the
    // day cell size — and widens it when week numbers add a column.
    dayButtonBorderRadius: _calendarCellRadius,
    selectorMinHeight: scaled(style.calendarCaptionHeight),
    weekdaysPadding: spacing.only(bottom: 2),
    weekNumbersHeaderText: '#',
    weekNumbersHeaderTextStyle: textTheme().muted.copyWith(fontSize: 12.8),
    weekNumbersTextStyle: textTheme().muted.copyWith(fontSize: 12.8),
    dayButtonSize: scaled(style.calendarCellSize),
    dayButtonOutsideMonthOpacity: .5,
    dayButtonPadding: EdgeInsets.zero,
    selectedDayButtonTextStyle: textTheme().small.copyWith(
      fontWeight: FontWeight.normal,
      color: colorScheme.primaryForeground,
    ),
    insideRangeDayButtonTextStyle: textTheme().small.copyWith(
      color: colorScheme.foreground,
    ),
    dayButtonTextStyle: textTheme().small.copyWith(
      fontWeight: FontWeight.normal,
      color: colorScheme.foreground,
    ),
    dayButtonOutsideMonthVariant: UnaButtonVariant.ghost,
    dayButtonOutsideMonthTextStyle: textTheme().muted,
    dayButtonVariant: UnaButtonVariant.ghost,
    todayButtonVariant: UnaButtonVariant.secondary,
    selectedDayButtonVariant: UnaButtonVariant.primary,
    selectedDayButtonOutsideMonthVariant: UnaButtonVariant.secondary,
    insideRangeDayButtonVariant: UnaButtonVariant.secondary,
    weekdaysTextStyle: textTheme().muted.copyWith(fontSize: 12.8),
    weekdaysTextAlign: TextAlign.center,
    gridMainAxisSpacing: 8,
    gridCrossAxisSpacing: 0,
    showWeekdayNames: true,
    showOutsideDays: true,
    showWeekNumbers: false,
    weekStartsOn: 1,
    fixedWeeks: false,
    allowDeselection: false,
  );

  @override
  UnaDatePickerTheme datePickerTheme() {
    return UnaDatePickerTheme(
      width: 276,
      popoverPadding: EdgeInsets.all(scaled(style.calendarPadding)),
      allowDeselection: true,
      closeOnSelection: true,
      sheetMaxWidth: 420,
      sheetWheelItems: 5,
    );
  }

  @override
  UnaWheelPickerTheme wheelPickerTheme() {
    // The lens is a piece of this system's glass laid on the surface the
    // wheel is in: where menus are washed (`una`) it is the same wash
    // of the foreground under a hairline, and in a style with solid menus
    // it is the muted fill.
    final wash = _isDark
        ? style.menuHighlightOpacityDark ?? style.menuHighlightOpacity
        : style.menuHighlightOpacity;
    final rowStyle = style.body.apply(effectiveTextTheme.p);
    return UnaWheelPickerTheme(
      // A row is a touch target on a phone: the style's control height.
      itemExtent: scaled(style.inputHeight),
      itemPadding: EdgeInsets.symmetric(
        horizontal: scaled(style.itemPaddingX + style.gapXs),
      ),
      textStyle: rowStyle.copyWith(color: colorScheme.mutedForeground),
      selectedTextStyle: rowStyle.copyWith(color: colorScheme.foreground),
      disabledOpacity: .4,
      lensColor: wash == null
          ? colorScheme.muted
          : _wash(colorScheme.foreground, wash),
      lensBorderColor: wash == null
          ? const Color(0x00000000)
          : colorScheme.border,
      lensBorderWidth: wash == null ? 0 : 1,
      lensBorderRadius: itemRadius,
      lensMagnification: 1.12,
      curvature: .5,
      edgeFade: .6,
      gap: scaled(style.gapXs),
      groupPadding: EdgeInsets.symmetric(horizontal: scaled(style.gapSm)),
    );
  }

  @override
  UnaTimeFieldTheme timeFieldTheme() {
    return UnaTimeFieldTheme(
      axis: Axis.horizontal,
      spacing: 8,
      runSpacing: 4,
      jumpToNextFieldWhenFilled: true,
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      // The fields stand on one line, under their names; what is beside
      // them is centred on a field.
      crossAxisAlignment: WrapCrossAlignment.end,
      gap: 4,
      // The reference has no time picker; its fields take the same text,
      // outline, fill and height as a text field so a picker sits level with
      // the other controls on a row.
      style: style.field
          .apply(effectiveTextTheme.muted)
          .copyWith(color: colorScheme.foreground),
      placeholderStyle: style.field.apply(effectiveTextTheme.muted),
      labelStyle: style.caption.apply(effectiveTextTheme.small),
      fieldWidth: 48,
      fieldPadding: EdgeInsets.symmetric(
        horizontal: scaled(style.inputPaddingX),
        vertical: scaled(style.inputPaddingY),
      ),
      periodHeight: scaled(style.inputHeight),
      periodMinWidth: 65,
      fieldDecoration: UnaDecoration(
        color: fieldFillColor,
        shadows: style.controlShadow,
        border: fieldBorder,
      ),
    );
  }

  @override
  UnaTimePickerTheme timePickerTheme() {
    return UnaTimePickerTheme(
      popoverPadding: EdgeInsets.all(scaled(style.popoverPadding)),
      allowDeselection: true,
      sheetWheelItems: 5,
    );
  }

  @override
  UnaOtpFieldTheme otpFieldTheme() {
    return UnaOtpFieldTheme(
      width: scaled(style.inputHeight),
      height: scaled(style.inputHeight),
      style: effectiveTextTheme.muted.copyWith(
        color: colorScheme.foreground,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      // shadcn rounds only the outer corners of the strip, at the control
      // radius: `first:rounded-l-md last:rounded-r-md`.
      firstBorderRadius: BorderRadius.only(
        topLeft: controlRadius.topLeft,
        bottomLeft: controlRadius.bottomLeft,
      ),
      lastBorderRadius: BorderRadius.only(
        topRight: controlRadius.topRight,
        bottomRight: controlRadius.bottomRight,
      ),
      singleBorderRadius: controlRadius,
      middleBorderRadius: BorderRadius.zero,
      decoration: UnaDecoration(
        focusedBorder: UnaBorder.all(color: colorScheme.ring, width: 1),
        // Same ring as every other field; the slot supplies the radius, since
        // only the ends of the strip are rounded.
        secondaryFocusedBorder: UnaBorder.all(
          width: style.ringWidth,
          color: colorScheme.ring.withValues(alpha: style.ringOpacity),
          offset: style.ringWidth,
        ),
        // `border-y border-r` with `first:border-l`: the slots share their
        // vertical edges, so only the right one is drawn per slot. An
        // underlined style draws the bottom edge alone.
        border: style.underlinedFields
            ? UnaBorder(
                bottom: UnaBorderSide(color: colorScheme.input, width: 1),
              )
            : UnaBorder(
                top: UnaBorderSide(color: colorScheme.input, width: 1),
                bottom: UnaBorderSide(color: colorScheme.input, width: 1),
                right: UnaBorderSide(color: colorScheme.input, width: 1),
              ),
      ),
    );
  }

  @override
  UnaMenubarTheme menubarTheme() {
    // The strip is `h-9 gap-1 rounded-md border p-1 shadow-xs`; its triggers
    // highlight with `bg-muted` on hover *and* while their menu is open
    // (`aria-expanded:bg-muted`) — not with the accent, which belongs to the
    // rows inside the menus.
    return UnaMenubarTheme(
      borderRadius: controlRadius,
      padding: EdgeInsets.all(style.menubarPadding),
      border: UnaBorder.all(color: colorScheme.border, width: 1),
      anchor: const Anchor(
        offset: Offset(-4, 8),
        childAlignment: AlignmentDirectional.bottomStart,
        overlayAlignment: AlignmentDirectional.topStart,
      ),
      // Border-box: the strip's height minus its padding and hairline.
      buttonHeight: scaled(style.menubarHeight) - 2 * style.menubarPadding - 2,
      buttonVariant: UnaButtonVariant.ghost,
      buttonForegroundColor: colorScheme.foreground,
      buttonHoverForegroundColor: colorScheme.foreground,
      buttonHoverBackgroundColor: colorScheme.muted,
      buttonSelectedBackgroundColor: colorScheme.muted,
      buttonDecoration: UnaDecoration(
        border: UnaBorder.all(borderRadius: itemRadius, width: 0),
        disableSecondaryBorder: true,
      ),
    );
  }

  @override
  UnaDividerTheme dividerTheme() {
    return UnaDividerTheme(
      thickness: 1,
      color: colorScheme.border,
      verticalMargin: EdgeInsets.symmetric(
        horizontal: scaled(style.dividerMargin),
      ),
      horizontalMargin: EdgeInsets.symmetric(
        vertical: scaled(style.dividerMargin),
      ),
    );
  }

  @override
  UnaStepperTheme stepperTheme() {
    final mobile = formFactor == FormFactor.mobile;
    return UnaStepperTheme(
      indicatorSize: scaled(mobile ? 32 : 28),
      indicatorColor: colorScheme.muted,
      indicatorBorderColor: colorScheme.border,
      indicatorForegroundColor: colorScheme.mutedForeground,
      // Drawn straight on the page or a card, so the tint, not the primary:
      // that one is tuned as a fill and can be too dim to draw with.
      activeColor: colorScheme.tint,
      completeColor: colorScheme.primary,
      completeForegroundColor: colorScheme.primaryForeground,
      errorColor: colorScheme.destructive,
      // The timeline's line: a stepper is one laid on its side.
      connectorColor: colorScheme.borderStrong,
      connectorThickness: 2,
      connectorGap: scaled(style.timelineLineGap),
      indicatorTextStyle: style.caption
          .apply(effectiveTextTheme.small)
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      titleStyle: style.label
          .apply(effectiveTextTheme.small)
          .copyWith(color: colorScheme.foreground),
      subtitleStyle: style.caption
          .apply(effectiveTextTheme.muted)
          .copyWith(color: colorScheme.mutedForeground),
      gap: scaled(12),
      spacing: scaled(20),
      contentPadding: EdgeInsets.only(top: scaled(12), bottom: scaled(4)),
    );
  }

  @override
  UnaToasterTheme toasterTheme() {
    final mobile = formFactor == FormFactor.mobile;
    return UnaToasterTheme(
      // A phone shows a toast across the bottom, as wide as the page (up
      // to a width that still reads as a toast in landscape); a desktop in
      // the corner, at sonner's width.
      alignment: mobile
          ? Alignment.bottomCenter
          : AlignmentDirectional.bottomEnd,
      padding: EdgeInsets.all(scaled(style.pagePaddingX)),
      width: mobile ? 560 : 356,
      maxVisible: 3,
      gap: scaled(8),
      stackOffset: scaled(12),
      stackScale: 0.05,
    );
  }

  @override
  UnaTextareaTheme textareaTheme() {
    return UnaTextareaTheme(
      style: style.field.apply(effectiveTextTheme.muted),
      placeholderStyle: style.field.apply(effectiveTextTheme.muted),
      inputPadding: EdgeInsets.zero,
      decoration: UnaDecoration(
        color: fieldFillColor,
        border: textareaBorder,
        // A textarea is rounder or squarer than a control, so its ring has to
        // be built from its own radius rather than the shared one.
        secondaryFocusedBorder: ringFor(radii.resolve(style.textareaRadius)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: scaled(style.textareaPaddingX),
        vertical: scaled(style.textareaPaddingY),
      ),
      gap: 8,
      minHeight: 80,
      maxHeight: 500,
      resizable: true,
      scrollbarPadding: spacing.only(bottom: 2.5),
    );
  }

  @override
  UnaDefaultKeyboardToolbarTheme defaultKeyboardToolbarTheme() {
    return UnaDefaultKeyboardToolbarTheme(
      backgroundColor: colorScheme.accent,
      doneText: 'Done',
      showDoneButton: true,
      showNextButton: true,
      showPreviousButton: true,
    );
  }

  @override
  UnaSkeletonTheme skeletonTheme() {
    // The muted wash, a little stronger so a block holds its shape on a
    // card as well as on the page. The highlight is lighter in both modes:
    // in the light it is the wash thinned towards the page, in the dark the
    // wash thickened towards the foreground. Only the alpha changes, so the
    // band and the pulse never pass through another colour.
    // An opaque muted (a hand-written scheme) has no alpha to work with, so
    // its highlight is mixed towards the page or the foreground instead.
    final muted = colorScheme.muted;
    final opaque = muted.a >= 1;
    final base = opaque
        ? muted
        : muted.withValues(alpha: (muted.a * 1.5).clamp(0.0, 1.0));
    final highlight = opaque
        ? (_isDark
              ? Color.lerp(muted, colorScheme.foreground, .1)!
              : Color.lerp(muted, colorScheme.background, .6)!)
        : base.withValues(
            alpha: (base.a * (_isDark ? 2 : .45)).clamp(0.0, 1.0),
          );
    return UnaSkeletonTheme(
      color: base,
      highlightColor: highlight,
      borderRadius: radius,
      duration: const Duration(milliseconds: 1800),
      curve: Curves.easeInOut,
      animate: true,
    );
  }

  @override
  UnaScrollAreaTheme scrollAreaTheme() {
    // `.cn-scroll-area-scrollbar` is `w-2.5 p-px border-l border-transparent`:
    // a 10px track holding a 7px thumb, inset 1px from the edge.
    // `.cn-scroll-area-thumb` is `rounded-full bg-border`, square in the
    // styles whose items are square (lyra, sera).
    return UnaScrollAreaTheme(
      thickness: scaled(10) - 3,
      crossAxisMargin: 1,
      mainAxisMargin: 1,
      radius: style.itemRadius == RadiusToken.none
          ? Radius.zero
          : const Radius.circular(999),
      thumbColor: colorScheme.border,
      fadeDuration: const Duration(milliseconds: 300),
      // Radix's `scrollHideDelay`.
      timeToFade: const Duration(milliseconds: 600),
    );
  }

  @override
  UnaKbdTheme kbdTheme() {
    return UnaKbdTheme(
      backgroundColor: colorScheme.muted,
      foregroundColor: colorScheme.mutedForeground,
      // No outline: shadcn's kbd is a plain `bg-muted rounded-sm` chip.
      border: UnaBorder.all(width: 0, borderRadius: itemRadius),
      padding: EdgeInsets.symmetric(horizontal: scaled(style.kbdPaddingX)),
      // `font-sans text-xs font-medium` — a key cap is not code.
      textStyle: style.caption.apply(effectiveTextTheme.muted),
      gap: 4,
      height: scaled(style.kbdHeight),
      minWidth: scaled(style.kbdHeight),
    );
  }

  @override
  UnaSpinnerTheme spinnerTheme() {
    // No colour here: the spinner is `text-current` in the reference, so it
    // follows the ambient IconTheme — a primary button's spinner spins in
    // the primary foreground, a plain one in the page foreground. A colour
    // baked into the theme would override that everywhere.
    // No stroke or duration either: the stroke follows the size and each
    // variant keeps its own pace.
    return const UnaSpinnerTheme(size: 16);
  }

  @override
  UnaToggleTheme toggleTheme() => _toggleTheme(borderWidth: 0);

  @override
  UnaToggleTheme outlineToggleTheme() => _toggleTheme(borderWidth: 1);

  /// Shared toggle metrics; outline adds `border-input shadow-xs`.
  UnaToggleTheme _toggleTheme({required double borderWidth}) {
    // `hover:bg-muted hover:text-foreground aria-pressed:bg-muted` — the
    // pressed state is the muted surface, not the accent, and its size
    // follows the button metrics (`h-9 min-w-9 px-2.5`).
    return UnaToggleTheme(
      hoverBackgroundColor: colorScheme.muted,
      selectedBackgroundColor: colorScheme.muted,
      selectedHoverBackgroundColor: colorScheme.muted,
      foregroundColor: colorScheme.foreground,
      hoverForegroundColor: colorScheme.foreground,
      selectedForegroundColor: colorScheme.foreground,
      padding: EdgeInsets.symmetric(horizontal: scaled(style.buttonPaddingX)),
      decoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: controlRadius,
          color: borderWidth == 0 ? null : colorScheme.input,
          width: borderWidth,
          padding: focusReserve(borderWidth),
        ),
        shadows: borderWidth == 0 ? null : style.controlShadow,
      ),
      textStyle: style.label.apply(effectiveTextTheme.small),
      gap: scaled(style.buttonGap),
      height: scaled(style.buttonHeight),
      // `[&_svg:not([class*='size-'])]:size-4`.
      iconSize: scaled(style.toggleIconSize),
    );
  }

  @override
  UnaEmptyTheme emptyTheme() {
    return UnaEmptyTheme(
      padding: spacing.symmetric(horizontal: 6, vertical: 12),
      gap: 8,
      iconSize: 40,
      // The icon chip is `bg-muted text-foreground` (`cn-empty-media-icon`).
      iconColor: colorScheme.foreground,
      titleStyle: style.title.apply(effectiveTextTheme.large),
      descriptionStyle: style.body.apply(effectiveTextTheme.muted),
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
    );
  }

  @override
  UnaPaginationTheme paginationTheme() {
    return UnaPaginationTheme(
      gap: 4,
      mainAxisAlignment: MainAxisAlignment.center,
      siblingCount: 1,
      boundaryCount: 1,
      showEdges: true,
      ellipsisTextStyle: effectiveTextTheme.muted,
    );
  }

  @override
  UnaCollapsibleTheme collapsibleTheme() {
    // It opens and shuts on the motion tokens' surface spring.
    return const UnaCollapsibleTheme(
      crossAxisAlignment: CrossAxisAlignment.stretch,
    );
  }

  /// A surface-level radius for the sidebar's floating and inset chrome.
  ///
  /// The reference uses `rounded-lg`/`rounded-xl` on the standard styles,
  /// `rounded-none` on the square ones and `rounded-2xl` on the pill ones —
  /// the popover radius capped at the 2xl step reproduces that pattern
  /// (within 2px on `mira`) without a dedicated token.
  BorderRadius get _sidebarSurfaceRadius {
    final popover = radii.resolve(style.popoverRadius);
    final cap = radii.xl2;
    Radius min(Radius a, Radius b) => a.x <= b.x ? a : b;
    return BorderRadius.only(
      topLeft: min(popover.topLeft, cap.topLeft),
      topRight: min(popover.topRight, cap.topRight),
      bottomLeft: min(popover.bottomLeft, cap.bottomLeft),
      bottomRight: min(popover.bottomRight, cap.bottomRight),
    );
  }

  @override
  UnaSidebarTheme sidebarTheme() {
    // `text-sm` following the style's body role, coloured with the sidebar's
    // own foreground; `lyra` and `mira` drop to 12px through the role.
    final itemTextStyle = style.body
        .apply(effectiveTextTheme.small)
        .copyWith(color: colorScheme.sidebarForeground);
    final itemPaddingX = scaled(style.sidebarItemPaddingX);
    return UnaSidebarTheme(
      // --sidebar-width: 16rem, --sidebar-width-icon: 3rem, mobile 18rem.
      width: scaled(256),
      collapsedWidth: scaled(48),
      mobileWidth: scaled(288),
      backgroundColor: colorScheme.sidebar,
      foregroundColor: colorScheme.sidebarForeground,
      borderColor: colorScheme.sidebarBorder,
      accentColor: colorScheme.sidebarAccent,
      accentForegroundColor: colorScheme.sidebarAccentForeground,
      ringColor: colorScheme.sidebarRing,
      ringWidth: 2,
      headerPadding: EdgeInsets.all(scaled(8)),
      footerPadding: EdgeInsets.all(scaled(8)),
      groupPadding: EdgeInsets.all(scaled(8)),
      contentGap: scaled(8),
      menuGap: scaled(4),
      groupLabelHeight: scaled(32),
      groupLabelPadding: EdgeInsets.symmetric(horizontal: itemPaddingX),
      // `text-xs font-medium text-sidebar-foreground/70`, with `sera`'s
      // uppercase tracking coming through the overline role.
      groupLabelTextStyle: style.overline
          .apply(effectiveTextTheme.small)
          .copyWith(
            fontSize: 12,
            color: colorScheme.sidebarForeground.withValues(alpha: .7),
          ),
      menuButtonHeight: scaled(style.sidebarItemHeight),
      menuButtonHeightSm: scaled(style.sidebarItemHeightSm),
      menuButtonHeightLg: scaled(style.sidebarItemHeightLg),
      menuButtonPadding: EdgeInsets.symmetric(horizontal: itemPaddingX),
      menuButtonGap: scaled(8),
      menuButtonBorderRadius: itemRadius,
      menuButtonTextStyle: itemTextStyle,
      // The sm size is `text-xs` in every style.
      menuButtonTextStyleSm: itemTextStyle.copyWith(fontSize: 12),
      iconSize: scaled(16),
      subMenuMargin: EdgeInsets.symmetric(horizontal: scaled(14)),
      subMenuPadding: EdgeInsets.symmetric(
        horizontal: scaled(10),
        vertical: scaled(2),
      ),
      subButtonHeight: scaled(28),
      subButtonPadding: EdgeInsets.symmetric(
        horizontal: scaled(style.sidebarSubItemPaddingX),
      ),
      subButtonTextStyle: itemTextStyle,
      // `h-5 min-w-5 px-1 text-xs font-medium`.
      badgeTextStyle: style.caption
          .apply(effectiveTextTheme.small)
          .copyWith(color: colorScheme.sidebarForeground),
      duration: const Duration(milliseconds: 200),
      curve: Curves.linear,
      floatingMargin: EdgeInsets.all(scaled(8)),
      floatingBorderRadius: _sidebarSurfaceRadius,
      floatingShadows: Shadows.sm,
      insetMargin: EdgeInsets.all(scaled(8)),
      insetBorderRadius: _sidebarSurfaceRadius,
      insetShadows: Shadows.sm,
    );
  }

  @override
  UnaCommandTheme commandTheme() {
    final pad = scaled(style.commandPadding);
    // `.cn-command-input-group`: an `--input` wash inside a soft `--input`
    // outline. The underlined styles keep only the bottom hairline (`sera`'s
    // `border-b-input`, `lyra`'s wrapper `border-b`). No focus ring — the
    // command palette's search field is always focused, and shadcn silences
    // the box's ring and shadow (`shadow-none!`).
    final searchBorderColor = _wash(
      colorScheme.input,
      style.commandSearchBorderOpacity,
    );
    final searchRadius = radii.resolve(style.commandSearchRadius);
    final searchDecoration = UnaDecoration(
      color: _fill(
        _isDark ? style.commandSearchFillDark : style.commandSearchFill,
        colorScheme,
      ),
      border: style.commandSearchUnderline
          ? UnaBorder(
              borderRadius: searchRadius,
              bottom: UnaBorderSide(color: colorScheme.input, width: 1),
            )
          : UnaBorder.all(
              borderRadius: searchRadius,
              color: searchBorderColor,
              width: 1,
            ),
      disableSecondaryBorder: true,
    );
    return UnaCommandTheme(
      backgroundColor: popoverSurfaceColor,
      surfaceFilter: popoverFilter,
      // `.cn-command` carries the surface hairline; shadow comes from the
      // inline demo's `shadow-md`, not from the base style block.
      decoration: UnaDecoration(
        border: UnaBorder.all(
          borderRadius: commandRadius,
          color: surfaceBorderColor,
          width: 1,
        ),
      ),
      // `.cn-command p-1` around the search wrapper and the list; the
      // wrapper adds its own `p-1 pb-0`, so the search box sits at 8 and the
      // list runs to the root padding.
      padding: EdgeInsets.zero,
      searchPadding: style.underlinedFields
          ? spacing.all(1)
          : EdgeInsets.fromLTRB(pad * 2, pad * 2, pad * 2, 0),
      optionsPadding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
      searchDecoration: searchDecoration,
      searchHeight: scaled(style.commandSearchHeight),
      // The addon is `text-muted-foreground` and the icon `opacity-50`.
      searchIconColor: _wash(colorScheme.mutedForeground, .5),
      searchIconSize: scaled(16),
      // Addon `pl-2`, input `pl-1.5` past it; `sera` boxes with `px-3`.
      searchInputPadding: style.underlinedFields
          ? spacing.symmetric(horizontal: 3)
          : spacing.symmetric(horizontal: 2),
      searchGap: scaled(6),
      listMaxHeight: scaled(288),
      groupPadding: EdgeInsets.all(scaled(style.commandGroupPadding)),
      groupHeadingStyle: style.overline.apply(effectiveTextTheme.muted),
      groupHeadingPadding: EdgeInsets.symmetric(
        horizontal: scaled(style.itemPaddingX),
        vertical: scaled(style.itemPaddingY),
      ),
      itemPadding: EdgeInsets.symmetric(
        horizontal: scaled(style.itemPaddingX),
        vertical: scaled(style.itemPaddingY),
      ),
      itemTextStyle: style.body
          .apply(effectiveTextTheme.small)
          .copyWith(
            fontWeight: FontWeight.normal,
          ),
      // `data-selected:bg-muted data-selected:text-foreground` — the command
      // palette highlights with the muted surface, not the accent. A style
      // that washes its menu highlights washes this one the same way, so
      // the palette and a menu beside it highlight alike.
      itemSelectedBackgroundColor: switch (_highlightWashOf(colorScheme)) {
        final wash? => _wash(colorScheme.foreground, wash),
        null => colorScheme.muted,
      },
      itemSelectedForegroundColor: colorScheme.foreground,
      itemForegroundColor: colorScheme.popoverForeground,
      itemBorderRadius: itemRadius,
      dialogItemBorderRadius: radii.resolve(style.commandItemDialogRadius),
      itemGap: 8,
      // The base glyph, `size-4` — 3.5 in the two styles whose buttons also
      // drop to it, which is what [StyleTokens.buttonIconSize] measures.
      itemIconSize: scaled(style.buttonIconSize),
      width: 400,
      // `.cn-command-empty py-6 text-center text-sm`, in the palette's own
      // foreground.
      emptyPadding: spacing.symmetric(vertical: 6),
      emptyTextStyle: style.body
          .apply(effectiveTextTheme.small)
          .copyWith(
            fontWeight: FontWeight.normal,
            color: colorScheme.popoverForeground,
          ),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is DefaultThemeVariant &&
        other.colorScheme == colorScheme &&
        other.radius == radius &&
        other.effectiveTextTheme == effectiveTextTheme &&
        other.baseStyle == baseStyle &&
        other.formFactor == formFactor &&
        other.spacing == spacing &&
        other.menuColorScheme == menuColorScheme &&
        other.menuTranslucent == menuTranslucent &&
        other.menuAccent == menuAccent;
  }

  @override
  int get hashCode => Object.hash(
    colorScheme,
    radius,
    effectiveTextTheme,
    baseStyle,
    formFactor,
    spacing,
    menuColorScheme,
    menuTranslucent,
    menuAccent,
  );
}

/// The type of [DefaultThemeVariant.unsetMenuTranslucent].
class _Unset {
  const _Unset();
}
