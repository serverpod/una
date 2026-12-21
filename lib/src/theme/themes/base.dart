import 'package:flutter/widgets.dart';
import 'package:una/src/liquid_glass/liquid_glass_theme.dart';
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
import 'package:una/src/theme/text_theme/theme.dart';
import 'package:una/src/utils/responsive.dart';

/// How strongly menus highlight their hovered row, shadcn's "Menu Accent".
///
/// It is a property of *menus*: the rows of a dropdown or context menu, a
/// menubar's menus and a select's options. The colour scheme is left as it
/// is — the reference implements "bold" by pointing `--accent` at
/// `--primary` in the theme, but there the accent is all but a menu colour.
/// Here it is also the soft wash behind a selected card or chip, an incoming
/// chat bubble and an icon tile, none of which a menu option should turn
/// into primary-coloured slabs.
enum UnaMenuAccent {
  /// The highlight the style defines: the scheme's accent pair, or a wash
  /// of the menu's foreground in a style with a
  /// [StyleTokens.menuHighlightOpacity].
  subtle,

  /// A filled row in the menu palette's primary pair.
  bold,
}

/// The resolved values of a theme: the colour scheme, the text theme, the
/// shared settings and one theme per component.
///
/// `UnaThemeData` is the only implementation. Its fields are documented here.
@immutable
abstract class BaseTheme {
  /// Creates a base theme with every value given.
  const BaseTheme({
    required this.colorScheme,
    required this.brightness,
    required this.primaryButtonTheme,
    required this.secondaryButtonTheme,
    required this.destructiveButtonTheme,
    required this.outlineButtonTheme,
    required this.ghostButtonTheme,
    required this.linkButtonTheme,
    required this.glassButtonTheme,
    required this.primaryBadgeTheme,
    required this.secondaryBadgeTheme,
    required this.destructiveBadgeTheme,
    required this.outlineBadgeTheme,
    required this.breadcrumbTheme,
    required this.radius,
    required this.avatarTheme,
    required this.buttonSizesTheme,
    required this.tooltipTheme,
    required this.popoverTheme,
    required this.decoration,
    required this.textTheme,
    required this.disabledOpacity,
    required this.haptics,
    required this.liquidGlass,
    required this.selectTheme,
    required this.selectOptionTheme,
    required this.cardTheme,
    required this.carouselTheme,
    required this.switchTheme,
    required this.checkboxTheme,
    required this.textFieldTheme,
    required this.textSelectionTheme,
    required this.radioTheme,
    required this.toastTheme,
    required this.breakpoints,
    required this.primaryAlertTheme,
    required this.destructiveAlertTheme,
    required this.primaryDialogTheme,
    required this.alertDialogTheme,
    required this.sliderTheme,
    required this.sheetTheme,
    required this.actionSheetTheme,
    required this.progressBarTheme,
    required this.refreshIndicatorTheme,
    required this.accordionTheme,
    required this.tableTheme,
    required this.resizableTheme,
    required this.disableSecondaryBorder,
    required this.tabsTheme,
    required this.contextMenuTheme,
    required this.calendarTheme,
    required this.datePickerTheme,
    required this.timePickerTheme,
    required this.timeFieldTheme,
    required this.wheelPickerTheme,
    required this.otpFieldTheme,
    required this.menubarTheme,
    required this.dividerTheme,
    required this.stepperTheme,
    required this.toasterTheme,
    required this.textareaTheme,
    required this.defaultKeyboardToolbarTheme,
    required this.skeletonTheme,
    required this.kbdTheme,
    required this.glassTheme,
    required this.appBarTheme,
    required this.floatingActionButtonTheme,
    required this.navigationBarTheme,
    required this.navigationMenuTheme,
    required this.navigationRailTheme,
    required this.bottomNavigationBarTheme,
    required this.chipTheme,
    required this.listSectionTheme,
    required this.listTileTheme,
    required this.chatBubbleTheme,
    required this.chatListTheme,
    required this.streamingTextTheme,
    required this.markdownTheme,
    required this.swipeActionsTheme,
    required this.indicatorBadgeTheme,
    required this.iconTileTheme,
    required this.phosphorIconTheme,
    required this.timelineTheme,
    required this.chartTheme,
    required this.boardTheme,
    required this.layoutTheme,
    required this.scrollAreaTheme,
    required this.spinnerTheme,
    required this.toggleTheme,
    required this.outlineToggleTheme,
    required this.emptyTheme,
    required this.paginationTheme,
    required this.collapsibleTheme,
    required this.commandTheme,
    required this.sidebarTheme,
    required this.variant,
  });

  /// The variant that produced the component theme defaults below.
  ///
  /// Stored so that `UnaThemeData.copyWith` re-derives from the same variant
  /// instead of silently falling back to the default one.
  final UnaThemeVariant variant;

  /// The theme of `UnaCommand`.
  final UnaCommandTheme commandTheme;

  /// The theme of `UnaSidebar` and its menu.
  final UnaSidebarTheme sidebarTheme;

  /// The theme of `UnaSkeleton`.
  final UnaSkeletonTheme skeletonTheme;

  /// The theme of `UnaKbd` keyboard keys.
  final UnaKbdTheme kbdTheme;

  /// The theme of the matching widget.
  final UnaGlassTheme glassTheme;

  /// The theme of the matching widget.
  final UnaAppBarTheme appBarTheme;

  /// The theme of `UnaFloatingActionButton`.
  final UnaFloatingActionButtonTheme floatingActionButtonTheme;

  /// The theme of the matching widget.
  final UnaNavigationBarTheme navigationBarTheme;

  /// The theme of `UnaNavigationMenu`.
  final UnaNavigationMenuTheme navigationMenuTheme;

  /// The theme of `UnaNavigationScaffold`'s rail layout.
  final UnaNavigationRailTheme navigationRailTheme;

  /// The theme of the matching widget.
  final UnaBottomNavigationBarTheme bottomNavigationBarTheme;

  /// The theme of the matching widget.
  final UnaChipTheme chipTheme;

  /// The theme of `UnaListSection`.
  final UnaListSectionTheme listSectionTheme;

  /// The theme of the matching widget.
  final UnaListTileTheme listTileTheme;

  /// The theme of the matching widget.
  final UnaChatBubbleTheme chatBubbleTheme;

  /// The theme of `UnaChatList`.
  final UnaChatListTheme chatListTheme;

  /// The theme of `UnaStreamingText`.
  final UnaStreamingTextTheme streamingTextTheme;

  /// The theme of `UnaMarkdown` (in the `una_markdown` package).
  final UnaMarkdownTheme markdownTheme;

  /// The theme of `UnaSwipeActions`.
  final UnaSwipeActionsTheme swipeActionsTheme;

  /// The theme of the matching widget.
  final UnaIndicatorBadgeTheme indicatorBadgeTheme;

  /// The theme of the matching widget.
  final UnaIconTileTheme iconTileTheme;

  /// The theme of `PhosphorIcon`: how an icon's line weight follows its
  /// size.
  final PhosphorIconTheme phosphorIconTheme;

  /// The theme of the matching widget.
  final UnaTimelineTheme timelineTheme;

  /// The theme of the charts.
  final UnaChartTheme chartTheme;

  /// The theme of `UnaBoard`.
  final UnaBoardTheme boardTheme;

  /// The theme of the matching widget.
  final LayoutTheme layoutTheme;

  /// The theme of `UnaScrollArea`.
  final UnaScrollAreaTheme scrollAreaTheme;

  /// The theme of `UnaSpinner`.
  final UnaSpinnerTheme spinnerTheme;

  /// The theme of `UnaToggle` in its default variant.
  final UnaToggleTheme toggleTheme;

  /// The theme of outline toggles, `UnaToggle.outline`.
  final UnaToggleTheme outlineToggleTheme;

  /// The theme of `UnaEmpty`.
  final UnaEmptyTheme emptyTheme;

  /// The theme of `UnaPagination`.
  final UnaPaginationTheme paginationTheme;

  /// The theme of `UnaCollapsible`.
  final UnaCollapsibleTheme collapsibleTheme;

  /// The colour tokens every component theme is built from.
  final UnaColorScheme colorScheme;

  /// Whether the theme is light or dark.
  final Brightness brightness;

  /// The theme of primary buttons, `UnaButton`'s default variant.
  final UnaButtonTheme primaryButtonTheme;

  /// The theme of secondary buttons, `UnaButton.secondary`.
  final UnaButtonTheme secondaryButtonTheme;

  /// The theme of destructive buttons, `UnaButton.destructive`.
  final UnaButtonTheme destructiveButtonTheme;

  /// The theme of outline buttons, `UnaButton.outline`.
  final UnaButtonTheme outlineButtonTheme;

  /// The theme of ghost buttons, `UnaButton.ghost`.
  final UnaButtonTheme ghostButtonTheme;

  /// The theme of link buttons, `UnaButton.link`.
  final UnaButtonTheme linkButtonTheme;

  /// The theme of glass buttons, `UnaButton.glass`: what is drawn on the
  /// glass. The glass itself is the theme's (`UnaGlassTheme`).
  final UnaButtonTheme glassButtonTheme;

  /// The theme of primary badges, `UnaBadge`'s default variant.
  final UnaBadgeTheme primaryBadgeTheme;

  /// The theme of secondary badges, `UnaBadge.secondary`.
  final UnaBadgeTheme secondaryBadgeTheme;

  /// The theme of destructive badges, `UnaBadge.destructive`.
  final UnaBadgeTheme destructiveBadgeTheme;

  /// The theme of outline badges, `UnaBadge.outline`.
  final UnaBadgeTheme outlineBadgeTheme;

  /// The theme of `UnaBreadcrumb`.
  final UnaBreadcrumbTheme breadcrumbTheme;

  /// The component radius, the `md` step of [Radii]. Defaults to 8.
  final BorderRadius radius;

  /// The theme of `UnaAvatar`.
  final UnaAvatarTheme avatarTheme;

  /// The metrics of each `UnaButton` size.
  final UnaButtonSizesTheme buttonSizesTheme;

  /// The theme of `UnaTooltip`.
  final UnaTooltipTheme tooltipTheme;

  /// The theme of `UnaPopover`.
  final UnaPopoverTheme popoverTheme;

  /// The default border and label styling of controls. Component decorations
  /// are merged over it.
  final UnaDecoration decoration;

  /// The text styles. These have the style's text roles applied, so they can
  /// differ from the text theme passed in.
  final UnaTextTheme textTheme;

  /// The opacity of disabled components. Defaults to 0.5.
  final double disabledOpacity;

  /// Whether controls give haptic feedback on a touch platform. Defaults to
  /// true; false silences every call made through `Haptics` below this
  /// theme.
  final bool haptics;

  /// Where components are drawn with Liquid Glass, and how.
  final LiquidGlassTheme liquidGlass;

  /// The theme of `UnaSelect`.
  final UnaSelectTheme selectTheme;

  /// The theme of `UnaSelectOption`, the rows of a select.
  final UnaSelectOptionTheme selectOptionTheme;

  /// The theme of `UnaCard`.
  final UnaCardTheme cardTheme;

  /// The theme of `UnaCarousel` and `UnaPageIndicator`.
  final UnaCarouselTheme carouselTheme;

  /// The theme of `UnaSwitch`.
  final UnaSwitchTheme switchTheme;

  /// The theme of `UnaCheckbox`.
  final UnaCheckboxTheme checkboxTheme;

  /// The theme of `UnaTextField`.
  final UnaTextFieldTheme textFieldTheme;

  /// The theme of text selection on touch: handles, toolbar, magnifier.
  final UnaTextSelectionTheme textSelectionTheme;

  /// The theme of `UnaRadio`.
  final UnaRadioTheme radioTheme;

  /// The theme of `UnaToast`.
  final UnaToastTheme toastTheme;

  /// The screen widths at which the layout changes.
  final Breakpoints breakpoints;

  /// The theme of default alerts, `UnaAlert`.
  final UnaAlertTheme primaryAlertTheme;

  /// The theme of destructive alerts, `UnaAlert.destructive`.
  final UnaAlertTheme destructiveAlertTheme;

  /// The theme of `UnaDialog`.
  final UnaDialogTheme primaryDialogTheme;

  /// The theme of alert dialogs, `UnaDialog.alert`.
  final UnaDialogTheme alertDialogTheme;

  /// The theme of `UnaSlider`.
  final UnaSliderTheme sliderTheme;

  /// The theme of `UnaSheet`.
  final UnaSheetTheme sheetTheme;

  /// The theme of `UnaActionSheet`.
  final UnaActionSheetTheme actionSheetTheme;

  /// The theme of `UnaProgressBar`.
  final UnaProgressBarTheme progressBarTheme;

  /// The theme of `UnaRefreshIndicator`.
  final UnaRefreshIndicatorTheme refreshIndicatorTheme;

  /// The theme of `UnaAccordion`.
  final UnaAccordionTheme accordionTheme;

  /// The theme of `UnaTable`.
  final UnaTableTheme tableTheme;

  /// The theme of `UnaResizablePanelGroup`.
  final UnaResizableTheme resizableTheme;

  /// Whether controls show focus without the outward ring. Defaults to false.
  ///
  /// When true, `UnaThemeData` uses
  /// `DefaultThemeNoSecondaryBorderVariant`.
  final bool disableSecondaryBorder;

  /// The theme of `UnaTabs`.
  final UnaTabsTheme tabsTheme;

  /// The theme of `UnaContextMenu`.
  final UnaContextMenuTheme contextMenuTheme;

  /// The theme of `UnaCalendar`.
  final UnaCalendarTheme calendarTheme;

  /// The theme of `UnaDatePicker`.
  final UnaDatePickerTheme datePickerTheme;

  /// The theme of `UnaTimePicker`.
  final UnaTimePickerTheme timePickerTheme;

  /// The theme of `UnaTimeField`.
  final UnaTimeFieldTheme timeFieldTheme;

  /// The theme of `UnaWheelPicker`.
  final UnaWheelPickerTheme wheelPickerTheme;

  /// The theme of `UnaOtpField`.
  final UnaOtpFieldTheme otpFieldTheme;

  /// The theme of `UnaMenubar`.
  final UnaMenubarTheme menubarTheme;

  /// The theme of `UnaDivider`.
  final UnaDividerTheme dividerTheme;

  /// The theme of `UnaStepper`.
  final UnaStepperTheme stepperTheme;

  /// The theme of `UnaToaster`.
  final UnaToasterTheme toasterTheme;

  /// The theme of `UnaTextarea`.
  final UnaTextareaTheme textareaTheme;

  /// The theme of `UnaDefaultKeyboardToolbar`.
  final UnaDefaultKeyboardToolbarTheme defaultKeyboardToolbarTheme;
}

/// Derives every component theme from one colour scheme, radius, text theme,
/// style and spacing scale.
///
/// A variant bakes its inputs into the themes it returns, so call [rebuild] to
/// change one of them. `UnaThemeData` calls the builder methods when it is
/// created, and an explicit component theme is merged over the result. See
/// `DefaultThemeVariant` and `DefaultThemeNoSecondaryBorderVariant`.
@immutable
abstract class UnaThemeVariant {
  /// The palette every component theme is built from.
  UnaColorScheme get colorScheme;

  /// The base ("md") radius the rest of the scale derives from.
  BorderRadius get radius;

  /// The already-merged text theme.
  UnaTextTheme get effectiveTextTheme;

  /// Returns a variant of the same kind with the given inputs replaced.
  ///
  /// A variant bakes its inputs into the component themes when it is
  /// constructed, so changing one of them means building a new variant.
  /// `UnaThemeData.copyWith` relies on this: without it, `copyWith(radius:)`
  /// on a theme that carries a variant would update the theme's `radius` field
  /// and leave every component at the old one.
  UnaThemeVariant rebuild({
    UnaColorScheme? colorScheme,
    BorderRadius? radius,
    UnaTextTheme? effectiveTextTheme,
    StyleTokens? style,
    FormFactor? formFactor,
    Spacing? spacing,
  });

  /// The shadcn/ui style this variant renders — the radius, focus-ring and
  /// label knobs that distinguish one style from another.
  StyleTokens get style;

  /// The style the variant was created with, before [formFactor] was
  /// applied. Defaults to [style] for a variant with one set of metrics.
  StyleTokens get baseStyle => style;

  /// The class of screen [style]'s metrics are for.
  FormFactor get formFactor => FormFactor.desktop;

  /// The corner-radius scale, derived from the variant's base radius.
  Radii get radii;

  /// The spacing scale every padding and gap is a multiple of.
  Spacing get spacing;

  /// Builds the theme of primary buttons, `UnaButton`'s default variant.
  UnaButtonTheme primaryButtonTheme();

  /// Builds the theme of secondary buttons, `UnaButton.secondary`.
  UnaButtonTheme secondaryButtonTheme();

  /// Builds the theme of destructive buttons, `UnaButton.destructive`.
  UnaButtonTheme destructiveButtonTheme();

  /// Builds the theme of outline buttons, `UnaButton.outline`.
  UnaButtonTheme outlineButtonTheme();

  /// Builds the theme of ghost buttons, `UnaButton.ghost`.
  UnaButtonTheme ghostButtonTheme();

  /// Builds the theme of link buttons, `UnaButton.link`.
  UnaButtonTheme linkButtonTheme();

  /// Builds the theme of glass buttons, `UnaButton.glass`.
  UnaButtonTheme glassButtonTheme();

  /// Builds the metrics of each `UnaButton` size.
  UnaButtonSizesTheme buttonSizesTheme();

  /// Builds the theme of primary badges, `UnaBadge`'s default variant.
  UnaBadgeTheme primaryBadgeTheme();

  /// Builds the theme of secondary badges, `UnaBadge.secondary`.
  UnaBadgeTheme secondaryBadgeTheme();

  /// Builds the theme of destructive badges, `UnaBadge.destructive`.
  UnaBadgeTheme destructiveBadgeTheme();

  /// Builds the theme of outline badges, `UnaBadge.outline`.
  UnaBadgeTheme outlineBadgeTheme();

  /// Builds the theme of `UnaAvatar`.
  UnaAvatarTheme avatarTheme();

  /// Builds the theme of `UnaBreadcrumb`.
  UnaBreadcrumbTheme breadcrumbTheme();

  /// Builds the theme of `UnaTooltip`.
  UnaTooltipTheme tooltipTheme();

  /// Builds the theme of `UnaPopover`.
  UnaPopoverTheme popoverTheme();

  /// Builds the default [UnaDecoration] of controls.
  UnaDecoration decorationTheme();

  /// Builds the text theme: [effectiveTextTheme] with the style's text roles
  /// applied to `small`, `muted`, `p`, `list` and `large`.
  UnaTextTheme textTheme();

  /// Builds the theme of `UnaSelect`.
  UnaSelectTheme selectTheme();

  /// Builds the theme of `UnaSelectOption`, the rows of a select.
  UnaSelectOptionTheme selectOptionTheme();

  /// Builds the theme of `UnaCard`.
  UnaCardTheme cardTheme();

  /// Builds the [UnaCarouselTheme].
  UnaCarouselTheme carouselTheme();

  /// Builds the theme of `UnaSwitch`.
  UnaSwitchTheme switchTheme();

  /// Builds the theme of `UnaCheckbox`.
  UnaCheckboxTheme checkboxTheme();

  /// Builds the theme of `UnaTextField`.
  UnaTextFieldTheme textFieldTheme();

  /// Builds the [UnaTextSelectionTheme].
  UnaTextSelectionTheme textSelectionTheme();

  /// Builds the theme of `UnaRadio`.
  UnaRadioTheme radioTheme();

  /// Builds the theme of `UnaToast`.
  UnaToastTheme toastTheme();

  /// Builds the theme of default alerts, `UnaAlert`.
  UnaAlertTheme primaryAlertTheme();

  /// Builds the theme of destructive alerts, `UnaAlert.destructive`.
  UnaAlertTheme destructiveAlertTheme();

  /// Builds the theme of `UnaDialog`.
  UnaDialogTheme primaryDialogTheme();

  /// Builds the theme of alert dialogs, `UnaDialog.alert`.
  UnaDialogTheme alertDialogTheme();

  /// Builds the theme of `UnaSlider`.
  UnaSliderTheme sliderTheme();

  /// Builds the theme of `UnaSheet`.
  UnaSheetTheme sheetTheme();

  /// Builds the [UnaActionSheetTheme].
  UnaActionSheetTheme actionSheetTheme();

  /// Builds the theme of `UnaProgressBar`.
  UnaProgressBarTheme progressBarTheme();

  /// Builds the [UnaRefreshIndicatorTheme].
  UnaRefreshIndicatorTheme refreshIndicatorTheme();

  /// Builds the theme of `UnaAccordion`.
  UnaAccordionTheme accordionTheme();

  /// Builds the theme of `UnaTable`.
  UnaTableTheme tableTheme();

  /// Builds the theme of `UnaResizablePanelGroup`.
  UnaResizableTheme resizableTheme();

  /// Builds the theme of `UnaTabs`.
  UnaTabsTheme tabsTheme();

  /// Builds the theme of `UnaContextMenu`.
  UnaContextMenuTheme contextMenuTheme();

  /// Builds the theme of `UnaCalendar`.
  UnaCalendarTheme calendarTheme();

  /// Builds the theme of `UnaDatePicker`.
  UnaDatePickerTheme datePickerTheme();

  /// Builds the theme of `UnaTimePicker`.
  UnaTimePickerTheme timePickerTheme();

  /// Builds the theme of `UnaTimeField`.
  UnaTimeFieldTheme timeFieldTheme();

  /// Builds the theme of `UnaWheelPicker`.
  UnaWheelPickerTheme wheelPickerTheme();

  /// Builds the theme of `UnaOtpField`.
  UnaOtpFieldTheme otpFieldTheme();

  /// Builds the theme of `UnaMenubar`.
  UnaMenubarTheme menubarTheme();

  /// Builds the theme of `UnaDivider`.
  UnaDividerTheme dividerTheme();

  /// Builds the theme of `UnaStepper`.
  UnaStepperTheme stepperTheme();

  /// Builds the theme of `UnaToaster`.
  UnaToasterTheme toasterTheme();

  /// Builds the theme of `UnaTextarea`.
  UnaTextareaTheme textareaTheme();

  /// Builds the theme of `UnaDefaultKeyboardToolbar`.
  UnaDefaultKeyboardToolbarTheme defaultKeyboardToolbarTheme();

  /// Builds the theme of `UnaCommand`.
  UnaCommandTheme commandTheme();

  /// Builds the theme of `UnaSkeleton`.
  UnaSkeletonTheme skeletonTheme();

  /// Builds the theme of `UnaKbd` keyboard keys.
  UnaKbdTheme kbdTheme();

  /// Builds the [UnaGlassTheme].
  UnaGlassTheme glassTheme();

  /// Builds the [UnaAppBarTheme].
  UnaAppBarTheme appBarTheme();

  /// Builds the [UnaFloatingActionButtonTheme].
  UnaFloatingActionButtonTheme floatingActionButtonTheme();

  /// Builds the [UnaNavigationBarTheme].
  UnaNavigationBarTheme navigationBarTheme();

  /// Builds the [UnaNavigationMenuTheme].
  UnaNavigationMenuTheme navigationMenuTheme();

  /// Builds the [UnaNavigationRailTheme].
  UnaNavigationRailTheme navigationRailTheme();

  /// Builds the [UnaBottomNavigationBarTheme].
  UnaBottomNavigationBarTheme bottomNavigationBarTheme();

  /// Builds the [UnaChipTheme].
  UnaChipTheme chipTheme();

  /// Builds the [UnaListSectionTheme].
  UnaListSectionTheme listSectionTheme();

  /// Builds the [UnaListTileTheme].
  UnaListTileTheme listTileTheme();

  /// Builds the [UnaChatBubbleTheme].
  UnaChatBubbleTheme chatBubbleTheme();

  /// Builds the [UnaChatListTheme].
  UnaChatListTheme chatListTheme();

  /// Builds the [UnaStreamingTextTheme].
  UnaStreamingTextTheme streamingTextTheme();

  /// Builds the [UnaMarkdownTheme].
  UnaMarkdownTheme markdownTheme();

  /// Builds the [UnaSwipeActionsTheme].
  UnaSwipeActionsTheme swipeActionsTheme();

  /// Builds the [UnaIndicatorBadgeTheme].
  UnaIndicatorBadgeTheme indicatorBadgeTheme();

  /// Builds the [UnaIconTileTheme].
  UnaIconTileTheme iconTileTheme();

  /// Builds the [PhosphorIconTheme].
  PhosphorIconTheme phosphorIconTheme();

  /// Builds the [UnaTimelineTheme].
  UnaTimelineTheme timelineTheme();

  /// Builds the [UnaChartTheme].
  UnaChartTheme chartTheme();

  /// Builds the [UnaBoardTheme].
  UnaBoardTheme boardTheme();

  /// Builds the [LayoutTheme].
  LayoutTheme layoutTheme();

  /// Builds the theme of `UnaScrollArea`.
  UnaScrollAreaTheme scrollAreaTheme();

  /// Builds the theme of `UnaSpinner`.
  UnaSpinnerTheme spinnerTheme();

  /// Builds the theme of `UnaToggle` in its default variant.
  UnaToggleTheme toggleTheme();

  /// Builds the theme of outline toggles, `UnaToggle.outline`.
  UnaToggleTheme outlineToggleTheme();

  /// Builds the theme of `UnaEmpty`.
  UnaEmptyTheme emptyTheme();

  /// Builds the theme of `UnaPagination`.
  UnaPaginationTheme paginationTheme();

  /// Builds the theme of `UnaCollapsible`.
  UnaCollapsibleTheme collapsibleTheme();

  /// Builds the theme of `UnaSidebar` and its menu.
  UnaSidebarTheme sidebarTheme();
}
