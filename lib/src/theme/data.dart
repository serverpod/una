import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';
import 'package:una/src/liquid_glass/liquid_glass_theme.dart';
import 'package:una/src/theme/chart_palette.dart';
import 'package:una/src/theme/color_scheme/base.dart';
import 'package:una/src/theme/color_scheme/slate.dart';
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
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/radii.dart';
import 'package:una/src/theme/spacing.dart';
import 'package:una/src/theme/style.dart';
import 'package:una/src/theme/text_theme/theme.dart';
import 'package:una/src/theme/themes/base.dart';
import 'package:una/src/theme/themes/default_theme_no_secondary_border_variant.dart';
import 'package:una/src/theme/themes/default_theme_variant.dart';
import 'package:una/src/utils/border.dart';
import 'package:una/src/utils/responsive.dart';

part 'data.g.theme.dart';

/// The complete visual configuration of a Una app: colour scheme, text
/// theme, radius, style, spacing and every component theme.
///
/// The factory resolves its inputs into a [UnaThemeVariant], which derives the
/// component themes. An explicit component theme passed here is merged over the
/// variant's. Provide it to the tree with `UnaApp` or `UnaTheme` and read it
/// back with `UnaTheme.of(context)`.
@immutable
@ThemeGen()
class UnaThemeData extends BaseTheme with _$UnaThemeData {
  /// Creates a theme.
  ///
  /// Every argument is optional. Null values take the variant's defaults, and
  /// the variant itself defaults to [DefaultThemeVariant], or
  /// [DefaultThemeNoSecondaryBorderVariant] when [disableSecondaryBorder]
  /// is true.
  factory UnaThemeData({
    /// The color scheme to use for the theme.
    /// Defaults to [SlateColorScheme] based on the [brightness].
    UnaColorScheme? colorScheme,

    /// The overall brightness of the theme, defaults to [Brightness.light].
    Brightness? brightness,
    UnaButtonTheme? primaryButtonTheme,
    UnaButtonTheme? secondaryButtonTheme,
    UnaButtonTheme? destructiveButtonTheme,
    UnaButtonTheme? outlineButtonTheme,
    UnaButtonTheme? ghostButtonTheme,
    UnaButtonTheme? linkButtonTheme,
    UnaButtonTheme? glassButtonTheme,
    UnaBadgeTheme? primaryBadgeTheme,
    UnaBadgeTheme? secondaryBadgeTheme,
    UnaBadgeTheme? destructiveBadgeTheme,
    UnaBadgeTheme? outlineBadgeTheme,
    UnaBreadcrumbTheme? breadcrumbTheme,
    BorderRadius? radius,
    UnaAvatarTheme? avatarTheme,
    UnaButtonSizesTheme? buttonSizesTheme,
    UnaTooltipTheme? tooltipTheme,
    UnaPopoverTheme? popoverTheme,
    UnaDecoration? decoration,
    UnaTextTheme? textTheme,
    double? disabledOpacity,

    /// Whether controls give haptic feedback on a touch platform: the tick
    /// of a wheel, a slider's stops, a switch. Defaults to true. False
    /// silences every call made through `Haptics` below this theme.
    bool? haptics,

    /// Where components are drawn with Liquid Glass, and how. Defaults to
    /// `LiquidGlassTheme()`: Liquid Glass on iOS and macOS (natively and in
    /// a browser), una's frosted glass elsewhere.
    LiquidGlassTheme? liquidGlass,
    UnaSelectTheme? selectTheme,
    UnaSelectOptionTheme? selectOptionTheme,
    UnaCardTheme? cardTheme,
    UnaCarouselTheme? carouselTheme,
    UnaSwitchTheme? switchTheme,
    UnaCheckboxTheme? checkboxTheme,
    UnaTextFieldTheme? textFieldTheme,
    UnaTextSelectionTheme? textSelectionTheme,
    UnaRadioTheme? radioTheme,
    UnaToastTheme? toastTheme,
    Breakpoints? breakpoints,
    UnaAlertTheme? primaryAlertTheme,
    UnaAlertTheme? destructiveAlertTheme,
    UnaDialogTheme? primaryDialogTheme,
    UnaDialogTheme? alertDialogTheme,
    UnaSliderTheme? sliderTheme,
    UnaSheetTheme? sheetTheme,
    UnaActionSheetTheme? actionSheetTheme,
    UnaProgressBarTheme? progressBarTheme,
    UnaRefreshIndicatorTheme? refreshIndicatorTheme,
    UnaAccordionTheme? accordionTheme,
    UnaTableTheme? tableTheme,
    UnaResizableTheme? resizableTheme,
    bool? disableSecondaryBorder,
    UnaTabsTheme? tabsTheme,
    UnaSkeletonTheme? skeletonTheme,
    UnaKbdTheme? kbdTheme,
    UnaGlassTheme? glassTheme,
    UnaAppBarTheme? appBarTheme,
    UnaFloatingActionButtonTheme? floatingActionButtonTheme,
    UnaNavigationBarTheme? navigationBarTheme,
    UnaNavigationMenuTheme? navigationMenuTheme,
    UnaNavigationRailTheme? navigationRailTheme,
    UnaBottomNavigationBarTheme? bottomNavigationBarTheme,
    UnaChipTheme? chipTheme,
    UnaListSectionTheme? listSectionTheme,
    UnaListTileTheme? listTileTheme,
    UnaChatBubbleTheme? chatBubbleTheme,
    UnaChatListTheme? chatListTheme,
    UnaStreamingTextTheme? streamingTextTheme,
    UnaMarkdownTheme? markdownTheme,
    UnaSwipeActionsTheme? swipeActionsTheme,
    UnaIndicatorBadgeTheme? indicatorBadgeTheme,
    UnaIconTileTheme? iconTileTheme,
    PhosphorIconTheme? phosphorIconTheme,
    UnaTimelineTheme? timelineTheme,
    UnaChartTheme? chartTheme,
    UnaBoardTheme? boardTheme,
    LayoutTheme? layoutTheme,
    UnaScrollAreaTheme? scrollAreaTheme,
    UnaSpinnerTheme? spinnerTheme,
    UnaToggleTheme? toggleTheme,
    UnaToggleTheme? outlineToggleTheme,
    UnaEmptyTheme? emptyTheme,
    UnaPaginationTheme? paginationTheme,
    UnaCollapsibleTheme? collapsibleTheme,
    UnaCommandTheme? commandTheme,
    UnaSidebarTheme? sidebarTheme,
    UnaThemeVariant? variant,
    UnaContextMenuTheme? contextMenuTheme,
    UnaCalendarTheme? calendarTheme,
    UnaDatePickerTheme? datePickerTheme,
    UnaTimePickerTheme? timePickerTheme,
    UnaTimeFieldTheme? timeFieldTheme,
    UnaWheelPickerTheme? wheelPickerTheme,
    UnaOtpFieldTheme? otpFieldTheme,
    UnaMenubarTheme? menubarTheme,
    UnaDividerTheme? dividerTheme,
    UnaStepperTheme? stepperTheme,
    UnaToasterTheme? toasterTheme,
    UnaTextareaTheme? textareaTheme,
    UnaDefaultKeyboardToolbarTheme? defaultKeyboardToolbarTheme,

    /// The style: the radius, focus-ring and label treatment shared by every
    /// component. Defaults to [StyleTokens.fluid].
    ///
    /// When a [variant] is also given, the variant is rebuilt with this style.
    StyleTokens? style,

    /// The class of screen the theme is laid out for. [style] carries two
    /// sets of metrics; this picks one. `UnaApp` sets it from the window
    /// width, so an app rarely passes it. Defaults to the variant's, or
    /// [FormFactor.desktop].
    FormFactor? formFactor,

    /// The spacing scale every padding and gap is a multiple of.
    ///
    /// When a [variant] is also given, the variant is rebuilt with this scale.
    Spacing? spacing,

    /// The palette menu surfaces draw from, when it differs from the page's.
    ///
    /// This is shadcn's "Inverted" menu colour: the reference gives every
    /// menu surface the `dark` class — the whole opposite-brightness token
    /// set — so pass the dark counterpart of [colorScheme] here and select,
    /// context-menu and menubar surfaces derive their colours from it.
    UnaColorScheme? menuColorScheme,

    /// Whether menu surfaces are translucent.
    ///
    /// Null leaves it to the [style]: menus are glass when its
    /// `popoverOpacity` is below 1, as in the default `fluid` style. True
    /// is shadcn's "Translucent" finish in any style — the popover colour at
    /// 70% over a backdrop blur, with row highlights as a `foreground/10`
    /// wash. False keeps menus solid even in a glass style.
    bool? menuTranslucent,

    /// How strongly menus highlight their rows; see [UnaMenuAccent].
    ///
    /// Bold fills the highlighted row of a menu or a select with the menu
    /// palette's primary pair. Only menus change: [colorScheme] keeps its
    /// accent, and so does everything else that is drawn with it. Null
    /// keeps the [variant]'s, which is [UnaMenuAccent.subtle] unless it was
    /// built otherwise.
    UnaMenuAccent? menuAccent,

    /// The motion vocabulary every component animates with, in place of the
    /// [style]'s own (`StyleTokens.motion`). [Motion.none] switches every
    /// transition off; [Motion.calm] and [Motion.lively] are the shipped
    /// characters.
    Motion? motion,

    /// The colours charts draw their series in, written into the colour
    /// scheme's `chart1`…`chart5` for the theme's brightness. Null keeps
    /// the scheme's own, which for the built-in schemes is
    /// [UnaChartPalette.green].
    UnaChartPalette? chartPalette,
  }) {
    // A motion override is a style override: the variant reads its motion
    // from the style, on both form factors.
    final styleForMotion = style ?? variant?.baseStyle ?? StyleTokens.fluid;
    final effectiveStyle = motion == null || motion == styleForMotion.motion
        ? style
        : styleForMotion.copyWith(
            motion: motion,
            mobile: styleForMotion.mobile?.copyWith(motion: motion),
          );

    // A variant is built from a colour scheme, a radius and a text theme, and
    // bakes all three into its component themes. Where the caller gives one
    // explicitly it wins and the variant is rebuilt below; where they don't,
    // the variant's own value becomes the theme's, so the two never disagree.
    //
    // shadcn/ui's `--radius` is 0.625rem and `--radius-md` — what button,
    // input, checkbox and most other components use via `rounded-md` — is
    // `calc(var(--radius) * 0.8)`, i.e. 8px.
    // The style a new variant is built from. With a variant and no style the
    // variant keeps its own.
    final defaultStyle =
        effectiveStyle ?? variant?.baseStyle ?? StyleTokens.fluid;
    final effectiveRadius =
        radius ??
        variant?.radius ??
        BorderRadius.all(Radius.circular(defaultStyle.radius));

    final effectiveTextTheme = textTheme == null
        ? (variant?.effectiveTextTheme ?? DefaultThemeVariant.defaultTextTheme)
        : DefaultThemeVariant.defaultTextTheme.merge(textTheme);

    final effectiveDisableSecondaryBorder = disableSecondaryBorder ?? false;
    // With no explicit brightness, follow the scheme: a dark scheme on a theme
    // that calls itself light gets light-mode menus, shadows and Material
    // colours. Schemes do not record their brightness, so read it off the
    // background.
    final schemeForBrightness = colorScheme ?? variant?.colorScheme;
    final effectiveBrightness =
        brightness ??
        (schemeForBrightness == null
            ? Brightness.light
            : _brightnessOf(schemeForBrightness.background));
    final schemeWithoutPalette =
        colorScheme ??
        variant?.colorScheme ??
        switch (effectiveBrightness) {
          Brightness.light => const SlateColorScheme.light(),
          Brightness.dark => const SlateColorScheme.dark(),
        };
    final effectiveColorScheme = chartPalette == null
        ? schemeWithoutPalette
        : _withChartPalette(
            schemeWithoutPalette,
            chartPalette,
            effectiveBrightness,
          );

    // A supplied variant already baked the colour scheme, radius and text
    // theme into its component themes, so any of those that arrived separately
    // — which is what `copyWith(radius: …)` does — has to be pushed back into
    // it. Without this, `copyWith` would move the theme's own `radius` field
    // and leave every component rendering the old one.
    // Whether the menu options above require the variant to change; a custom
    // variant type cannot receive them (its `rebuild` does not know them), so
    // they only apply to the shipped variants.
    final menuOptionsChanged =
        variant is DefaultThemeVariant &&
        ((menuColorScheme != null &&
                menuColorScheme != variant.menuColorScheme) ||
            (menuTranslucent != null &&
                menuTranslucent != variant.menuTranslucent) ||
            (menuAccent != null && menuAccent != variant.menuAccent));

    final rebuiltVariant = variant == null
        ? null
        : (variant.colorScheme == effectiveColorScheme &&
                  variant.radius == effectiveRadius &&
                  // Either form counts as unchanged: the variant is built
                  // from a raw text theme but publishes one with the style's
                  // roles applied, and `copyWith` hands the published one
                  // back. Comparing only the raw form rebuilt the variant on
                  // every copy.
                  (variant.effectiveTextTheme == effectiveTextTheme ||
                      variant.textTheme() == effectiveTextTheme) &&
                  (effectiveStyle == null ||
                      effectiveStyle == variant.baseStyle) &&
                  (formFactor == null || formFactor == variant.formFactor) &&
                  (spacing == null || spacing == variant.spacing) &&
                  !menuOptionsChanged
              ? variant
              : variant is DefaultThemeVariant
              ? variant.rebuild(
                  colorScheme: effectiveColorScheme,
                  radius: effectiveRadius,
                  effectiveTextTheme: effectiveTextTheme,
                  style: effectiveStyle,
                  formFactor: formFactor,
                  spacing: spacing,
                  menuColorScheme:
                      menuColorScheme ??
                      DefaultThemeVariant.unsetMenuColorScheme,
                  menuTranslucent:
                      menuTranslucent ??
                      DefaultThemeVariant.unsetMenuTranslucent,
                  menuAccent: menuAccent,
                )
              : variant.rebuild(
                  colorScheme: effectiveColorScheme,
                  radius: effectiveRadius,
                  effectiveTextTheme: effectiveTextTheme,
                  style: effectiveStyle,
                  formFactor: formFactor,
                  spacing: spacing,
                ));

    final effectiveVariant =
        rebuiltVariant ??
        switch (effectiveDisableSecondaryBorder) {
          false => DefaultThemeVariant(
            colorScheme: effectiveColorScheme,
            radius: effectiveRadius,
            effectiveTextTheme: effectiveTextTheme,
            style: defaultStyle,
            formFactor: formFactor ?? FormFactor.desktop,
            spacing: spacing ?? const Spacing(),
            menuColorScheme: menuColorScheme,
            menuTranslucent: menuTranslucent,
            menuAccent: menuAccent ?? UnaMenuAccent.subtle,
          ),
          true => DefaultThemeNoSecondaryBorderVariant(
            colorScheme: effectiveColorScheme,
            radius: effectiveRadius,
            effectiveTextTheme: effectiveTextTheme,
            style: defaultStyle,
            formFactor: formFactor ?? FormFactor.desktop,
            spacing: spacing ?? const Spacing(),
            menuColorScheme: menuColorScheme,
            menuTranslucent: menuTranslucent,
            menuAccent: menuAccent ?? UnaMenuAccent.subtle,
          ),
        };

    return UnaThemeData._internal(
      inputs: _ThemeInputs(
        colorScheme: colorScheme,
        brightness: brightness,
        primaryButtonTheme: primaryButtonTheme,
        secondaryButtonTheme: secondaryButtonTheme,
        destructiveButtonTheme: destructiveButtonTheme,
        outlineButtonTheme: outlineButtonTheme,
        ghostButtonTheme: ghostButtonTheme,
        linkButtonTheme: linkButtonTheme,
        glassButtonTheme: glassButtonTheme,
        primaryBadgeTheme: primaryBadgeTheme,
        secondaryBadgeTheme: secondaryBadgeTheme,
        destructiveBadgeTheme: destructiveBadgeTheme,
        outlineBadgeTheme: outlineBadgeTheme,
        breadcrumbTheme: breadcrumbTheme,
        radius: radius,
        avatarTheme: avatarTheme,
        buttonSizesTheme: buttonSizesTheme,
        tooltipTheme: tooltipTheme,
        popoverTheme: popoverTheme,
        decoration: decoration,
        textTheme: textTheme,
        disabledOpacity: disabledOpacity,
        haptics: haptics,
        liquidGlass: liquidGlass,
        selectTheme: selectTheme,
        selectOptionTheme: selectOptionTheme,
        cardTheme: cardTheme,
        carouselTheme: carouselTheme,
        switchTheme: switchTheme,
        checkboxTheme: checkboxTheme,
        textFieldTheme: textFieldTheme,
        textSelectionTheme: textSelectionTheme,
        radioTheme: radioTheme,
        toastTheme: toastTheme,
        breakpoints: breakpoints,
        primaryAlertTheme: primaryAlertTheme,
        destructiveAlertTheme: destructiveAlertTheme,
        primaryDialogTheme: primaryDialogTheme,
        alertDialogTheme: alertDialogTheme,
        sliderTheme: sliderTheme,
        sheetTheme: sheetTheme,
        actionSheetTheme: actionSheetTheme,
        progressBarTheme: progressBarTheme,
        refreshIndicatorTheme: refreshIndicatorTheme,
        accordionTheme: accordionTheme,
        tableTheme: tableTheme,
        resizableTheme: resizableTheme,
        disableSecondaryBorder: disableSecondaryBorder,
        tabsTheme: tabsTheme,
        skeletonTheme: skeletonTheme,
        kbdTheme: kbdTheme,
        glassTheme: glassTheme,
        appBarTheme: appBarTheme,
        floatingActionButtonTheme: floatingActionButtonTheme,
        navigationBarTheme: navigationBarTheme,
        navigationMenuTheme: navigationMenuTheme,
        navigationRailTheme: navigationRailTheme,
        bottomNavigationBarTheme: bottomNavigationBarTheme,
        chipTheme: chipTheme,
        listSectionTheme: listSectionTheme,
        listTileTheme: listTileTheme,
        chatBubbleTheme: chatBubbleTheme,
        chatListTheme: chatListTheme,
        streamingTextTheme: streamingTextTheme,
        markdownTheme: markdownTheme,
        swipeActionsTheme: swipeActionsTheme,
        indicatorBadgeTheme: indicatorBadgeTheme,
        iconTileTheme: iconTileTheme,
        phosphorIconTheme: phosphorIconTheme,
        timelineTheme: timelineTheme,
        chartTheme: chartTheme,
        boardTheme: boardTheme,
        layoutTheme: layoutTheme,
        scrollAreaTheme: scrollAreaTheme,
        spinnerTheme: spinnerTheme,
        toggleTheme: toggleTheme,
        outlineToggleTheme: outlineToggleTheme,
        emptyTheme: emptyTheme,
        paginationTheme: paginationTheme,
        collapsibleTheme: collapsibleTheme,
        commandTheme: commandTheme,
        sidebarTheme: sidebarTheme,
        variant: variant,
        contextMenuTheme: contextMenuTheme,
        calendarTheme: calendarTheme,
        datePickerTheme: datePickerTheme,
        timePickerTheme: timePickerTheme,
        timeFieldTheme: timeFieldTheme,
        wheelPickerTheme: wheelPickerTheme,
        otpFieldTheme: otpFieldTheme,
        menubarTheme: menubarTheme,
        dividerTheme: dividerTheme,
        stepperTheme: stepperTheme,
        toasterTheme: toasterTheme,
        textareaTheme: textareaTheme,
        defaultKeyboardToolbarTheme: defaultKeyboardToolbarTheme,
        style: style,
        formFactor: formFactor,
        spacing: spacing,
        menuColorScheme: menuColorScheme,
        menuTranslucent: menuTranslucent,
        menuAccent: menuAccent,
        motion: motion,
        chartPalette: chartPalette,
      ),
      colorScheme: effectiveColorScheme,
      brightness: effectiveBrightness,
      primaryButtonTheme: effectiveVariant.primaryButtonTheme().merge(
        primaryButtonTheme,
      ),
      secondaryButtonTheme: effectiveVariant.secondaryButtonTheme().merge(
        secondaryButtonTheme,
      ),
      destructiveButtonTheme: effectiveVariant.destructiveButtonTheme().merge(
        destructiveButtonTheme,
      ),
      outlineButtonTheme: effectiveVariant.outlineButtonTheme().merge(
        outlineButtonTheme,
      ),
      ghostButtonTheme: effectiveVariant.ghostButtonTheme().merge(
        ghostButtonTheme,
      ),
      linkButtonTheme: effectiveVariant.linkButtonTheme().merge(
        linkButtonTheme,
      ),
      glassButtonTheme: effectiveVariant.glassButtonTheme().merge(
        glassButtonTheme,
      ),
      primaryBadgeTheme: effectiveVariant.primaryBadgeTheme().merge(
        primaryBadgeTheme,
      ),
      secondaryBadgeTheme: effectiveVariant.secondaryBadgeTheme().merge(
        secondaryBadgeTheme,
      ),
      destructiveBadgeTheme: effectiveVariant.destructiveBadgeTheme().merge(
        destructiveBadgeTheme,
      ),
      outlineBadgeTheme: effectiveVariant.outlineBadgeTheme().merge(
        outlineBadgeTheme,
      ),
      breadcrumbTheme: effectiveVariant.breadcrumbTheme().merge(
        breadcrumbTheme,
      ),
      buttonSizesTheme: effectiveVariant.buttonSizesTheme().merge(
        buttonSizesTheme,
      ),
      radius: effectiveRadius,
      avatarTheme: effectiveVariant.avatarTheme().merge(avatarTheme),
      tooltipTheme: effectiveVariant.tooltipTheme().merge(tooltipTheme),
      popoverTheme: effectiveVariant.popoverTheme().merge(popoverTheme),
      decoration: effectiveVariant.decorationTheme().merge(decoration),
      // Through the variant, so the style's text roles are applied to the UI
      // entries. Reading `effectiveTextTheme` directly here is what used to
      // make a style change leave every font size untouched.
      textTheme: effectiveVariant.textTheme(),
      disabledOpacity: disabledOpacity ?? .5,
      haptics: haptics ?? true,
      liquidGlass: liquidGlass ?? const LiquidGlassTheme(),
      selectTheme: effectiveVariant.selectTheme().merge(selectTheme),
      selectOptionTheme: effectiveVariant.selectOptionTheme().merge(
        selectOptionTheme,
      ),
      cardTheme: effectiveVariant.cardTheme().merge(cardTheme),
      carouselTheme: effectiveVariant.carouselTheme().merge(carouselTheme),
      switchTheme: effectiveVariant.switchTheme().merge(switchTheme),
      checkboxTheme: effectiveVariant.checkboxTheme().merge(checkboxTheme),
      textFieldTheme: effectiveVariant.textFieldTheme().merge(textFieldTheme),
      textSelectionTheme: effectiveVariant.textSelectionTheme().merge(
        textSelectionTheme,
      ),
      radioTheme: effectiveVariant.radioTheme().merge(radioTheme),
      toastTheme: effectiveVariant.toastTheme().merge(toastTheme),
      breakpoints: breakpoints ?? Breakpoints(),
      primaryAlertTheme: effectiveVariant.primaryAlertTheme().merge(
        primaryAlertTheme,
      ),
      destructiveAlertTheme: effectiveVariant.destructiveAlertTheme().merge(
        destructiveAlertTheme,
      ),
      primaryDialogTheme: effectiveVariant.primaryDialogTheme().merge(
        primaryDialogTheme,
      ),
      alertDialogTheme: effectiveVariant.alertDialogTheme().merge(
        alertDialogTheme,
      ),
      sliderTheme: effectiveVariant.sliderTheme().merge(sliderTheme),
      sheetTheme: effectiveVariant.sheetTheme().merge(sheetTheme),
      actionSheetTheme: effectiveVariant.actionSheetTheme().merge(
        actionSheetTheme,
      ),
      progressBarTheme: effectiveVariant.progressBarTheme().merge(
        progressBarTheme,
      ),
      refreshIndicatorTheme: effectiveVariant.refreshIndicatorTheme().merge(
        refreshIndicatorTheme,
      ),
      accordionTheme: effectiveVariant.accordionTheme().merge(accordionTheme),
      tableTheme: effectiveVariant.tableTheme().merge(tableTheme),
      resizableTheme: effectiveVariant.resizableTheme().merge(resizableTheme),
      disableSecondaryBorder: effectiveDisableSecondaryBorder,
      tabsTheme: effectiveVariant.tabsTheme().merge(tabsTheme),
      contextMenuTheme: effectiveVariant.contextMenuTheme().merge(
        contextMenuTheme,
      ),
      calendarTheme: effectiveVariant.calendarTheme().merge(calendarTheme),
      datePickerTheme: effectiveVariant.datePickerTheme().merge(
        datePickerTheme,
      ),
      timePickerTheme: effectiveVariant.timePickerTheme().merge(
        timePickerTheme,
      ),
      timeFieldTheme: effectiveVariant.timeFieldTheme().merge(timeFieldTheme),
      wheelPickerTheme: effectiveVariant.wheelPickerTheme().merge(
        wheelPickerTheme,
      ),
      otpFieldTheme: effectiveVariant.otpFieldTheme().merge(otpFieldTheme),
      menubarTheme: effectiveVariant.menubarTheme().merge(menubarTheme),
      dividerTheme: effectiveVariant.dividerTheme().merge(dividerTheme),
      stepperTheme: effectiveVariant.stepperTheme().merge(stepperTheme),
      toasterTheme: effectiveVariant.toasterTheme().merge(toasterTheme),
      textareaTheme: effectiveVariant.textareaTheme().merge(textareaTheme),
      defaultKeyboardToolbarTheme: effectiveVariant
          .defaultKeyboardToolbarTheme()
          .merge(defaultKeyboardToolbarTheme),
      skeletonTheme: effectiveVariant.skeletonTheme().merge(skeletonTheme),
      kbdTheme: effectiveVariant.kbdTheme().merge(kbdTheme),
      glassTheme: effectiveVariant.glassTheme().merge(glassTheme),
      appBarTheme: effectiveVariant.appBarTheme().merge(appBarTheme),
      floatingActionButtonTheme: effectiveVariant
          .floatingActionButtonTheme()
          .merge(floatingActionButtonTheme),
      navigationBarTheme: effectiveVariant.navigationBarTheme().merge(
        navigationBarTheme,
      ),
      navigationMenuTheme: effectiveVariant.navigationMenuTheme().merge(
        navigationMenuTheme,
      ),
      navigationRailTheme: effectiveVariant.navigationRailTheme().merge(
        navigationRailTheme,
      ),
      bottomNavigationBarTheme: effectiveVariant
          .bottomNavigationBarTheme()
          .merge(bottomNavigationBarTheme),
      chipTheme: effectiveVariant.chipTheme().merge(chipTheme),
      listSectionTheme: effectiveVariant.listSectionTheme().merge(
        listSectionTheme,
      ),
      listTileTheme: effectiveVariant.listTileTheme().merge(listTileTheme),
      chatBubbleTheme: effectiveVariant.chatBubbleTheme().merge(
        chatBubbleTheme,
      ),
      chatListTheme: effectiveVariant.chatListTheme().merge(chatListTheme),
      streamingTextTheme: effectiveVariant.streamingTextTheme().merge(
        streamingTextTheme,
      ),
      markdownTheme: effectiveVariant.markdownTheme().merge(markdownTheme),
      swipeActionsTheme: effectiveVariant.swipeActionsTheme().merge(
        swipeActionsTheme,
      ),
      indicatorBadgeTheme: effectiveVariant.indicatorBadgeTheme().merge(
        indicatorBadgeTheme,
      ),
      iconTileTheme: effectiveVariant.iconTileTheme().merge(iconTileTheme),
      phosphorIconTheme: effectiveVariant.phosphorIconTheme().merge(
        phosphorIconTheme,
      ),
      timelineTheme: effectiveVariant.timelineTheme().merge(timelineTheme),
      chartTheme: effectiveVariant.chartTheme().merge(chartTheme),
      boardTheme: effectiveVariant.boardTheme().merge(boardTheme),
      layoutTheme: effectiveVariant.layoutTheme().merge(layoutTheme),
      scrollAreaTheme: effectiveVariant.scrollAreaTheme().merge(
        scrollAreaTheme,
      ),
      spinnerTheme: effectiveVariant.spinnerTheme().merge(spinnerTheme),
      toggleTheme: effectiveVariant.toggleTheme().merge(toggleTheme),
      outlineToggleTheme: effectiveVariant.outlineToggleTheme().merge(
        outlineToggleTheme,
      ),
      emptyTheme: effectiveVariant.emptyTheme().merge(emptyTheme),
      paginationTheme: effectiveVariant.paginationTheme().merge(
        paginationTheme,
      ),
      collapsibleTheme: effectiveVariant.collapsibleTheme().merge(
        collapsibleTheme,
      ),
      commandTheme: effectiveVariant.commandTheme().merge(commandTheme),
      sidebarTheme: effectiveVariant.sidebarTheme().merge(sidebarTheme),
      variant: effectiveVariant,
    );
  }

  const UnaThemeData._internal({
    required _ThemeInputs inputs,
    required super.colorScheme,
    required super.brightness,
    required super.primaryButtonTheme,
    required super.secondaryButtonTheme,
    required super.destructiveButtonTheme,
    required super.outlineButtonTheme,
    required super.ghostButtonTheme,
    required super.linkButtonTheme,
    required super.glassButtonTheme,
    required super.primaryBadgeTheme,
    required super.secondaryBadgeTheme,
    required super.destructiveBadgeTheme,
    required super.outlineBadgeTheme,
    required super.breadcrumbTheme,
    required super.radius,
    required super.avatarTheme,
    required super.buttonSizesTheme,
    required super.tooltipTheme,
    required super.popoverTheme,
    required super.decoration,
    required super.textTheme,
    required super.disabledOpacity,
    required super.haptics,
    required super.liquidGlass,
    required super.selectTheme,
    required super.selectOptionTheme,
    required super.cardTheme,
    required super.carouselTheme,
    required super.switchTheme,
    required super.checkboxTheme,
    required super.textFieldTheme,
    required super.textSelectionTheme,
    required super.radioTheme,
    required super.toastTheme,
    required super.breakpoints,
    required super.primaryAlertTheme,
    required super.destructiveAlertTheme,
    required super.primaryDialogTheme,
    required super.alertDialogTheme,
    required super.sliderTheme,
    required super.sheetTheme,
    required super.actionSheetTheme,
    required super.progressBarTheme,
    required super.refreshIndicatorTheme,
    required super.accordionTheme,
    required super.tableTheme,
    required super.resizableTheme,
    required super.disableSecondaryBorder,
    required super.tabsTheme,
    required super.contextMenuTheme,
    required super.calendarTheme,
    required super.datePickerTheme,
    required super.timePickerTheme,
    required super.timeFieldTheme,
    required super.wheelPickerTheme,
    required super.otpFieldTheme,
    required super.menubarTheme,
    required super.dividerTheme,
    required super.stepperTheme,
    required super.toasterTheme,
    required super.textareaTheme,
    required super.defaultKeyboardToolbarTheme,
    required super.skeletonTheme,
    required super.kbdTheme,
    required super.glassTheme,
    required super.appBarTheme,
    required super.floatingActionButtonTheme,
    required super.navigationBarTheme,
    required super.navigationMenuTheme,
    required super.navigationRailTheme,
    required super.bottomNavigationBarTheme,
    required super.chipTheme,
    required super.listSectionTheme,
    required super.listTileTheme,
    required super.chatBubbleTheme,
    required super.chatListTheme,
    required super.streamingTextTheme,
    required super.markdownTheme,
    required super.swipeActionsTheme,
    required super.indicatorBadgeTheme,
    required super.iconTileTheme,
    required super.phosphorIconTheme,
    required super.timelineTheme,
    required super.chartTheme,
    required super.boardTheme,
    required super.layoutTheme,
    required super.scrollAreaTheme,
    required super.spinnerTheme,
    required super.toggleTheme,
    required super.outlineToggleTheme,
    required super.emptyTheme,
    required super.paginationTheme,
    required super.collapsibleTheme,
    required super.commandTheme,
    required super.sidebarTheme,
    required super.variant,
  }) : _inputs = inputs;

  /// What the caller passed to the factory, so [copyWith] can derive the
  /// theme again instead of copying already-resolved component themes.
  @ignore
  final _ThemeInputs _inputs;

  /// Creates a copy of this theme with the given inputs replaced.
  ///
  /// This runs the [UnaThemeData] factory again, from the inputs this theme
  /// was built from with the given ones replacing them. So
  /// `copyWith(radius: ...)`, `copyWith(colorScheme: ...)`,
  /// `copyWith(style: ...)` or `copyWith(disableSecondaryBorder: true)`
  /// re-derive every component theme. Component themes passed here are merged
  /// over the derived ones, exactly as in the factory.
  @override
  UnaThemeData copyWith({
    UnaColorScheme? colorScheme,
    Brightness? brightness,
    UnaButtonTheme? primaryButtonTheme,
    UnaButtonTheme? secondaryButtonTheme,
    UnaButtonTheme? destructiveButtonTheme,
    UnaButtonTheme? outlineButtonTheme,
    UnaButtonTheme? ghostButtonTheme,
    UnaButtonTheme? linkButtonTheme,
    UnaButtonTheme? glassButtonTheme,
    UnaBadgeTheme? primaryBadgeTheme,
    UnaBadgeTheme? secondaryBadgeTheme,
    UnaBadgeTheme? destructiveBadgeTheme,
    UnaBadgeTheme? outlineBadgeTheme,
    UnaBreadcrumbTheme? breadcrumbTheme,
    BorderRadius? radius,
    UnaAvatarTheme? avatarTheme,
    UnaButtonSizesTheme? buttonSizesTheme,
    UnaTooltipTheme? tooltipTheme,
    UnaPopoverTheme? popoverTheme,
    UnaDecoration? decoration,
    UnaTextTheme? textTheme,
    double? disabledOpacity,
    bool? haptics,
    LiquidGlassTheme? liquidGlass,
    UnaSelectTheme? selectTheme,
    UnaSelectOptionTheme? selectOptionTheme,
    UnaCardTheme? cardTheme,
    UnaCarouselTheme? carouselTheme,
    UnaSwitchTheme? switchTheme,
    UnaCheckboxTheme? checkboxTheme,
    UnaTextFieldTheme? textFieldTheme,
    UnaTextSelectionTheme? textSelectionTheme,
    UnaRadioTheme? radioTheme,
    UnaToastTheme? toastTheme,
    Breakpoints? breakpoints,
    UnaAlertTheme? primaryAlertTheme,
    UnaAlertTheme? destructiveAlertTheme,
    UnaDialogTheme? primaryDialogTheme,
    UnaDialogTheme? alertDialogTheme,
    UnaSliderTheme? sliderTheme,
    UnaSheetTheme? sheetTheme,
    UnaActionSheetTheme? actionSheetTheme,
    UnaProgressBarTheme? progressBarTheme,
    UnaRefreshIndicatorTheme? refreshIndicatorTheme,
    UnaAccordionTheme? accordionTheme,
    UnaTableTheme? tableTheme,
    UnaResizableTheme? resizableTheme,
    bool? disableSecondaryBorder,
    UnaTabsTheme? tabsTheme,
    UnaSkeletonTheme? skeletonTheme,
    UnaKbdTheme? kbdTheme,
    UnaGlassTheme? glassTheme,
    UnaAppBarTheme? appBarTheme,
    UnaFloatingActionButtonTheme? floatingActionButtonTheme,
    UnaNavigationBarTheme? navigationBarTheme,
    UnaNavigationMenuTheme? navigationMenuTheme,
    UnaNavigationRailTheme? navigationRailTheme,
    UnaBottomNavigationBarTheme? bottomNavigationBarTheme,
    UnaChipTheme? chipTheme,
    UnaListSectionTheme? listSectionTheme,
    UnaListTileTheme? listTileTheme,
    UnaChatBubbleTheme? chatBubbleTheme,
    UnaChatListTheme? chatListTheme,
    UnaStreamingTextTheme? streamingTextTheme,
    UnaMarkdownTheme? markdownTheme,
    UnaSwipeActionsTheme? swipeActionsTheme,
    UnaIndicatorBadgeTheme? indicatorBadgeTheme,
    UnaIconTileTheme? iconTileTheme,
    PhosphorIconTheme? phosphorIconTheme,
    UnaTimelineTheme? timelineTheme,
    UnaChartTheme? chartTheme,
    UnaBoardTheme? boardTheme,
    LayoutTheme? layoutTheme,
    UnaScrollAreaTheme? scrollAreaTheme,
    UnaSpinnerTheme? spinnerTheme,
    UnaToggleTheme? toggleTheme,
    UnaToggleTheme? outlineToggleTheme,
    UnaEmptyTheme? emptyTheme,
    UnaPaginationTheme? paginationTheme,
    UnaCollapsibleTheme? collapsibleTheme,
    UnaCommandTheme? commandTheme,
    UnaSidebarTheme? sidebarTheme,
    UnaThemeVariant? variant,
    UnaContextMenuTheme? contextMenuTheme,
    UnaCalendarTheme? calendarTheme,
    UnaDatePickerTheme? datePickerTheme,
    UnaTimePickerTheme? timePickerTheme,
    UnaTimeFieldTheme? timeFieldTheme,
    UnaWheelPickerTheme? wheelPickerTheme,
    UnaOtpFieldTheme? otpFieldTheme,
    UnaMenubarTheme? menubarTheme,
    UnaDividerTheme? dividerTheme,
    UnaStepperTheme? stepperTheme,
    UnaToasterTheme? toasterTheme,
    UnaTextareaTheme? textareaTheme,
    UnaDefaultKeyboardToolbarTheme? defaultKeyboardToolbarTheme,
    StyleTokens? style,
    FormFactor? formFactor,
    Spacing? spacing,
    UnaColorScheme? menuColorScheme,
    bool? menuTranslucent,
    UnaMenuAccent? menuAccent,
    Motion? motion,
    UnaChartPalette? chartPalette,
  }) {
    final i = _inputs;
    return UnaThemeData(
      colorScheme: colorScheme ?? i.colorScheme,
      brightness: brightness ?? i.brightness,
      primaryButtonTheme: primaryButtonTheme ?? i.primaryButtonTheme,
      secondaryButtonTheme: secondaryButtonTheme ?? i.secondaryButtonTheme,
      destructiveButtonTheme:
          destructiveButtonTheme ?? i.destructiveButtonTheme,
      outlineButtonTheme: outlineButtonTheme ?? i.outlineButtonTheme,
      ghostButtonTheme: ghostButtonTheme ?? i.ghostButtonTheme,
      linkButtonTheme: linkButtonTheme ?? i.linkButtonTheme,
      glassButtonTheme: glassButtonTheme ?? i.glassButtonTheme,
      primaryBadgeTheme: primaryBadgeTheme ?? i.primaryBadgeTheme,
      secondaryBadgeTheme: secondaryBadgeTheme ?? i.secondaryBadgeTheme,
      destructiveBadgeTheme: destructiveBadgeTheme ?? i.destructiveBadgeTheme,
      outlineBadgeTheme: outlineBadgeTheme ?? i.outlineBadgeTheme,
      breadcrumbTheme: breadcrumbTheme ?? i.breadcrumbTheme,
      radius: radius ?? i.radius,
      avatarTheme: avatarTheme ?? i.avatarTheme,
      buttonSizesTheme: buttonSizesTheme ?? i.buttonSizesTheme,
      tooltipTheme: tooltipTheme ?? i.tooltipTheme,
      popoverTheme: popoverTheme ?? i.popoverTheme,
      decoration: decoration ?? i.decoration,
      textTheme: textTheme ?? i.textTheme,
      disabledOpacity: disabledOpacity ?? i.disabledOpacity,
      haptics: haptics ?? i.haptics,
      liquidGlass: liquidGlass ?? i.liquidGlass,
      selectTheme: selectTheme ?? i.selectTheme,
      selectOptionTheme: selectOptionTheme ?? i.selectOptionTheme,
      cardTheme: cardTheme ?? i.cardTheme,
      carouselTheme: carouselTheme ?? i.carouselTheme,
      switchTheme: switchTheme ?? i.switchTheme,
      checkboxTheme: checkboxTheme ?? i.checkboxTheme,
      textFieldTheme: textFieldTheme ?? i.textFieldTheme,
      textSelectionTheme: textSelectionTheme ?? i.textSelectionTheme,
      radioTheme: radioTheme ?? i.radioTheme,
      toastTheme: toastTheme ?? i.toastTheme,
      breakpoints: breakpoints ?? i.breakpoints,
      primaryAlertTheme: primaryAlertTheme ?? i.primaryAlertTheme,
      destructiveAlertTheme: destructiveAlertTheme ?? i.destructiveAlertTheme,
      primaryDialogTheme: primaryDialogTheme ?? i.primaryDialogTheme,
      alertDialogTheme: alertDialogTheme ?? i.alertDialogTheme,
      sliderTheme: sliderTheme ?? i.sliderTheme,
      sheetTheme: sheetTheme ?? i.sheetTheme,
      actionSheetTheme: actionSheetTheme ?? i.actionSheetTheme,
      progressBarTheme: progressBarTheme ?? i.progressBarTheme,
      refreshIndicatorTheme: refreshIndicatorTheme ?? i.refreshIndicatorTheme,
      accordionTheme: accordionTheme ?? i.accordionTheme,
      tableTheme: tableTheme ?? i.tableTheme,
      resizableTheme: resizableTheme ?? i.resizableTheme,
      disableSecondaryBorder:
          disableSecondaryBorder ?? i.disableSecondaryBorder,
      tabsTheme: tabsTheme ?? i.tabsTheme,
      skeletonTheme: skeletonTheme ?? i.skeletonTheme,
      kbdTheme: kbdTheme ?? i.kbdTheme,
      glassTheme: glassTheme ?? i.glassTheme,
      appBarTheme: appBarTheme ?? i.appBarTheme,
      floatingActionButtonTheme:
          floatingActionButtonTheme ?? i.floatingActionButtonTheme,
      navigationBarTheme: navigationBarTheme ?? i.navigationBarTheme,
      navigationMenuTheme: navigationMenuTheme ?? i.navigationMenuTheme,
      navigationRailTheme: navigationRailTheme ?? i.navigationRailTheme,
      bottomNavigationBarTheme:
          bottomNavigationBarTheme ?? i.bottomNavigationBarTheme,
      chipTheme: chipTheme ?? i.chipTheme,
      listSectionTheme: listSectionTheme ?? i.listSectionTheme,
      listTileTheme: listTileTheme ?? i.listTileTheme,
      chatBubbleTheme: chatBubbleTheme ?? i.chatBubbleTheme,
      chatListTheme: chatListTheme ?? i.chatListTheme,
      streamingTextTheme: streamingTextTheme ?? i.streamingTextTheme,
      markdownTheme: markdownTheme ?? i.markdownTheme,
      swipeActionsTheme: swipeActionsTheme ?? i.swipeActionsTheme,
      indicatorBadgeTheme: indicatorBadgeTheme ?? i.indicatorBadgeTheme,
      iconTileTheme: iconTileTheme ?? i.iconTileTheme,
      phosphorIconTheme: phosphorIconTheme ?? i.phosphorIconTheme,
      timelineTheme: timelineTheme ?? i.timelineTheme,
      chartTheme: chartTheme ?? i.chartTheme,
      boardTheme: boardTheme ?? i.boardTheme,
      layoutTheme: layoutTheme ?? i.layoutTheme,
      scrollAreaTheme: scrollAreaTheme ?? i.scrollAreaTheme,
      spinnerTheme: spinnerTheme ?? i.spinnerTheme,
      toggleTheme: toggleTheme ?? i.toggleTheme,
      outlineToggleTheme: outlineToggleTheme ?? i.outlineToggleTheme,
      emptyTheme: emptyTheme ?? i.emptyTheme,
      paginationTheme: paginationTheme ?? i.paginationTheme,
      collapsibleTheme: collapsibleTheme ?? i.collapsibleTheme,
      commandTheme: commandTheme ?? i.commandTheme,
      sidebarTheme: sidebarTheme ?? i.sidebarTheme,
      variant: variant ?? i.variant,
      contextMenuTheme: contextMenuTheme ?? i.contextMenuTheme,
      calendarTheme: calendarTheme ?? i.calendarTheme,
      datePickerTheme: datePickerTheme ?? i.datePickerTheme,
      timePickerTheme: timePickerTheme ?? i.timePickerTheme,
      timeFieldTheme: timeFieldTheme ?? i.timeFieldTheme,
      wheelPickerTheme: wheelPickerTheme ?? i.wheelPickerTheme,
      otpFieldTheme: otpFieldTheme ?? i.otpFieldTheme,
      menubarTheme: menubarTheme ?? i.menubarTheme,
      dividerTheme: dividerTheme ?? i.dividerTheme,
      stepperTheme: stepperTheme ?? i.stepperTheme,
      toasterTheme: toasterTheme ?? i.toasterTheme,
      textareaTheme: textareaTheme ?? i.textareaTheme,
      defaultKeyboardToolbarTheme:
          defaultKeyboardToolbarTheme ?? i.defaultKeyboardToolbarTheme,
      style: style ?? i.style,
      formFactor: formFactor ?? i.formFactor,
      spacing: spacing ?? i.spacing,
      menuColorScheme: menuColorScheme ?? i.menuColorScheme,
      menuTranslucent: menuTranslucent ?? i.menuTranslucent,
      menuAccent: menuAccent ?? i.menuAccent,
      motion: motion ?? i.motion,
      chartPalette: chartPalette ?? i.chartPalette,
    );
  }

  /// The corner-radius scale derived from [radius].
  ///
  /// [radius] is the `md` step — what buttons and inputs use — and the other
  /// steps scale from it, so one setting keeps cards, dialogs and menu rows in
  /// proportion.
  Radii get radii => variant.radii;

  /// [radius] for a rounded surface no component theme covers (a stat
  /// tile, an icon tile, a board card), or square corners under a style
  /// whose surfaces are square (`sharp`, whose `cardRadius` is
  /// [RadiusToken.none]).
  BorderRadius cornerRadius(BorderRadius radius) =>
      style.cardRadius == RadiusToken.none ? BorderRadius.zero : radius;

  /// The style's metrics for this theme's [formFactor]. Components read
  /// this.
  ///
  /// It is not what the theme was created with on a phone: to carry a style
  /// over to another theme, pass [baseStyle].
  StyleTokens get style => variant.style;

  /// The style this theme was created with, before [formFactor] picked a set
  /// of metrics from it. `UnaThemeData(style: other.baseStyle)` reproduces
  /// `other`'s style on either form factor; `other.style` would bake a
  /// phone's metrics in as the desktop ones.
  StyleTokens get baseStyle => variant.baseStyle;

  /// A button decoration with [radius] corners whose focus ring follows the
  /// same curve.
  ///
  /// Pass it to a `UnaButton` or `UnaIconButton` to reshape one — a pill
  /// "Follow", a square icon button — without the ring staying behind as a
  /// rounded rectangle:
  ///
  /// ```dart
  /// UnaButton.outline(
  ///   style: UnaButtonTheme(
  ///     decoration: theme.buttonDecoration(radius: theme.radii.full),
  ///   ),
  ///   onPressed: _follow,
  ///   child: const Text('Follow'),
  /// )
  /// ```
  UnaDecoration buttonDecoration({required BorderRadius radius}) {
    final themeVariant = variant;
    return UnaDecoration(
      border: UnaBorder(borderRadius: radius),
      secondaryFocusedBorder:
          themeVariant is DefaultThemeVariant && !disableSecondaryBorder
          ? themeVariant.ringFor(radius)
          : null,
    );
  }

  /// The class of screen this theme's metrics are for.
  FormFactor get formFactor => variant.formFactor;

  /// The motion vocabulary of this theme: its style's, or the one passed to
  /// the factory.
  ///
  /// Components read it through `Motion.of(context)`, which also honours the
  /// platform's reduced-motion setting.
  Motion get motion => variant.style.motion;

  /// This theme laid out for [formFactor].
  ///
  /// Returns this theme when it already is, and otherwise rebuilds every
  /// component theme from the style's other set of metrics. The result is
  /// cached, so `UnaApp` can call this on every build.
  UnaThemeData withFormFactor(FormFactor formFactor) {
    if (formFactor == this.formFactor) return this;
    return _formFactorCache[this] ??= copyWith(formFactor: formFactor);
  }

  static final _formFactorCache = Expando<UnaThemeData>();

  /// The spacing scale every padding and gap is a multiple of.
  ///
  /// Call it to convert steps to logical pixels: `theme.spacing(6)` is `24`
  /// with the default step. See `Gap` and `UnaPadding` for laying out
  /// against the scale directly.
  Spacing get spacing => variant.spacing;

  /// Linearly interpolates between [a] and [b] by [t].
  static UnaThemeData? lerp(
    UnaThemeData? a,
    UnaThemeData? b,
    double t,
  ) => _$UnaThemeData.lerp(a, b, t);
}

/// Whether [color] reads as a light or a dark background, by the same rule
/// as Material's `ThemeData.estimateBrightnessForColor`.
Brightness _brightnessOf(Color color) {
  final luminance = color.computeLuminance();
  return (luminance + 0.05) * (luminance + 0.05) > 0.15
      ? Brightness.light
      : Brightness.dark;
}

/// The arguments a [UnaThemeData] was created with.
@immutable
final class _ThemeInputs {
  const _ThemeInputs({
    this.colorScheme,
    this.brightness,
    this.primaryButtonTheme,
    this.secondaryButtonTheme,
    this.destructiveButtonTheme,
    this.outlineButtonTheme,
    this.ghostButtonTheme,
    this.linkButtonTheme,
    this.glassButtonTheme,
    this.primaryBadgeTheme,
    this.secondaryBadgeTheme,
    this.destructiveBadgeTheme,
    this.outlineBadgeTheme,
    this.breadcrumbTheme,
    this.radius,
    this.avatarTheme,
    this.buttonSizesTheme,
    this.tooltipTheme,
    this.popoverTheme,
    this.decoration,
    this.textTheme,
    this.disabledOpacity,
    this.haptics,
    this.liquidGlass,
    this.selectTheme,
    this.selectOptionTheme,
    this.cardTheme,
    this.carouselTheme,
    this.switchTheme,
    this.checkboxTheme,
    this.textFieldTheme,
    this.textSelectionTheme,
    this.radioTheme,
    this.toastTheme,
    this.breakpoints,
    this.primaryAlertTheme,
    this.destructiveAlertTheme,
    this.primaryDialogTheme,
    this.alertDialogTheme,
    this.sliderTheme,
    this.sheetTheme,
    this.actionSheetTheme,
    this.progressBarTheme,
    this.refreshIndicatorTheme,
    this.accordionTheme,
    this.tableTheme,
    this.resizableTheme,
    this.disableSecondaryBorder,
    this.tabsTheme,
    this.skeletonTheme,
    this.kbdTheme,
    this.glassTheme,
    this.appBarTheme,
    this.floatingActionButtonTheme,
    this.navigationBarTheme,
    this.navigationMenuTheme,
    this.navigationRailTheme,
    this.bottomNavigationBarTheme,
    this.chipTheme,
    this.listSectionTheme,
    this.listTileTheme,
    this.chatBubbleTheme,
    this.chatListTheme,
    this.streamingTextTheme,
    this.markdownTheme,
    this.swipeActionsTheme,
    this.indicatorBadgeTheme,
    this.iconTileTheme,
    this.phosphorIconTheme,
    this.timelineTheme,
    this.chartTheme,
    this.boardTheme,
    this.layoutTheme,
    this.scrollAreaTheme,
    this.spinnerTheme,
    this.toggleTheme,
    this.outlineToggleTheme,
    this.emptyTheme,
    this.paginationTheme,
    this.collapsibleTheme,
    this.commandTheme,
    this.sidebarTheme,
    this.variant,
    this.contextMenuTheme,
    this.calendarTheme,
    this.datePickerTheme,
    this.timePickerTheme,
    this.timeFieldTheme,
    this.wheelPickerTheme,
    this.otpFieldTheme,
    this.menubarTheme,
    this.dividerTheme,
    this.stepperTheme,
    this.toasterTheme,
    this.textareaTheme,
    this.defaultKeyboardToolbarTheme,
    this.style,
    this.formFactor,
    this.spacing,
    this.menuColorScheme,
    this.menuTranslucent,
    this.menuAccent,
    this.motion,
    this.chartPalette,
  });

  final UnaColorScheme? colorScheme;
  final Brightness? brightness;
  final UnaButtonTheme? primaryButtonTheme;
  final UnaButtonTheme? secondaryButtonTheme;
  final UnaButtonTheme? destructiveButtonTheme;
  final UnaButtonTheme? outlineButtonTheme;
  final UnaButtonTheme? ghostButtonTheme;
  final UnaButtonTheme? linkButtonTheme;
  final UnaButtonTheme? glassButtonTheme;
  final UnaBadgeTheme? primaryBadgeTheme;
  final UnaBadgeTheme? secondaryBadgeTheme;
  final UnaBadgeTheme? destructiveBadgeTheme;
  final UnaBadgeTheme? outlineBadgeTheme;
  final UnaBreadcrumbTheme? breadcrumbTheme;
  final BorderRadius? radius;
  final UnaAvatarTheme? avatarTheme;
  final UnaButtonSizesTheme? buttonSizesTheme;
  final UnaTooltipTheme? tooltipTheme;
  final UnaPopoverTheme? popoverTheme;
  final UnaDecoration? decoration;
  final UnaTextTheme? textTheme;
  final double? disabledOpacity;
  final bool? haptics;
  final LiquidGlassTheme? liquidGlass;
  final UnaSelectTheme? selectTheme;
  final UnaSelectOptionTheme? selectOptionTheme;
  final UnaCardTheme? cardTheme;
  final UnaCarouselTheme? carouselTheme;
  final UnaSwitchTheme? switchTheme;
  final UnaCheckboxTheme? checkboxTheme;
  final UnaTextFieldTheme? textFieldTheme;
  final UnaTextSelectionTheme? textSelectionTheme;
  final UnaRadioTheme? radioTheme;
  final UnaToastTheme? toastTheme;
  final Breakpoints? breakpoints;
  final UnaAlertTheme? primaryAlertTheme;
  final UnaAlertTheme? destructiveAlertTheme;
  final UnaDialogTheme? primaryDialogTheme;
  final UnaDialogTheme? alertDialogTheme;
  final UnaSliderTheme? sliderTheme;
  final UnaSheetTheme? sheetTheme;
  final UnaActionSheetTheme? actionSheetTheme;
  final UnaProgressBarTheme? progressBarTheme;
  final UnaRefreshIndicatorTheme? refreshIndicatorTheme;
  final UnaAccordionTheme? accordionTheme;
  final UnaTableTheme? tableTheme;
  final UnaResizableTheme? resizableTheme;
  final bool? disableSecondaryBorder;
  final UnaTabsTheme? tabsTheme;
  final UnaSkeletonTheme? skeletonTheme;
  final UnaKbdTheme? kbdTheme;
  final UnaGlassTheme? glassTheme;
  final UnaAppBarTheme? appBarTheme;
  final UnaFloatingActionButtonTheme? floatingActionButtonTheme;
  final UnaNavigationBarTheme? navigationBarTheme;
  final UnaNavigationMenuTheme? navigationMenuTheme;
  final UnaNavigationRailTheme? navigationRailTheme;
  final UnaBottomNavigationBarTheme? bottomNavigationBarTheme;
  final UnaChipTheme? chipTheme;
  final UnaListSectionTheme? listSectionTheme;
  final UnaListTileTheme? listTileTheme;
  final UnaChatBubbleTheme? chatBubbleTheme;
  final UnaChatListTheme? chatListTheme;
  final UnaStreamingTextTheme? streamingTextTheme;
  final UnaMarkdownTheme? markdownTheme;
  final UnaSwipeActionsTheme? swipeActionsTheme;
  final UnaIndicatorBadgeTheme? indicatorBadgeTheme;
  final UnaIconTileTheme? iconTileTheme;
  final PhosphorIconTheme? phosphorIconTheme;
  final UnaTimelineTheme? timelineTheme;
  final UnaChartTheme? chartTheme;
  final UnaBoardTheme? boardTheme;
  final LayoutTheme? layoutTheme;
  final UnaScrollAreaTheme? scrollAreaTheme;
  final UnaSpinnerTheme? spinnerTheme;
  final UnaToggleTheme? toggleTheme;
  final UnaToggleTheme? outlineToggleTheme;
  final UnaEmptyTheme? emptyTheme;
  final UnaPaginationTheme? paginationTheme;
  final UnaCollapsibleTheme? collapsibleTheme;
  final UnaCommandTheme? commandTheme;
  final UnaSidebarTheme? sidebarTheme;
  final UnaThemeVariant? variant;
  final UnaContextMenuTheme? contextMenuTheme;
  final UnaCalendarTheme? calendarTheme;
  final UnaDatePickerTheme? datePickerTheme;
  final UnaTimePickerTheme? timePickerTheme;
  final UnaTimeFieldTheme? timeFieldTheme;
  final UnaWheelPickerTheme? wheelPickerTheme;
  final UnaOtpFieldTheme? otpFieldTheme;
  final UnaMenubarTheme? menubarTheme;
  final UnaDividerTheme? dividerTheme;
  final UnaStepperTheme? stepperTheme;
  final UnaToasterTheme? toasterTheme;
  final UnaTextareaTheme? textareaTheme;
  final UnaDefaultKeyboardToolbarTheme? defaultKeyboardToolbarTheme;
  final StyleTokens? style;
  final FormFactor? formFactor;
  final Spacing? spacing;
  final UnaColorScheme? menuColorScheme;
  final bool? menuTranslucent;
  final UnaMenuAccent? menuAccent;
  final Motion? motion;
  final UnaChartPalette? chartPalette;
}

/// [scheme] with its chart tokens taken from [palette] for [brightness].
UnaColorScheme _withChartPalette(
  UnaColorScheme scheme,
  UnaChartPalette palette,
  Brightness brightness,
) {
  final c = palette.tokensFor(brightness);
  return scheme.copyWith(
    chart1: c[0],
    chart2: c[1],
    chart3: c[2],
    chart4: c[3],
    chart5: c[4],
  );
}
