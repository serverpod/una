// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'data.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$UnaThemeData {
  bool get canMerge => true;

  static UnaThemeData? lerp(UnaThemeData? a, UnaThemeData? b, double t) {
    if (identical(a, b)) {
      return a;
    }

    if (a == null) {
      return t == 1.0 ? b : null;
    }

    if (b == null) {
      return t == 0.0 ? a : null;
    }

    return UnaThemeData(
      variant: t < 0.5 ? a.variant : b.variant,
      commandTheme: UnaCommandTheme.lerp(a.commandTheme, b.commandTheme, t)!,
      sidebarTheme: UnaSidebarTheme.lerp(a.sidebarTheme, b.sidebarTheme, t)!,
      skeletonTheme: UnaSkeletonTheme.lerp(
        a.skeletonTheme,
        b.skeletonTheme,
        t,
      )!,
      kbdTheme: UnaKbdTheme.lerp(a.kbdTheme, b.kbdTheme, t)!,
      glassTheme: UnaGlassTheme.lerp(a.glassTheme, b.glassTheme, t)!,
      appBarTheme: UnaAppBarTheme.lerp(a.appBarTheme, b.appBarTheme, t)!,
      floatingActionButtonTheme: UnaFloatingActionButtonTheme.lerp(
        a.floatingActionButtonTheme,
        b.floatingActionButtonTheme,
        t,
      )!,
      navigationBarTheme: UnaNavigationBarTheme.lerp(
        a.navigationBarTheme,
        b.navigationBarTheme,
        t,
      )!,
      navigationMenuTheme: UnaNavigationMenuTheme.lerp(
        a.navigationMenuTheme,
        b.navigationMenuTheme,
        t,
      )!,
      navigationRailTheme: UnaNavigationRailTheme.lerp(
        a.navigationRailTheme,
        b.navigationRailTheme,
        t,
      )!,
      bottomNavigationBarTheme: UnaBottomNavigationBarTheme.lerp(
        a.bottomNavigationBarTheme,
        b.bottomNavigationBarTheme,
        t,
      )!,
      chipTheme: UnaChipTheme.lerp(a.chipTheme, b.chipTheme, t)!,
      listSectionTheme: UnaListSectionTheme.lerp(
        a.listSectionTheme,
        b.listSectionTheme,
        t,
      )!,
      listTileTheme: UnaListTileTheme.lerp(
        a.listTileTheme,
        b.listTileTheme,
        t,
      )!,
      chatBubbleTheme: UnaChatBubbleTheme.lerp(
        a.chatBubbleTheme,
        b.chatBubbleTheme,
        t,
      )!,
      chatListTheme: UnaChatListTheme.lerp(
        a.chatListTheme,
        b.chatListTheme,
        t,
      )!,
      streamingTextTheme: UnaStreamingTextTheme.lerp(
        a.streamingTextTheme,
        b.streamingTextTheme,
        t,
      )!,
      markdownTheme: t < 0.5 ? a.markdownTheme : b.markdownTheme,
      swipeActionsTheme: UnaSwipeActionsTheme.lerp(
        a.swipeActionsTheme,
        b.swipeActionsTheme,
        t,
      )!,
      indicatorBadgeTheme: UnaIndicatorBadgeTheme.lerp(
        a.indicatorBadgeTheme,
        b.indicatorBadgeTheme,
        t,
      )!,
      iconTileTheme: UnaIconTileTheme.lerp(
        a.iconTileTheme,
        b.iconTileTheme,
        t,
      )!,
      phosphorIconTheme: PhosphorIconTheme.lerp(
        a.phosphorIconTheme,
        b.phosphorIconTheme,
        t,
      )!,
      timelineTheme: UnaTimelineTheme.lerp(
        a.timelineTheme,
        b.timelineTheme,
        t,
      )!,
      chartTheme: UnaChartTheme.lerp(a.chartTheme, b.chartTheme, t)!,
      boardTheme: UnaBoardTheme.lerp(a.boardTheme, b.boardTheme, t)!,
      layoutTheme: LayoutTheme.lerp(a.layoutTheme, b.layoutTheme, t)!,
      scrollAreaTheme: UnaScrollAreaTheme.lerp(
        a.scrollAreaTheme,
        b.scrollAreaTheme,
        t,
      )!,
      spinnerTheme: UnaSpinnerTheme.lerp(a.spinnerTheme, b.spinnerTheme, t)!,
      toggleTheme: UnaToggleTheme.lerp(a.toggleTheme, b.toggleTheme, t)!,
      outlineToggleTheme: UnaToggleTheme.lerp(
        a.outlineToggleTheme,
        b.outlineToggleTheme,
        t,
      )!,
      emptyTheme: UnaEmptyTheme.lerp(a.emptyTheme, b.emptyTheme, t)!,
      paginationTheme: UnaPaginationTheme.lerp(
        a.paginationTheme,
        b.paginationTheme,
        t,
      )!,
      collapsibleTheme: UnaCollapsibleTheme.lerp(
        a.collapsibleTheme,
        b.collapsibleTheme,
        t,
      )!,
      colorScheme: UnaColorScheme.lerp(a.colorScheme, b.colorScheme, t),
      brightness: t < 0.5 ? a.brightness : b.brightness,
      primaryButtonTheme: UnaButtonTheme.lerp(
        a.primaryButtonTheme,
        b.primaryButtonTheme,
        t,
      )!,
      secondaryButtonTheme: UnaButtonTheme.lerp(
        a.secondaryButtonTheme,
        b.secondaryButtonTheme,
        t,
      )!,
      destructiveButtonTheme: UnaButtonTheme.lerp(
        a.destructiveButtonTheme,
        b.destructiveButtonTheme,
        t,
      )!,
      outlineButtonTheme: UnaButtonTheme.lerp(
        a.outlineButtonTheme,
        b.outlineButtonTheme,
        t,
      )!,
      ghostButtonTheme: UnaButtonTheme.lerp(
        a.ghostButtonTheme,
        b.ghostButtonTheme,
        t,
      )!,
      linkButtonTheme: UnaButtonTheme.lerp(
        a.linkButtonTheme,
        b.linkButtonTheme,
        t,
      )!,
      glassButtonTheme: UnaButtonTheme.lerp(
        a.glassButtonTheme,
        b.glassButtonTheme,
        t,
      )!,
      primaryBadgeTheme: UnaBadgeTheme.lerp(
        a.primaryBadgeTheme,
        b.primaryBadgeTheme,
        t,
      )!,
      secondaryBadgeTheme: UnaBadgeTheme.lerp(
        a.secondaryBadgeTheme,
        b.secondaryBadgeTheme,
        t,
      )!,
      destructiveBadgeTheme: UnaBadgeTheme.lerp(
        a.destructiveBadgeTheme,
        b.destructiveBadgeTheme,
        t,
      )!,
      outlineBadgeTheme: UnaBadgeTheme.lerp(
        a.outlineBadgeTheme,
        b.outlineBadgeTheme,
        t,
      )!,
      breadcrumbTheme: UnaBreadcrumbTheme.lerp(
        a.breadcrumbTheme,
        b.breadcrumbTheme,
        t,
      )!,
      radius: BorderRadius.lerp(a.radius, b.radius, t)!,
      avatarTheme: UnaAvatarTheme.lerp(a.avatarTheme, b.avatarTheme, t)!,
      buttonSizesTheme: UnaButtonSizesTheme.lerp(
        a.buttonSizesTheme,
        b.buttonSizesTheme,
        t,
      )!,
      tooltipTheme: UnaTooltipTheme.lerp(a.tooltipTheme, b.tooltipTheme, t)!,
      popoverTheme: UnaPopoverTheme.lerp(a.popoverTheme, b.popoverTheme, t)!,
      decoration: UnaDecoration.lerp(a.decoration, b.decoration, t)!,
      textTheme: UnaTextTheme.lerp(a.textTheme, b.textTheme, t)!,
      disabledOpacity: lerpDouble$(a.disabledOpacity, b.disabledOpacity, t)!,
      haptics: t < 0.5 ? a.haptics : b.haptics,
      liquidGlass: LiquidGlassTheme.lerp(a.liquidGlass, b.liquidGlass, t)!,
      selectTheme: UnaSelectTheme.lerp(a.selectTheme, b.selectTheme, t)!,
      selectOptionTheme: UnaSelectOptionTheme.lerp(
        a.selectOptionTheme,
        b.selectOptionTheme,
        t,
      )!,
      cardTheme: UnaCardTheme.lerp(a.cardTheme, b.cardTheme, t)!,
      carouselTheme: UnaCarouselTheme.lerp(
        a.carouselTheme,
        b.carouselTheme,
        t,
      )!,
      switchTheme: UnaSwitchTheme.lerp(a.switchTheme, b.switchTheme, t)!,
      checkboxTheme: UnaCheckboxTheme.lerp(
        a.checkboxTheme,
        b.checkboxTheme,
        t,
      )!,
      textFieldTheme: UnaTextFieldTheme.lerp(
        a.textFieldTheme,
        b.textFieldTheme,
        t,
      )!,
      textSelectionTheme: UnaTextSelectionTheme.lerp(
        a.textSelectionTheme,
        b.textSelectionTheme,
        t,
      )!,
      radioTheme: UnaRadioTheme.lerp(a.radioTheme, b.radioTheme, t)!,
      toastTheme: UnaToastTheme.lerp(a.toastTheme, b.toastTheme, t)!,
      breakpoints: Breakpoints.lerp(a.breakpoints, b.breakpoints, t)!,
      primaryAlertTheme: UnaAlertTheme.lerp(
        a.primaryAlertTheme,
        b.primaryAlertTheme,
        t,
      )!,
      destructiveAlertTheme: UnaAlertTheme.lerp(
        a.destructiveAlertTheme,
        b.destructiveAlertTheme,
        t,
      )!,
      primaryDialogTheme: UnaDialogTheme.lerp(
        a.primaryDialogTheme,
        b.primaryDialogTheme,
        t,
      )!,
      alertDialogTheme: UnaDialogTheme.lerp(
        a.alertDialogTheme,
        b.alertDialogTheme,
        t,
      )!,
      sliderTheme: UnaSliderTheme.lerp(a.sliderTheme, b.sliderTheme, t)!,
      sheetTheme: UnaSheetTheme.lerp(a.sheetTheme, b.sheetTheme, t)!,
      actionSheetTheme: UnaActionSheetTheme.lerp(
        a.actionSheetTheme,
        b.actionSheetTheme,
        t,
      )!,
      progressBarTheme: UnaProgressBarTheme.lerp(
        a.progressBarTheme,
        b.progressBarTheme,
        t,
      )!,
      refreshIndicatorTheme: UnaRefreshIndicatorTheme.lerp(
        a.refreshIndicatorTheme,
        b.refreshIndicatorTheme,
        t,
      )!,
      accordionTheme: UnaAccordionTheme.lerp(
        a.accordionTheme,
        b.accordionTheme,
        t,
      )!,
      tableTheme: UnaTableTheme.lerp(a.tableTheme, b.tableTheme, t)!,
      resizableTheme: UnaResizableTheme.lerp(
        a.resizableTheme,
        b.resizableTheme,
        t,
      )!,
      disableSecondaryBorder: t < 0.5
          ? a.disableSecondaryBorder
          : b.disableSecondaryBorder,
      tabsTheme: UnaTabsTheme.lerp(a.tabsTheme, b.tabsTheme, t)!,
      contextMenuTheme: UnaContextMenuTheme.lerp(
        a.contextMenuTheme,
        b.contextMenuTheme,
        t,
      )!,
      calendarTheme: UnaCalendarTheme.lerp(
        a.calendarTheme,
        b.calendarTheme,
        t,
      )!,
      datePickerTheme: UnaDatePickerTheme.lerp(
        a.datePickerTheme,
        b.datePickerTheme,
        t,
      )!,
      timePickerTheme: UnaTimePickerTheme.lerp(
        a.timePickerTheme,
        b.timePickerTheme,
        t,
      )!,
      timeFieldTheme: UnaTimeFieldTheme.lerp(
        a.timeFieldTheme,
        b.timeFieldTheme,
        t,
      )!,
      wheelPickerTheme: UnaWheelPickerTheme.lerp(
        a.wheelPickerTheme,
        b.wheelPickerTheme,
        t,
      )!,
      otpFieldTheme: UnaOtpFieldTheme.lerp(
        a.otpFieldTheme,
        b.otpFieldTheme,
        t,
      )!,
      menubarTheme: UnaMenubarTheme.lerp(a.menubarTheme, b.menubarTheme, t)!,
      dividerTheme: UnaDividerTheme.lerp(a.dividerTheme, b.dividerTheme, t)!,
      stepperTheme: UnaStepperTheme.lerp(a.stepperTheme, b.stepperTheme, t)!,
      toasterTheme: UnaToasterTheme.lerp(a.toasterTheme, b.toasterTheme, t)!,
      textareaTheme: UnaTextareaTheme.lerp(
        a.textareaTheme,
        b.textareaTheme,
        t,
      )!,
      defaultKeyboardToolbarTheme: UnaDefaultKeyboardToolbarTheme.lerp(
        a.defaultKeyboardToolbarTheme,
        b.defaultKeyboardToolbarTheme,
        t,
      )!,
    );
  }

  UnaThemeData copyWith({
    UnaThemeVariant? variant,
    UnaCommandTheme? commandTheme,
    UnaSidebarTheme? sidebarTheme,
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
  }) {
    final _this = (this as UnaThemeData);

    return UnaThemeData(
      variant: variant ?? _this.variant,
      commandTheme: commandTheme ?? _this.commandTheme,
      sidebarTheme: sidebarTheme ?? _this.sidebarTheme,
      skeletonTheme: skeletonTheme ?? _this.skeletonTheme,
      kbdTheme: kbdTheme ?? _this.kbdTheme,
      glassTheme: glassTheme ?? _this.glassTheme,
      appBarTheme: appBarTheme ?? _this.appBarTheme,
      floatingActionButtonTheme:
          floatingActionButtonTheme ?? _this.floatingActionButtonTheme,
      navigationBarTheme: navigationBarTheme ?? _this.navigationBarTheme,
      navigationMenuTheme: navigationMenuTheme ?? _this.navigationMenuTheme,
      navigationRailTheme: navigationRailTheme ?? _this.navigationRailTheme,
      bottomNavigationBarTheme:
          bottomNavigationBarTheme ?? _this.bottomNavigationBarTheme,
      chipTheme: chipTheme ?? _this.chipTheme,
      listSectionTheme: listSectionTheme ?? _this.listSectionTheme,
      listTileTheme: listTileTheme ?? _this.listTileTheme,
      chatBubbleTheme: chatBubbleTheme ?? _this.chatBubbleTheme,
      chatListTheme: chatListTheme ?? _this.chatListTheme,
      streamingTextTheme: streamingTextTheme ?? _this.streamingTextTheme,
      markdownTheme: markdownTheme ?? _this.markdownTheme,
      swipeActionsTheme: swipeActionsTheme ?? _this.swipeActionsTheme,
      indicatorBadgeTheme: indicatorBadgeTheme ?? _this.indicatorBadgeTheme,
      iconTileTheme: iconTileTheme ?? _this.iconTileTheme,
      phosphorIconTheme: phosphorIconTheme ?? _this.phosphorIconTheme,
      timelineTheme: timelineTheme ?? _this.timelineTheme,
      chartTheme: chartTheme ?? _this.chartTheme,
      boardTheme: boardTheme ?? _this.boardTheme,
      layoutTheme: layoutTheme ?? _this.layoutTheme,
      scrollAreaTheme: scrollAreaTheme ?? _this.scrollAreaTheme,
      spinnerTheme: spinnerTheme ?? _this.spinnerTheme,
      toggleTheme: toggleTheme ?? _this.toggleTheme,
      outlineToggleTheme: outlineToggleTheme ?? _this.outlineToggleTheme,
      emptyTheme: emptyTheme ?? _this.emptyTheme,
      paginationTheme: paginationTheme ?? _this.paginationTheme,
      collapsibleTheme: collapsibleTheme ?? _this.collapsibleTheme,
      colorScheme: colorScheme ?? _this.colorScheme,
      brightness: brightness ?? _this.brightness,
      primaryButtonTheme: primaryButtonTheme ?? _this.primaryButtonTheme,
      secondaryButtonTheme: secondaryButtonTheme ?? _this.secondaryButtonTheme,
      destructiveButtonTheme:
          destructiveButtonTheme ?? _this.destructiveButtonTheme,
      outlineButtonTheme: outlineButtonTheme ?? _this.outlineButtonTheme,
      ghostButtonTheme: ghostButtonTheme ?? _this.ghostButtonTheme,
      linkButtonTheme: linkButtonTheme ?? _this.linkButtonTheme,
      glassButtonTheme: glassButtonTheme ?? _this.glassButtonTheme,
      primaryBadgeTheme: primaryBadgeTheme ?? _this.primaryBadgeTheme,
      secondaryBadgeTheme: secondaryBadgeTheme ?? _this.secondaryBadgeTheme,
      destructiveBadgeTheme:
          destructiveBadgeTheme ?? _this.destructiveBadgeTheme,
      outlineBadgeTheme: outlineBadgeTheme ?? _this.outlineBadgeTheme,
      breadcrumbTheme: breadcrumbTheme ?? _this.breadcrumbTheme,
      radius: radius ?? _this.radius,
      avatarTheme: avatarTheme ?? _this.avatarTheme,
      buttonSizesTheme: buttonSizesTheme ?? _this.buttonSizesTheme,
      tooltipTheme: tooltipTheme ?? _this.tooltipTheme,
      popoverTheme: popoverTheme ?? _this.popoverTheme,
      decoration: decoration ?? _this.decoration,
      textTheme: textTheme ?? _this.textTheme,
      disabledOpacity: disabledOpacity ?? _this.disabledOpacity,
      haptics: haptics ?? _this.haptics,
      liquidGlass: liquidGlass ?? _this.liquidGlass,
      selectTheme: selectTheme ?? _this.selectTheme,
      selectOptionTheme: selectOptionTheme ?? _this.selectOptionTheme,
      cardTheme: cardTheme ?? _this.cardTheme,
      carouselTheme: carouselTheme ?? _this.carouselTheme,
      switchTheme: switchTheme ?? _this.switchTheme,
      checkboxTheme: checkboxTheme ?? _this.checkboxTheme,
      textFieldTheme: textFieldTheme ?? _this.textFieldTheme,
      textSelectionTheme: textSelectionTheme ?? _this.textSelectionTheme,
      radioTheme: radioTheme ?? _this.radioTheme,
      toastTheme: toastTheme ?? _this.toastTheme,
      breakpoints: breakpoints ?? _this.breakpoints,
      primaryAlertTheme: primaryAlertTheme ?? _this.primaryAlertTheme,
      destructiveAlertTheme:
          destructiveAlertTheme ?? _this.destructiveAlertTheme,
      primaryDialogTheme: primaryDialogTheme ?? _this.primaryDialogTheme,
      alertDialogTheme: alertDialogTheme ?? _this.alertDialogTheme,
      sliderTheme: sliderTheme ?? _this.sliderTheme,
      sheetTheme: sheetTheme ?? _this.sheetTheme,
      actionSheetTheme: actionSheetTheme ?? _this.actionSheetTheme,
      progressBarTheme: progressBarTheme ?? _this.progressBarTheme,
      refreshIndicatorTheme:
          refreshIndicatorTheme ?? _this.refreshIndicatorTheme,
      accordionTheme: accordionTheme ?? _this.accordionTheme,
      tableTheme: tableTheme ?? _this.tableTheme,
      resizableTheme: resizableTheme ?? _this.resizableTheme,
      disableSecondaryBorder:
          disableSecondaryBorder ?? _this.disableSecondaryBorder,
      tabsTheme: tabsTheme ?? _this.tabsTheme,
      contextMenuTheme: contextMenuTheme ?? _this.contextMenuTheme,
      calendarTheme: calendarTheme ?? _this.calendarTheme,
      datePickerTheme: datePickerTheme ?? _this.datePickerTheme,
      timePickerTheme: timePickerTheme ?? _this.timePickerTheme,
      timeFieldTheme: timeFieldTheme ?? _this.timeFieldTheme,
      wheelPickerTheme: wheelPickerTheme ?? _this.wheelPickerTheme,
      otpFieldTheme: otpFieldTheme ?? _this.otpFieldTheme,
      menubarTheme: menubarTheme ?? _this.menubarTheme,
      dividerTheme: dividerTheme ?? _this.dividerTheme,
      stepperTheme: stepperTheme ?? _this.stepperTheme,
      toasterTheme: toasterTheme ?? _this.toasterTheme,
      textareaTheme: textareaTheme ?? _this.textareaTheme,
      defaultKeyboardToolbarTheme:
          defaultKeyboardToolbarTheme ?? _this.defaultKeyboardToolbarTheme,
    );
  }

  UnaThemeData merge(UnaThemeData? other) {
    final _this = (this as UnaThemeData);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(
      variant: other.variant,
      commandTheme: _this.commandTheme.merge(other.commandTheme),
      sidebarTheme: _this.sidebarTheme.merge(other.sidebarTheme),
      skeletonTheme: _this.skeletonTheme.merge(other.skeletonTheme),
      kbdTheme: _this.kbdTheme.merge(other.kbdTheme),
      glassTheme: _this.glassTheme.merge(other.glassTheme),
      appBarTheme: _this.appBarTheme.merge(other.appBarTheme),
      floatingActionButtonTheme: _this.floatingActionButtonTheme.merge(
        other.floatingActionButtonTheme,
      ),
      navigationBarTheme: _this.navigationBarTheme.merge(
        other.navigationBarTheme,
      ),
      navigationMenuTheme: _this.navigationMenuTheme.merge(
        other.navigationMenuTheme,
      ),
      navigationRailTheme: _this.navigationRailTheme.merge(
        other.navigationRailTheme,
      ),
      bottomNavigationBarTheme: _this.bottomNavigationBarTheme.merge(
        other.bottomNavigationBarTheme,
      ),
      chipTheme: _this.chipTheme.merge(other.chipTheme),
      listSectionTheme: _this.listSectionTheme.merge(other.listSectionTheme),
      listTileTheme: _this.listTileTheme.merge(other.listTileTheme),
      chatBubbleTheme: _this.chatBubbleTheme.merge(other.chatBubbleTheme),
      chatListTheme: _this.chatListTheme.merge(other.chatListTheme),
      streamingTextTheme: _this.streamingTextTheme.merge(
        other.streamingTextTheme,
      ),
      markdownTheme: _this.markdownTheme.merge(other.markdownTheme),
      swipeActionsTheme: _this.swipeActionsTheme.merge(other.swipeActionsTheme),
      indicatorBadgeTheme: _this.indicatorBadgeTheme.merge(
        other.indicatorBadgeTheme,
      ),
      iconTileTheme: _this.iconTileTheme.merge(other.iconTileTheme),
      phosphorIconTheme: _this.phosphorIconTheme.merge(other.phosphorIconTheme),
      timelineTheme: _this.timelineTheme.merge(other.timelineTheme),
      chartTheme: _this.chartTheme.merge(other.chartTheme),
      boardTheme: _this.boardTheme.merge(other.boardTheme),
      layoutTheme: _this.layoutTheme.merge(other.layoutTheme),
      scrollAreaTheme: _this.scrollAreaTheme.merge(other.scrollAreaTheme),
      spinnerTheme: _this.spinnerTheme.merge(other.spinnerTheme),
      toggleTheme: _this.toggleTheme.merge(other.toggleTheme),
      outlineToggleTheme: _this.outlineToggleTheme.merge(
        other.outlineToggleTheme,
      ),
      emptyTheme: _this.emptyTheme.merge(other.emptyTheme),
      paginationTheme: _this.paginationTheme.merge(other.paginationTheme),
      collapsibleTheme: _this.collapsibleTheme.merge(other.collapsibleTheme),
      colorScheme: _this.colorScheme.merge(other.colorScheme),
      brightness: other.brightness,
      primaryButtonTheme: _this.primaryButtonTheme.merge(
        other.primaryButtonTheme,
      ),
      secondaryButtonTheme: _this.secondaryButtonTheme.merge(
        other.secondaryButtonTheme,
      ),
      destructiveButtonTheme: _this.destructiveButtonTheme.merge(
        other.destructiveButtonTheme,
      ),
      outlineButtonTheme: _this.outlineButtonTheme.merge(
        other.outlineButtonTheme,
      ),
      ghostButtonTheme: _this.ghostButtonTheme.merge(other.ghostButtonTheme),
      linkButtonTheme: _this.linkButtonTheme.merge(other.linkButtonTheme),
      glassButtonTheme: _this.glassButtonTheme.merge(other.glassButtonTheme),
      primaryBadgeTheme: _this.primaryBadgeTheme.merge(other.primaryBadgeTheme),
      secondaryBadgeTheme: _this.secondaryBadgeTheme.merge(
        other.secondaryBadgeTheme,
      ),
      destructiveBadgeTheme: _this.destructiveBadgeTheme.merge(
        other.destructiveBadgeTheme,
      ),
      outlineBadgeTheme: _this.outlineBadgeTheme.merge(other.outlineBadgeTheme),
      breadcrumbTheme: _this.breadcrumbTheme.merge(other.breadcrumbTheme),
      radius: other.radius,
      avatarTheme: _this.avatarTheme.merge(other.avatarTheme),
      buttonSizesTheme: _this.buttonSizesTheme.merge(other.buttonSizesTheme),
      tooltipTheme: _this.tooltipTheme.merge(other.tooltipTheme),
      popoverTheme: _this.popoverTheme.merge(other.popoverTheme),
      decoration: _this.decoration.merge(other.decoration),
      textTheme: _this.textTheme.merge(other.textTheme),
      disabledOpacity: other.disabledOpacity,
      haptics: other.haptics,
      liquidGlass: other.liquidGlass,
      selectTheme: _this.selectTheme.merge(other.selectTheme),
      selectOptionTheme: _this.selectOptionTheme.merge(other.selectOptionTheme),
      cardTheme: _this.cardTheme.merge(other.cardTheme),
      carouselTheme: _this.carouselTheme.merge(other.carouselTheme),
      switchTheme: _this.switchTheme.merge(other.switchTheme),
      checkboxTheme: _this.checkboxTheme.merge(other.checkboxTheme),
      textFieldTheme: _this.textFieldTheme.merge(other.textFieldTheme),
      textSelectionTheme: _this.textSelectionTheme.merge(
        other.textSelectionTheme,
      ),
      radioTheme: _this.radioTheme.merge(other.radioTheme),
      toastTheme: _this.toastTheme.merge(other.toastTheme),
      breakpoints: other.breakpoints,
      primaryAlertTheme: _this.primaryAlertTheme.merge(other.primaryAlertTheme),
      destructiveAlertTheme: _this.destructiveAlertTheme.merge(
        other.destructiveAlertTheme,
      ),
      primaryDialogTheme: _this.primaryDialogTheme.merge(
        other.primaryDialogTheme,
      ),
      alertDialogTheme: _this.alertDialogTheme.merge(other.alertDialogTheme),
      sliderTheme: _this.sliderTheme.merge(other.sliderTheme),
      sheetTheme: _this.sheetTheme.merge(other.sheetTheme),
      actionSheetTheme: _this.actionSheetTheme.merge(other.actionSheetTheme),
      progressBarTheme: _this.progressBarTheme.merge(other.progressBarTheme),
      refreshIndicatorTheme: _this.refreshIndicatorTheme.merge(
        other.refreshIndicatorTheme,
      ),
      accordionTheme: _this.accordionTheme.merge(other.accordionTheme),
      tableTheme: _this.tableTheme.merge(other.tableTheme),
      resizableTheme: _this.resizableTheme.merge(other.resizableTheme),
      disableSecondaryBorder: other.disableSecondaryBorder,
      tabsTheme: _this.tabsTheme.merge(other.tabsTheme),
      contextMenuTheme: _this.contextMenuTheme.merge(other.contextMenuTheme),
      calendarTheme: _this.calendarTheme.merge(other.calendarTheme),
      datePickerTheme: _this.datePickerTheme.merge(other.datePickerTheme),
      timePickerTheme: _this.timePickerTheme.merge(other.timePickerTheme),
      timeFieldTheme: _this.timeFieldTheme.merge(other.timeFieldTheme),
      wheelPickerTheme: _this.wheelPickerTheme.merge(other.wheelPickerTheme),
      otpFieldTheme: _this.otpFieldTheme.merge(other.otpFieldTheme),
      menubarTheme: _this.menubarTheme.merge(other.menubarTheme),
      dividerTheme: _this.dividerTheme.merge(other.dividerTheme),
      stepperTheme: _this.stepperTheme.merge(other.stepperTheme),
      toasterTheme: _this.toasterTheme.merge(other.toasterTheme),
      textareaTheme: _this.textareaTheme.merge(other.textareaTheme),
      defaultKeyboardToolbarTheme: _this.defaultKeyboardToolbarTheme.merge(
        other.defaultKeyboardToolbarTheme,
      ),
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

    final _this = (this as UnaThemeData);
    final _other = (other as UnaThemeData);

    return _other.variant == _this.variant &&
        _other.commandTheme == _this.commandTheme &&
        _other.sidebarTheme == _this.sidebarTheme &&
        _other.skeletonTheme == _this.skeletonTheme &&
        _other.kbdTheme == _this.kbdTheme &&
        _other.glassTheme == _this.glassTheme &&
        _other.appBarTheme == _this.appBarTheme &&
        _other.floatingActionButtonTheme == _this.floatingActionButtonTheme &&
        _other.navigationBarTheme == _this.navigationBarTheme &&
        _other.navigationMenuTheme == _this.navigationMenuTheme &&
        _other.navigationRailTheme == _this.navigationRailTheme &&
        _other.bottomNavigationBarTheme == _this.bottomNavigationBarTheme &&
        _other.chipTheme == _this.chipTheme &&
        _other.listSectionTheme == _this.listSectionTheme &&
        _other.listTileTheme == _this.listTileTheme &&
        _other.chatBubbleTheme == _this.chatBubbleTheme &&
        _other.chatListTheme == _this.chatListTheme &&
        _other.streamingTextTheme == _this.streamingTextTheme &&
        _other.markdownTheme == _this.markdownTheme &&
        _other.swipeActionsTheme == _this.swipeActionsTheme &&
        _other.indicatorBadgeTheme == _this.indicatorBadgeTheme &&
        _other.iconTileTheme == _this.iconTileTheme &&
        _other.phosphorIconTheme == _this.phosphorIconTheme &&
        _other.timelineTheme == _this.timelineTheme &&
        _other.chartTheme == _this.chartTheme &&
        _other.boardTheme == _this.boardTheme &&
        _other.layoutTheme == _this.layoutTheme &&
        _other.scrollAreaTheme == _this.scrollAreaTheme &&
        _other.spinnerTheme == _this.spinnerTheme &&
        _other.toggleTheme == _this.toggleTheme &&
        _other.outlineToggleTheme == _this.outlineToggleTheme &&
        _other.emptyTheme == _this.emptyTheme &&
        _other.paginationTheme == _this.paginationTheme &&
        _other.collapsibleTheme == _this.collapsibleTheme &&
        _other.colorScheme == _this.colorScheme &&
        _other.brightness == _this.brightness &&
        _other.primaryButtonTheme == _this.primaryButtonTheme &&
        _other.secondaryButtonTheme == _this.secondaryButtonTheme &&
        _other.destructiveButtonTheme == _this.destructiveButtonTheme &&
        _other.outlineButtonTheme == _this.outlineButtonTheme &&
        _other.ghostButtonTheme == _this.ghostButtonTheme &&
        _other.linkButtonTheme == _this.linkButtonTheme &&
        _other.glassButtonTheme == _this.glassButtonTheme &&
        _other.primaryBadgeTheme == _this.primaryBadgeTheme &&
        _other.secondaryBadgeTheme == _this.secondaryBadgeTheme &&
        _other.destructiveBadgeTheme == _this.destructiveBadgeTheme &&
        _other.outlineBadgeTheme == _this.outlineBadgeTheme &&
        _other.breadcrumbTheme == _this.breadcrumbTheme &&
        _other.radius == _this.radius &&
        _other.avatarTheme == _this.avatarTheme &&
        _other.buttonSizesTheme == _this.buttonSizesTheme &&
        _other.tooltipTheme == _this.tooltipTheme &&
        _other.popoverTheme == _this.popoverTheme &&
        _other.decoration == _this.decoration &&
        _other.textTheme == _this.textTheme &&
        _other.disabledOpacity == _this.disabledOpacity &&
        _other.haptics == _this.haptics &&
        _other.liquidGlass == _this.liquidGlass &&
        _other.selectTheme == _this.selectTheme &&
        _other.selectOptionTheme == _this.selectOptionTheme &&
        _other.cardTheme == _this.cardTheme &&
        _other.carouselTheme == _this.carouselTheme &&
        _other.switchTheme == _this.switchTheme &&
        _other.checkboxTheme == _this.checkboxTheme &&
        _other.textFieldTheme == _this.textFieldTheme &&
        _other.textSelectionTheme == _this.textSelectionTheme &&
        _other.radioTheme == _this.radioTheme &&
        _other.toastTheme == _this.toastTheme &&
        _other.breakpoints == _this.breakpoints &&
        _other.primaryAlertTheme == _this.primaryAlertTheme &&
        _other.destructiveAlertTheme == _this.destructiveAlertTheme &&
        _other.primaryDialogTheme == _this.primaryDialogTheme &&
        _other.alertDialogTheme == _this.alertDialogTheme &&
        _other.sliderTheme == _this.sliderTheme &&
        _other.sheetTheme == _this.sheetTheme &&
        _other.actionSheetTheme == _this.actionSheetTheme &&
        _other.progressBarTheme == _this.progressBarTheme &&
        _other.refreshIndicatorTheme == _this.refreshIndicatorTheme &&
        _other.accordionTheme == _this.accordionTheme &&
        _other.tableTheme == _this.tableTheme &&
        _other.resizableTheme == _this.resizableTheme &&
        _other.disableSecondaryBorder == _this.disableSecondaryBorder &&
        _other.tabsTheme == _this.tabsTheme &&
        _other.contextMenuTheme == _this.contextMenuTheme &&
        _other.calendarTheme == _this.calendarTheme &&
        _other.datePickerTheme == _this.datePickerTheme &&
        _other.timePickerTheme == _this.timePickerTheme &&
        _other.timeFieldTheme == _this.timeFieldTheme &&
        _other.wheelPickerTheme == _this.wheelPickerTheme &&
        _other.otpFieldTheme == _this.otpFieldTheme &&
        _other.menubarTheme == _this.menubarTheme &&
        _other.dividerTheme == _this.dividerTheme &&
        _other.stepperTheme == _this.stepperTheme &&
        _other.toasterTheme == _this.toasterTheme &&
        _other.textareaTheme == _this.textareaTheme &&
        _other.defaultKeyboardToolbarTheme == _this.defaultKeyboardToolbarTheme;
  }

  @override
  int get hashCode {
    final _this = (this as UnaThemeData);

    return Object.hashAll([
      runtimeType,
      _this.variant,
      _this.commandTheme,
      _this.sidebarTheme,
      _this.skeletonTheme,
      _this.kbdTheme,
      _this.glassTheme,
      _this.appBarTheme,
      _this.floatingActionButtonTheme,
      _this.navigationBarTheme,
      _this.navigationMenuTheme,
      _this.navigationRailTheme,
      _this.bottomNavigationBarTheme,
      _this.chipTheme,
      _this.listSectionTheme,
      _this.listTileTheme,
      _this.chatBubbleTheme,
      _this.chatListTheme,
      _this.streamingTextTheme,
      _this.markdownTheme,
      _this.swipeActionsTheme,
      _this.indicatorBadgeTheme,
      _this.iconTileTheme,
      _this.phosphorIconTheme,
      _this.timelineTheme,
      _this.chartTheme,
      _this.boardTheme,
      _this.layoutTheme,
      _this.scrollAreaTheme,
      _this.spinnerTheme,
      _this.toggleTheme,
      _this.outlineToggleTheme,
      _this.emptyTheme,
      _this.paginationTheme,
      _this.collapsibleTheme,
      _this.colorScheme,
      _this.brightness,
      _this.primaryButtonTheme,
      _this.secondaryButtonTheme,
      _this.destructiveButtonTheme,
      _this.outlineButtonTheme,
      _this.ghostButtonTheme,
      _this.linkButtonTheme,
      _this.glassButtonTheme,
      _this.primaryBadgeTheme,
      _this.secondaryBadgeTheme,
      _this.destructiveBadgeTheme,
      _this.outlineBadgeTheme,
      _this.breadcrumbTheme,
      _this.radius,
      _this.avatarTheme,
      _this.buttonSizesTheme,
      _this.tooltipTheme,
      _this.popoverTheme,
      _this.decoration,
      _this.textTheme,
      _this.disabledOpacity,
      _this.haptics,
      _this.liquidGlass,
      _this.selectTheme,
      _this.selectOptionTheme,
      _this.cardTheme,
      _this.carouselTheme,
      _this.switchTheme,
      _this.checkboxTheme,
      _this.textFieldTheme,
      _this.textSelectionTheme,
      _this.radioTheme,
      _this.toastTheme,
      _this.breakpoints,
      _this.primaryAlertTheme,
      _this.destructiveAlertTheme,
      _this.primaryDialogTheme,
      _this.alertDialogTheme,
      _this.sliderTheme,
      _this.sheetTheme,
      _this.actionSheetTheme,
      _this.progressBarTheme,
      _this.refreshIndicatorTheme,
      _this.accordionTheme,
      _this.tableTheme,
      _this.resizableTheme,
      _this.disableSecondaryBorder,
      _this.tabsTheme,
      _this.contextMenuTheme,
      _this.calendarTheme,
      _this.datePickerTheme,
      _this.timePickerTheme,
      _this.timeFieldTheme,
      _this.wheelPickerTheme,
      _this.otpFieldTheme,
      _this.menubarTheme,
      _this.dividerTheme,
      _this.stepperTheme,
      _this.toasterTheme,
      _this.textareaTheme,
      _this.defaultKeyboardToolbarTheme,
    ]);
  }
}
