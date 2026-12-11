import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/decorator.dart';
import 'package:una/src/components/divider.dart';
import 'package:una/src/components/keyboard_avoider.dart';
import 'package:una/src/components/sheet.dart';
import 'package:una/src/components/skeleton.dart';
import 'package:una/src/components/tooltip.dart';
import 'package:una/src/i18n/localizations_delegate.dart';
import 'package:una/src/icons/phosphor_icons.dart';
import 'package:una/src/raw_components/portal.dart';
import 'package:una/src/raw_components/pressable.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/components/sheet.dart';
import 'package:una/src/theme/form_factor.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/border.dart';
import 'package:una/src/utils/debug_check.dart';
import 'package:una/src/utils/gesture_detector.dart';
import 'package:una/src/utils/platform.dart';
import 'package:una/src/utils/route_on_top.dart';
import 'package:una/src/utils/shadow.dart';
import 'package:una/src/utils/text_scaled_height.dart';

/// The duration and curve of the sidebar's own movement — the panel's width,
/// a group label sliding away, a row shrinking to the icon rail.
///
/// The theme's knobs, or else the motion's ordinary duration and curve;
/// under reduced motion the change is immediate, since all of it is
/// movement.
(Duration, Curve) _sidebarMotion(BuildContext context) {
  final sidebarTheme = UnaTheme.of(context).sidebarTheme;
  final motion = Motion.of(context);
  return (
    motion.reduced ? Duration.zero : sidebarTheme.duration ?? motion.normal,
    sidebarTheme.curve ?? motion.standard,
  );
}

/// Which edge of the layout the sidebar sits on.
///
/// Directional: `start` is the left edge in LTR and the right edge in RTL.
enum UnaSidebarSide {
  /// The start edge: left in LTR, right in RTL.
  start,

  /// The end edge: right in LTR, left in RTL.
  end,
}

/// The visual treatment of a [UnaSidebar], mirroring shadcn/ui's `variant`.
enum UnaSidebarVariant {
  /// A full-height panel separated from the content by a hairline.
  sidebar,

  /// A detached, rounded panel floating inside the page.
  floating,

  /// The sidebar owns the page background and the *content* floats on it as
  /// a rounded card.
  inset,
}

/// How a [UnaSidebar] collapses, mirroring shadcn/ui's `collapsible`.
enum UnaSidebarCollapsible {
  /// Slides fully off-screen.
  offcanvas,

  /// Shrinks to a rail of icons.
  icon,

  /// Does not collapse.
  none,
}

/// The size of a [UnaSidebarMenuButton].
enum UnaSidebarMenuButtonSize {
  /// A short row with smaller text, shadcn's `h-7`.
  sm,

  /// The default row, shadcn's `h-8`.
  regular,

  /// A tall row, shadcn's `h-12`.
  lg,
}

/// The visual variant of a [UnaSidebarMenuButton].
enum UnaSidebarMenuButtonVariant {
  /// Transparent until hovered.
  standard,

  /// Outlined against the page background.
  outline,
}

/// Controls the open state of a [UnaSidebar].
///
/// Desktop and mobile are independent: [isOpen] is
/// the inline sidebar, [isMobileOpen] the modal sheet shown under the
/// breakpoint.
class UnaSidebarController extends ChangeNotifier {
  /// Creates a controller. The desktop sidebar starts expanded when [isOpen]
  /// is true, the default. The mobile sheet starts closed.
  UnaSidebarController({bool isOpen = true}) : _open = isOpen;

  bool _open;

  /// Whether the inline (desktop) sidebar is expanded.
  bool get isOpen => _open;

  /// Expands the inline sidebar.
  void open() => setOpen(true);

  /// Collapses the inline sidebar.
  void close() => setOpen(false);

  /// Expands the inline sidebar when [open] is true and collapses it
  /// otherwise.
  void setOpen(bool open) {
    if (_open == open) return;
    _open = open;
    notifyListeners();
  }

  bool _mobileOpen = false;

  /// Whether the mobile sheet is shown.
  bool get isMobileOpen => _mobileOpen;

  /// Shows the mobile sheet.
  void openMobile() => setMobileOpen(true);

  /// Hides the mobile sheet.
  void closeMobile() => setMobileOpen(false);

  /// Shows the mobile sheet when [open] is true and hides it otherwise.
  void setMobileOpen(bool open) {
    if (_mobileOpen == open) return;
    _mobileOpen = open;
    notifyListeners();
  }

  /// Expands the inline sidebar if it is collapsed, and collapses it
  /// otherwise.
  void toggle() => setOpen(!_open);

  /// Shows the mobile sheet if it is hidden, and hides it otherwise.
  void toggleMobile() => setMobileOpen(!_mobileOpen);
}

/// What a sidebar descendant needs to know about its host: the controller,
/// the form factor and the configuration of the [UnaSidebar] it sits in.
///
/// Obtained with [UnaSidebarScope.of] — [UnaSidebarTrigger] uses it to
/// toggle, menu widgets use it to render their collapsed (icon-rail) form.
class UnaSidebarScope extends InheritedWidget {
  /// Creates a scope. [UnaSidebarScaffold] builds one, so you rarely need to.
  const UnaSidebarScope({
    super.key,
    required this.controller,
    required this.isMobile,
    required this.inSheet,
    required this.open,
    required this.side,
    required this.variant,
    required this.collapsible,
    required this.collapsedWidth,
    required super.child,
  });

  /// The controller that holds the open state.
  final UnaSidebarController controller;

  /// Whether the host layout is below the mobile breakpoint.
  final bool isMobile;

  /// Whether this subtree renders inside the mobile sheet.
  final bool inSheet;

  /// The open state this scope was built with.
  final bool open;

  /// The edge of the layout that the sidebar sits on.
  final UnaSidebarSide side;

  /// The visual variant of the sidebar.
  final UnaSidebarVariant variant;

  /// How the sidebar collapses.
  final UnaSidebarCollapsible collapsible;

  /// The resolved icon-rail width, so descendants shrink to the same rail the
  /// sidebar animates to even when [UnaSidebar.collapsedWidth] overrides the
  /// theme.
  final double collapsedWidth;

  /// Whether descendants should render their icon-rail form.
  bool get collapsed =>
      !inSheet && !open && collapsible == UnaSidebarCollapsible.icon;

  /// Flips the sidebar for the current form factor.
  void toggle() => isMobile ? controller.toggleMobile() : controller.toggle();

  /// Returns the nearest scope, or null when there is none.
  static UnaSidebarScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UnaSidebarScope>();

  /// Returns the nearest scope.
  ///
  /// Asserts that there is one: a [UnaSidebarScaffold] provides it, and so
  /// does a [UnaSidebar] used on its own.
  static UnaSidebarScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(
      scope != null,
      'UnaSidebarScope.of() found no UnaSidebarScope. The sidebar widgets '
      '(UnaSidebarMenuButton, UnaSidebarGroup, UnaSidebarTrigger…) belong '
      'inside a UnaSidebar, or under a UnaSidebarScaffold.',
    );
    return scope!;
  }

  @override
  bool updateShouldNotify(UnaSidebarScope oldWidget) =>
      controller != oldWidget.controller ||
      isMobile != oldWidget.isMobile ||
      inSheet != oldWidget.inSheet ||
      open != oldWidget.open ||
      side != oldWidget.side ||
      variant != oldWidget.variant ||
      collapsible != oldWidget.collapsible ||
      collapsedWidth != oldWidget.collapsedWidth;
}

/// {@template UnaSidebarScaffold}
/// Lays out a [UnaSidebar] next to the page content, mirroring shadcn/ui's
/// `SidebarProvider` + `SidebarInset`.
///
/// Above the `md` breakpoint the sidebar renders inline and collapses
/// according to its `collapsible` mode; below it the sidebar disappears and
/// [UnaSidebarTrigger] (or the controller) presents it as a modal sheet. The
/// breakpoint is the theme's form factor: `FormFactor.mobile` is below it.
///
/// `⌘B` on an Apple platform, `Ctrl+B` elsewhere, toggles it — when nothing
/// that has the focus takes the key itself, and only while the scaffold is
/// showing and nothing, a dialog say, covers its route.
///
/// ```dart
/// UnaSidebarScaffold(
///   sidebar: UnaSidebar(
///     header: ...,
///     children: [UnaSidebarGroup(...)],
///   ),
///   body: page,
/// )
/// ```
/// {@endtemplate}
class UnaSidebarScaffold extends StatefulWidget {
  /// {@macro UnaSidebarScaffold}
  const UnaSidebarScaffold({
    super.key,
    required this.sidebar,
    required this.body,
    this.controller,
    this.initiallyOpen = true,
    this.onOpenChanged,
    this.keyboardShortcut = true,
    this.resizeToAvoidBottomInset = true,
    this.borderRadius,
  });

  /// The sidebar configuration and content.
  final UnaSidebar sidebar;

  /// The page beside the sidebar.
  final Widget body;

  /// An external controller for the open state.
  ///
  /// When null an internal one is created, seeded from [initiallyOpen].
  final UnaSidebarController? controller;

  /// Whether the sidebar starts open. Ignored when [controller] is set.
  final bool initiallyOpen;

  /// Called whenever the desktop open state changes.
  final ValueChanged<bool>? onOpenChanged;

  /// Whether `⌘B` on an Apple platform, `Ctrl+B` elsewhere, toggles the
  /// sidebar.
  final bool keyboardShortcut;

  /// Whether [body] ends at the software keyboard, as a `UnaScaffold`'s
  /// does: it is wrapped in a `KeyboardAvoider`, so a page with no scaffold
  /// of its own is not typed into behind the keys, and a `UnaScaffold` in
  /// it finds the room already made. Turn it off for a page that should
  /// stay as it is under the keyboard, or that has a bottom bar of its own
  /// the keyboard should cover.
  final bool resizeToAvoidBottomInset;

  /// Rounds and clips the scaffold's corners.
  ///
  /// A scaffold usually fills the page, but one embedded in a rounded
  /// container (a demo, a card) needs its own clip or the sidebar's square
  /// surface covers the host's corners. Null means no clip at all.
  final BorderRadiusGeometry? borderRadius;

  @override
  State<UnaSidebarScaffold> createState() => _SidebarScaffoldState();
}

class _SidebarScaffoldState extends State<UnaSidebarScaffold> {
  UnaSidebarController? _internalController;

  UnaSidebarController get controller =>
      widget.controller ?? _internalController!;

  late bool _lastOpen;
  bool _sheetShowing = false;

  /// The mobile drawer's route, captured when it is shown so it can be
  /// dismissed precisely — popping blindly would take down whatever the user
  /// pushed on top of it — and removed if this scaffold is disposed first.
  ModalRoute<void>? _sheetRoute;

  /// The sidebar the phone's sheet shows. The sheet is a route of its own,
  /// built apart from this scaffold, so it follows a sidebar that changes
  /// (a search typed into it, a group opened) through this, not through
  /// the widget it was opened with. It outlives this State as the route
  /// does, and goes with it.
  late final ValueNotifier<UnaSidebar> _sheetSidebar = ValueNotifier(
    widget.sidebar,
  );

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = UnaSidebarController(isOpen: widget.initiallyOpen);
    }
    _lastOpen = controller.isOpen;
    controller.addListener(_onControllerChanged);
    if (widget.keyboardShortcut) {
      FocusManager.instance.addLateKeyEventHandler(_onKeyEvent);
    }
  }

  @override
  void didUpdateWidget(UnaSidebarScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _internalController)?.removeListener(
        _onControllerChanged,
      );
      controller.addListener(_onControllerChanged);
    }
    if (widget.keyboardShortcut != oldWidget.keyboardShortcut) {
      widget.keyboardShortcut
          ? FocusManager.instance.addLateKeyEventHandler(_onKeyEvent)
          : FocusManager.instance.removeLateKeyEventHandler(_onKeyEvent);
    }
    if (widget.sidebar != oldWidget.sidebar && _sheetShowing) {
      // After the frame: the sheet is another route, and changing what it
      // listens to while this one builds would mark it dirty mid-build.
      final sidebar = widget.sidebar;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sheetSidebar.value = sidebar;
      });
    }
  }

  @override
  void dispose() {
    if (widget.keyboardShortcut) {
      FocusManager.instance.removeLateKeyEventHandler(_onKeyEvent);
    }
    controller.removeListener(_onControllerChanged);
    // The drawer is a pushed route, so it would outlive its scaffold — the
    // reference unmounts it with the provider. Removed post-frame, since
    // dispose runs mid-teardown when the navigator cannot be mutated.
    final route = _sheetRoute;
    final sheetSidebar = _sheetSidebar;
    if (route != null && route.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
        sheetSidebar.dispose();
      });
    } else {
      sheetSidebar.dispose();
    }
    _internalController?.dispose();
    super.dispose();
  }

  bool get _isMobile => UnaTheme.of(context).formFactor == FormFactor.mobile;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The reference renders the sheet only in its mobile branch, so growing
    // past the breakpoint unmounts it. Here it is a pushed route, which has
    // to be popped explicitly — after the frame, since this runs mid-build.
    if (!_isMobile && controller.isMobileOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isMobile && controller.isMobileOpen) {
          controller.closeMobile();
        }
      });
    }
  }

  /// The icon-rail width, resolved the same way [UnaSidebar] resolves it.
  double get _collapsedWidth =>
      widget.sidebar.collapsedWidth ??
      UnaTheme.of(context).sidebarTheme.collapsedWidth ??
      48;

  /// Heard after the focus tree has passed on the key, so a focused
  /// widget that binds the same chord keeps it.
  KeyEventResult _onKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.keyB) {
      return KeyEventResult.ignored;
    }
    // One modifier per platform and no other with it: Control+B moves the
    // caret back in a Mac's text fields, and AltGr is reported as
    // Control+Alt on Windows.
    final keyboard = HardwareKeyboard.instance;
    final chord =
        !keyboard.isAltPressed &&
        !keyboard.isShiftPressed &&
        (isApplePlatform()
            ? keyboard.isMetaPressed && !keyboard.isControlPressed
            : keyboard.isControlPressed && !keyboard.isMetaPressed);
    // Heard wherever the focus is: under a dialog, or in a part of the tree
    // that is not shown, the chord is someone else's.
    if (!chord || !mounted || !isShownOnTop(context)) {
      return KeyEventResult.ignored;
    }
    _isMobile ? controller.toggleMobile() : controller.toggle();
    return KeyEventResult.handled;
  }

  void _onControllerChanged() {
    if (controller.isOpen != _lastOpen) {
      _lastOpen = controller.isOpen;
      widget.onOpenChanged?.call(controller.isOpen);
    }
    _syncMobileSheet();
    if (mounted) setState(() {});
  }

  void _syncMobileSheet() {
    if (!mounted) return;
    if (controller.isMobileOpen && !_sheetShowing) {
      _sheetShowing = true;
      _showMobileSheet();
    } else if (!controller.isMobileOpen && _sheetShowing) {
      _sheetShowing = false;
      final route = _sheetRoute;
      if (route != null && route.isActive) {
        // Animate out when the drawer is on top; remove silently when
        // something else is (its exit animation would play under the
        // covering route anyway).
        route.isCurrent
            ? route.navigator!.pop()
            : route.navigator!.removeRoute(route);
      }
    }
  }

  void _showMobileSheet() {
    final sidebar = widget.sidebar;
    _sheetSidebar.value = sidebar;
    final sheetSidebar = _sheetSidebar;
    final theme = UnaTheme.of(context).sidebarTheme;
    final effectiveMobileWidth =
        sidebar.mobileWidth ?? theme.mobileWidth ?? 288;
    // Resolved here rather than by the sheet: the route is built under the
    // navigator, which need not share this subtree's text direction.
    final sheetSide = switch (sidebar.side) {
      UnaSidebarSide.start => UnaSheetSide.start,
      UnaSidebarSide.end => UnaSheetSide.end,
    }.resolve(Directionality.of(context));
    // The route can outlive this State (dispose removes it a frame later),
    // and its builder re-runs on MediaQuery changes in the meantime — so
    // everything it needs is captured here rather than read through `this`,
    // whose `context` and `widget` are gone after unmount.
    final controller = this.controller;
    final collapsedWidth = _collapsedWidth;
    showUnaSheet<void>(
      context: context,
      side: sheetSide,
      builder: (sheetContext) {
        _sheetRoute = ModalRoute.of(sheetContext);
        return UnaSidebarScope(
          controller: controller,
          isMobile: true,
          inSheet: true,
          open: true,
          side: sidebar.side,
          variant: sidebar.variant,
          collapsible: sidebar.collapsible,
          collapsedWidth: collapsedWidth,
          child: UnaSheet(
            style: UnaSheetTheme(
              padding: EdgeInsets.zero,
              gap: 0,
              backgroundColor:
                  sidebar.backgroundColor ??
                  UnaTheme.of(sheetContext).sidebarTheme.backgroundColor,
              constraints: BoxConstraints.tightFor(width: effectiveMobileWidth),
            ),
            showCloseButton: false,
            // A drawer: any pointer drags it shut, a mouse too, as it does
            // a `UnaScaffold`'s.
            draggable: true,
            // The sidebar owns its scrolling; the sheet's own scroll view
            // would hand it unbounded height and break its Expanded column.
            scrollable: false,
            child: ValueListenableBuilder<UnaSidebar>(
              valueListenable: sheetSidebar,
              builder: (context, current, _) => current,
            ),
          ),
        );
      },
    ).whenComplete(() {
      // Runs for every way the route can go away — barrier tap, system back,
      // controller, dispose cleanup — so this is where the state resyncs.
      _sheetShowing = false;
      _sheetRoute = null;
      if (mounted && controller.isMobileOpen) controller.closeMobile();
    });
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasTheme(context));
    final theme = UnaTheme.of(context);
    final sidebarTheme = theme.sidebarTheme;
    final sidebar = widget.sidebar;
    final isMobile = _isMobile;
    final open = controller.isOpen;

    Widget content = KeyboardAvoider(
      enabled: widget.resizeToAvoidBottomInset,
      child: widget.body,
    );

    if (sidebar.variant == UnaSidebarVariant.inset && !isMobile) {
      final margin = (sidebarTheme.insetMargin ?? const EdgeInsets.all(8))
          .resolve(
            Directionality.of(context),
          );
      final collapsed = !open;
      // `m-2 ml-0`, except the start margin comes back when the sidebar is
      // fully collapsed (`peer-data-[state=collapsed]:ml-2` with offcanvas).
      final restoreStart =
          collapsed && sidebar.collapsible == UnaSidebarCollapsible.offcanvas;
      content = Container(
        margin: EdgeInsetsDirectional.only(
          start: restoreStart ? margin.left : 0,
          end: margin.right,
          top: margin.top,
          bottom: margin.bottom,
        ),
        clipBehavior: Clip.antiAlias,
        decoration: ShadowDecoration.box(
          color: theme.colorScheme.background,
          borderRadius: sidebarTheme.insetBorderRadius,
          shadows: sidebarTheme.insetShadows ?? const [],
        ),
        child: content,
      );
      content = ColoredBox(
        color: sidebarTheme.backgroundColor ?? theme.colorScheme.sidebar,
        child: content,
      );
    }

    // The rail only accompanies the icon collapse: with offcanvas the edge
    // disappears along with the panel, so there is nothing to grab.
    if (!isMobile &&
        sidebar.rail &&
        sidebar.collapsible == UnaSidebarCollapsible.icon) {
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: content),
          PositionedDirectional(
            top: 0,
            bottom: 0,
            start: sidebar.side == UnaSidebarSide.start ? -8 : null,
            end: sidebar.side == UnaSidebarSide.end ? -8 : null,
            width: 16,
            child: const _SidebarRail(),
          ),
        ],
      );
    }

    Widget body;
    if (isMobile) {
      body = content;
    } else {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: switch (sidebar.side) {
          UnaSidebarSide.start => [sidebar, Expanded(child: content)],
          UnaSidebarSide.end => [Expanded(child: content), sidebar],
        },
      );
    }

    if (widget.borderRadius != null) {
      body = ClipRRect(borderRadius: widget.borderRadius!, child: body);
    }

    return UnaSidebarScope(
      controller: controller,
      isMobile: isMobile,
      inSheet: false,
      open: open,
      side: sidebar.side,
      variant: sidebar.variant,
      collapsible: sidebar.collapsible,
      collapsedWidth: _collapsedWidth,
      child: body,
    );
  }
}

/// {@template UnaSidebar}
/// A composable, collapsible side navigation panel.
///
/// Mirrors shadcn/ui's `Sidebar`. Always used inside a [UnaSidebarScaffold],
/// which owns the open state and the responsive behaviour. Content is composed
/// from [UnaSidebarGroup]s of [UnaSidebarMenu]s, with optional [header] and
/// [footer] slots pinned outside the scrollable area.
/// {@endtemplate}
class UnaSidebar extends StatelessWidget {
  /// {@macro UnaSidebar}
  const UnaSidebar({
    super.key,
    this.side = UnaSidebarSide.start,
    this.variant = UnaSidebarVariant.sidebar,
    this.collapsible = UnaSidebarCollapsible.offcanvas,
    this.header,
    this.footer,
    this.children = const [],
    this.rail = false,
    this.width,
    this.collapsedWidth,
    this.mobileWidth,
    this.backgroundColor,
    this.borderColor,
    this.scrollController,
    this.semanticLabel,
  });

  /// The edge of the layout that the sidebar sits on. Defaults to
  /// [UnaSidebarSide.start].
  final UnaSidebarSide side;

  /// The visual variant. Defaults to [UnaSidebarVariant.sidebar].
  final UnaSidebarVariant variant;

  /// How the sidebar collapses. Defaults to [UnaSidebarCollapsible.offcanvas].
  final UnaSidebarCollapsible collapsible;

  /// Pinned above the scrollable content, shadcn's `SidebarHeader`.
  final Widget? header;

  /// Pinned below the scrollable content, shadcn's `SidebarFooter`.
  final Widget? footer;

  /// The scrollable content, typically [UnaSidebarGroup]s.
  final List<Widget> children;

  /// Whether the sidebar shows a grab rail on its inner edge that toggles
  /// it, shadcn/ui's `SidebarRail`: the edge highlights under the pointer,
  /// shows a resize cursor, and a click collapses or expands the sidebar.
  ///
  /// Only takes effect with [UnaSidebarCollapsible.icon] — with the other
  /// modes the edge leaves the screen together with the panel.
  final bool rail;

  /// {@template UnaSidebar.width}
  /// The expanded width, shadcn's `--sidebar-width` (16rem).
  /// {@endtemplate}
  final double? width;

  /// {@template UnaSidebar.collapsedWidth}
  /// The icon-rail width, shadcn's `--sidebar-width-icon` (3rem).
  /// {@endtemplate}
  final double? collapsedWidth;

  /// {@template UnaSidebar.mobileWidth}
  /// The width of the mobile sheet, shadcn's 18rem.
  /// {@endtemplate}
  final double? mobileWidth;

  /// {@template UnaSidebar.backgroundColor}
  /// The surface colour, defaults to the scheme's `sidebar`.
  /// {@endtemplate}
  final Color? backgroundColor;

  /// {@template UnaSidebar.borderColor}
  /// The hairline colour, defaults to the scheme's `sidebarBorder`.
  /// {@endtemplate}
  final Color? borderColor;

  /// {@template UnaSidebar.scrollController}
  /// Controls the scrollable content area — the region holding [children],
  /// between [header] and [footer].
  ///
  /// Attach one to drive the sidebar's scroll position from outside: restore
  /// it, jump to the top, or bring a section into view (pairs with
  /// `Scrollable.ensureVisible` on a key inside the content).
  /// {@endtemplate}
  final ScrollController? scrollController;

  /// The name assistive technology gives the sidebar's navigation landmark.
  /// Defaults to the localised "Sidebar"; pass another when a screen has
  /// more than one.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasTheme(context));
    final scope = UnaSidebarScope.maybeOf(context);
    // On its own — a `UnaScaffold`'s drawer, the content of a sheet, a panel
    // of a split view — the sidebar is its own host.
    if (scope == null) return _StandaloneSidebar(sidebar: this);
    return _buildIn(context, scope);
  }

  Widget _buildIn(BuildContext context, UnaSidebarScope scope) {
    final theme = UnaTheme.of(context);
    final sidebarTheme = theme.sidebarTheme;

    final effectiveBackgroundColor =
        backgroundColor ??
        sidebarTheme.backgroundColor ??
        theme.colorScheme.sidebar;
    final effectiveForegroundColor =
        sidebarTheme.foregroundColor ?? theme.colorScheme.sidebarForeground;
    final effectiveBorderColor =
        borderColor ??
        sidebarTheme.borderColor ??
        theme.colorScheme.sidebarBorder;
    final effectiveWidth = width ?? sidebarTheme.width ?? 256;
    final effectiveCollapsedWidth =
        collapsedWidth ?? sidebarTheme.collapsedWidth ?? 48;
    final (duration, curve) = _sidebarMotion(context);
    final landmarkLabel =
        semanticLabel ?? UnaLocalizations.of(context).navigation.sidebar;

    final column = _SidebarColumn(
      header: header,
      footer: footer,
      scrollController: scrollController,
      children: children,
    );

    // Base text and icon treatment for everything inside.
    var content = DefaultTextStyle.merge(
      style: TextStyle(color: effectiveForegroundColor),
      child: IconTheme.merge(
        data: IconThemeData(
          size: sidebarTheme.iconSize ?? 16,
          color: effectiveForegroundColor,
        ),
        child: column,
      ),
    );

    // Inside the mobile sheet the sidebar is just its column on its surface.
    if (scope.inSheet) {
      return _landmark(
        landmarkLabel,
        ColoredBox(color: effectiveBackgroundColor, child: content),
      );
    }

    final floating = variant == UnaSidebarVariant.floating;
    // The bars of a `UnaScaffold` above lie over the page and say how much of
    // it they cover in the padding they hand down. The panel runs on under
    // them, as the page does, and its column starts and ends clear of them;
    // a floating panel keeps clear of them altogether.
    final insets = MediaQuery.paddingOf(context);
    final clearOfBars = EdgeInsets.only(top: insets.top, bottom: insets.bottom);
    final floatingMargin =
        (sidebarTheme.floatingMargin ?? const EdgeInsets.all(8)).resolve(
          Directionality.of(context),
        ) +
        (floating ? clearOfBars : EdgeInsets.zero);
    if (!floating && clearOfBars != EdgeInsets.zero) {
      content = Padding(
        padding: clearOfBars,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: content,
        ),
      );
    }

    // The icon rail keeps the content laid out at the expanded width and lets
    // the animated container clip it — the same overflow-hidden semantics the
    // reference gets from CSS. A header that doesn't fit the rail truncates
    // at the clip edge instead of throwing a RenderFlex overflow; the widgets
    // that *should* shrink (menu buttons) do so themselves via
    // `scope.collapsed`, independent of the width they are laid out at.
    if (collapsible == UnaSidebarCollapsible.icon) {
      final innerWidth =
          effectiveWidth - (floating ? floatingMargin.horizontal : 0);
      content = OverflowBox(
        minWidth: innerWidth,
        maxWidth: innerWidth,
        alignment: AlignmentDirectional.centerStart,
        child: content,
      );
    }

    switch (variant) {
      case UnaSidebarVariant.sidebar:
        content = DecoratedBox(
          decoration: BoxDecoration(
            color: effectiveBackgroundColor,
            border: BorderDirectional(
              start: side == UnaSidebarSide.end
                  ? BorderSide(color: effectiveBorderColor)
                  : BorderSide.none,
              end: side == UnaSidebarSide.start
                  ? BorderSide(color: effectiveBorderColor)
                  : BorderSide.none,
            ),
          ),
          child: content,
        );
      case UnaSidebarVariant.floating:
        content = Padding(
          padding: floatingMargin,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: ShadowDecoration.box(
              color: effectiveBackgroundColor,
              borderRadius: sidebarTheme.floatingBorderRadius,
              border: Border.all(color: effectiveBorderColor),
              shadows: sidebarTheme.floatingShadows ?? const [],
            ),
            child: content,
          ),
        );
      case UnaSidebarVariant.inset:
        content = ColoredBox(
          color: effectiveBackgroundColor,
          child: content,
        );
    }

    final open = scope.open;
    final double targetWidth;
    if (collapsible == UnaSidebarCollapsible.none || open) {
      targetWidth = effectiveWidth;
    } else {
      targetWidth = switch (collapsible) {
        UnaSidebarCollapsible.offcanvas => 0,
        // Floating and inset keep their outer margin around the icon rail:
        // `w-[calc(var(--sidebar-width-icon)+(--spacing(4)))]`.
        UnaSidebarCollapsible.icon =>
          effectiveCollapsedWidth +
              (floating || variant == UnaSidebarVariant.inset
                  ? floatingMargin.horizontal
                  : 0),
        UnaSidebarCollapsible.none => effectiveWidth,
      };
    }

    // Offcanvas slides the fixed-width panel out; anchoring it to the inner
    // edge clips the outer part first, like the reference's `left: -width`.
    // Icon mode instead re-lays the content out at the animated width.
    if (collapsible == UnaSidebarCollapsible.offcanvas) {
      content = OverflowBox(
        minWidth: effectiveWidth,
        maxWidth: effectiveWidth,
        alignment: side == UnaSidebarSide.start
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: content,
      );
    }

    // A panel slid off the screen is gone for the keyboard and for
    // assistive technology too: its rows are not Tab stops, and nothing
    // reads them, while it is closed.
    final hidden = collapsible == UnaSidebarCollapsible.offcanvas && !open;
    content = ExcludeFocus(
      excluding: hidden,
      child: ExcludeSemantics(
        excluding: hidden,
        child: _landmark(landmarkLabel, content),
      ),
    );

    return AnimatedContainer(
      duration: duration,
      curve: curve,
      width: targetWidth,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(),
      child: content,
    );
  }

  /// The sidebar as a navigation landmark, named — a screen may have more
  /// than one, and assistive technology lists them by name.
  static Widget _landmark(String label, Widget child) => Semantics(
    container: true,
    explicitChildNodes: true,
    role: SemanticsRole.navigation,
    label: label,
    child: child,
  );
}

/// Hosts a [UnaSidebar] that has no [UnaSidebarScaffold] above it, so that its
/// menu widgets find the [UnaSidebarScope] they read.
///
/// The sidebar is shown the way the scaffold's own sheet shows it: its
/// column on its surface, expanded, as large as it is allowed to be. A
/// [UnaSidebarTrigger] inside closes the panel the sidebar is in — a drawer, a
/// sheet — and does nothing in a page.
class _StandaloneSidebar extends StatefulWidget {
  const _StandaloneSidebar({required this.sidebar});

  final UnaSidebar sidebar;

  @override
  State<_StandaloneSidebar> createState() => _StandaloneSidebarState();
}

class _StandaloneSidebarState extends State<_StandaloneSidebar> {
  late final UnaSidebarController _controller = UnaSidebarController()
    ..setMobileOpen(true)
    ..addListener(_handleToggle);

  ModalRoute<Object?>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  void _handleToggle() {
    if (_controller.isMobileOpen) return;
    // It is always open; being asked to close means leaving.
    _controller.setMobileOpen(true);
    final route = _route;
    if (route is! PopupRoute || !route.isActive) return;
    if (route.isCurrent) {
      route.navigator?.pop();
    } else {
      route.navigator?.removeRoute(route);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sidebar = widget.sidebar;
    return UnaSidebarScope(
      controller: _controller,
      isMobile: true,
      inSheet: true,
      open: true,
      side: sidebar.side,
      variant: sidebar.variant,
      collapsible: sidebar.collapsible,
      collapsedWidth:
          sidebar.collapsedWidth ??
          UnaTheme.of(context).sidebarTheme.collapsedWidth ??
          48,
      child: Builder(
        builder: (context) =>
            sidebar._buildIn(context, UnaSidebarScope.of(context)),
      ),
    );
  }
}

class _SidebarColumn extends StatelessWidget {
  const _SidebarColumn({
    required this.header,
    required this.footer,
    required this.scrollController,
    required this.children,
  });

  final Widget? header;
  final Widget? footer;
  final ScrollController? scrollController;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final sidebarTheme = UnaTheme.of(context).sidebarTheme;
    final contentGap = sidebarTheme.contentGap ?? 8;

    final spaced = <Widget>[
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) SizedBox(height: contentGap),
        children[i],
      ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(
            padding: sidebarTheme.headerPadding ?? const EdgeInsets.all(8),
            child: header,
          ),
        Expanded(
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: spaced,
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: sidebarTheme.footerPadding ?? const EdgeInsets.all(8),
            child: footer,
          ),
      ],
    );
  }
}

/// A ghost icon button that toggles the enclosing sidebar, shadcn/ui's
/// `UnaSidebarTrigger`.
///
/// Assistive technology hears it as "Toggle sidebar", expanded while the
/// sidebar it toggles is open.
class UnaSidebarTrigger extends StatelessWidget {
  /// Creates a trigger for the enclosing sidebar.
  const UnaSidebarTrigger({super.key, this.icon, this.onPressed});

  /// The icon, defaults to `PanelLeft`.
  final Widget? icon;

  /// Called before the sidebar is toggled.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scope = UnaSidebarScope.of(context);
    final radius = theme.radii.sm;
    // The controller, not the scope: the scope does not change when the
    // phone's sheet opens.
    return ListenableBuilder(
      listenable: scope.controller,
      builder: (context, _) {
        final controller = scope.controller;
        final expanded =
            scope.inSheet ||
            (scope.isMobile ? controller.isMobileOpen : controller.isOpen);
        return Pressable(
          semanticContainer: true,
          semanticLabel: UnaLocalizations.of(context).navigation.toggleSidebar,
          // The content says whether the sidebar is open; it has nothing
          // else to say.
          excludeSemantics: false,
          onPressed: () {
            onPressed?.call();
            scope.toggle();
          },
          builder: (context, states) {
            final hot =
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed);
            return Semantics(
              expanded: expanded,
              child: FocusRing(
                visible: states.contains(WidgetState.focused),
                borderRadius: radius,
                child: AnimatedFill(
                  color: hot ? theme.colorScheme.accent : null,
                  borderRadius: radius,
                  child: SizedBox.square(
                    dimension: 28,
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: 16,
                        color: hot
                            ? theme.colorScheme.accentForeground
                            : theme.colorScheme.foreground,
                      ),
                      child: Center(
                        child:
                            icon ??
                            const PhosphorIcon(
                              PhosphorIconsRegular.sidebarSimple,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// The grab strip on the sidebar's inner edge, shadcn/ui's `SidebarRail`.
class _SidebarRail extends StatefulWidget {
  const _SidebarRail();

  @override
  State<_SidebarRail> createState() => _SidebarRailState();
}

class _SidebarRailState extends State<_SidebarRail> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scope = UnaSidebarScope.of(context);
    final borderColor =
        theme.sidebarTheme.borderColor ?? theme.colorScheme.sidebarBorder;

    // The cursor points where clicking will move the edge, like the
    // reference: `[[data-side=left]_&]:cursor-w-resize` flipping to
    // `e-resize` when collapsed, and mirrored on the right side.
    final onLeft =
        (scope.side == UnaSidebarSide.start) ==
        (Directionality.of(context) == TextDirection.ltr);
    final cursor = onLeft == scope.open
        ? SystemMouseCursors.resizeLeft
        : SystemMouseCursors.resizeRight;

    return UnaGestureDetector(
      mouseCursor: cursor,
      // The whole strip toggles, not just the 2px line it highlights —
      // deferring to the child left everything but the hairline untappable.
      behavior: HitTestBehavior.opaque,
      onHover: (value) => setState(() => hovered = value),
      onTap: scope.toggle,
      child: Center(
        child: SizedBox(
          width: 2,
          height: double.infinity,
          child: AnimatedFill(color: hovered ? borderColor : null),
        ),
      ),
    );
  }
}

/// {@template UnaSidebarGroup}
/// A titled section of sidebar content, shadcn/ui's `SidebarGroup` +
/// `SidebarGroupLabel` + `SidebarGroupContent`.
/// {@endtemplate}
class UnaSidebarGroup extends StatelessWidget {
  /// {@macro UnaSidebarGroup}
  const UnaSidebarGroup({
    super.key,
    this.label,
    this.action,
    required this.children,
  });

  /// The group heading; fades out in the icon rail.
  final Widget? label;

  /// A small trailing control on the heading row, shadcn's
  /// `SidebarGroupAction`.
  final Widget? action;

  /// The content of the group, typically a [UnaSidebarMenu].
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final sidebarTheme = UnaTheme.of(context).sidebarTheme;
    final scope = UnaSidebarScope.of(context);
    final collapsed = scope.collapsed;

    // A fixed box around one line of text, so it grows with the text.
    final labelHeight = textScaledMaxHeight(
      context,
      sidebarTheme.groupLabelHeight ?? 32,
    );
    final (duration, curve) = _sidebarMotion(context);

    return Padding(
      padding: sidebarTheme.groupPadding ?? const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null)
            // `-mt-8 opacity-0`: the label slides away and the menu below
            // takes its place.
            AnimatedContainer(
              duration: duration,
              curve: curve,
              height: collapsed ? 0 : labelHeight,
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(),
              child: AnimatedOpacity(
                duration: duration,
                curve: curve,
                opacity: collapsed ? 0 : 1,
                // Gone from the rail, so its action is no Tab stop there
                // and the label is not read.
                child: ExcludeFocus(
                  excluding: collapsed,
                  child: ExcludeSemantics(
                    excluding: collapsed,
                    child: OverflowBox(
                      minHeight: labelHeight,
                      maxHeight: labelHeight,
                      alignment: Alignment.bottomCenter,
                      child: _GroupLabelRow(label: label!, action: action),
                    ),
                  ),
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

class _GroupLabelRow extends StatelessWidget {
  const _GroupLabelRow({required this.label, this.action});

  final Widget label;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final sidebarTheme = theme.sidebarTheme;
    final labelStyle =
        sidebarTheme.groupLabelTextStyle ?? theme.textTheme.muted;

    return Padding(
      padding:
          sidebarTheme.groupLabelPadding ??
          const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(
            child: DefaultTextStyle.merge(
              style: labelStyle,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              child: label,
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// A vertical list of menu rows, shadcn/ui's `SidebarMenu`.
class UnaSidebarMenu extends StatelessWidget {
  /// Creates a menu with the given rows.
  const UnaSidebarMenu({super.key, required this.children});

  /// The rows, typically [UnaSidebarMenuButton]s.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gap = UnaTheme.of(context).sidebarTheme.menuGap ?? 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          children[i],
        ],
      ],
    );
  }
}

/// {@template UnaSidebarMenuButton}
/// A row in a sidebar menu, shadcn/ui's `SidebarMenuButton`.
///
/// Renders an icon, a label and an optional trailing widget; highlights with
/// the sidebar accent on hover, press and when [selected]. In the icon rail
/// it shrinks to a square and, when [tooltip] is given, shows the label as a
/// tooltip instead.
/// {@endtemplate}
class UnaSidebarMenuButton extends StatelessWidget {
  /// {@macro UnaSidebarMenuButton}
  const UnaSidebarMenuButton({
    super.key,
    this.onPressed,
    this.leading,
    required this.child,
    this.trailing,
    this.selected = false,
    this.size = UnaSidebarMenuButtonSize.regular,
    this.variant = UnaSidebarMenuButtonVariant.standard,
    this.tooltip,
    this.focusNode,
    this.enabled = true,
  });

  /// Called when the row is tapped. Not called when [enabled] is false.
  final VoidCallback? onPressed;

  /// The icon at the start of the row.
  final Widget? leading;

  /// The label. Clipped, not wrapped, when space runs out.
  final Widget child;

  /// A badge or action at the end of the row; hidden in the icon rail.
  final Widget? trailing;

  /// Whether this row is the current one; keeps the accent highlight.
  final bool selected;

  /// The height and text size of the row. Defaults to
  /// [UnaSidebarMenuButtonSize.regular].
  ///
  /// {@template UnaSidebarMenuButton.height}
  /// Height of a menu button, shadcn's `h-8`.
  /// {@endtemplate}
  final UnaSidebarMenuButtonSize size;

  /// The visual variant. Defaults to [UnaSidebarMenuButtonVariant.standard].
  final UnaSidebarMenuButtonVariant variant;

  /// Shown next to the icon rail when collapsed.
  final String? tooltip;

  /// The focus node of the row. When null, the row creates its own.
  final FocusNode? focusNode;

  /// Whether the row reacts to input. A disabled row is faded and cannot get
  /// focus. Defaults to true.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final sidebarTheme = theme.sidebarTheme;
    final scope = UnaSidebarScope.of(context);
    final collapsed = scope.collapsed;

    final (duration, curve) = _sidebarMotion(context);

    final expandedHeight = switch (size) {
      UnaSidebarMenuButtonSize.sm => sidebarTheme.menuButtonHeightSm ?? 28,
      UnaSidebarMenuButtonSize.regular => sidebarTheme.menuButtonHeight ?? 32,
      UnaSidebarMenuButtonSize.lg => sidebarTheme.menuButtonHeightLg ?? 48,
    };

    // In the icon rail every size becomes a square that fills the rail's
    // inner width: `size-8! p-2!`.
    final groupPadding = (sidebarTheme.groupPadding ?? const EdgeInsets.all(8))
        .resolve(
          Directionality.of(context),
        );
    final collapsedSize = scope.collapsedWidth - groupPadding.horizontal;
    final iconSize = sidebarTheme.iconSize ?? 16;

    // The style's height is a floor once text is scaled: the row grows to
    // a line of scaled text rather than cutting its label off. The rail's
    // square holds an icon and stays a square.
    final heightConstraints = collapsed
        ? BoxConstraints.tightFor(height: collapsedSize)
        : BoxConstraints(
            minHeight: expandedHeight,
            maxHeight: textScaledMaxHeight(context, expandedHeight),
          );
    final padding = collapsed
        ? EdgeInsets.symmetric(
            horizontal: math.max(0, (collapsedSize - iconSize) / 2),
          )
        : (sidebarTheme.menuButtonPadding ??
              const EdgeInsets.symmetric(horizontal: 8));

    final textStyle = switch (size) {
      UnaSidebarMenuButtonSize.sm =>
        sidebarTheme.menuButtonTextStyleSm ??
            sidebarTheme.menuButtonTextStyle ??
            theme.textTheme.small,
      _ => sidebarTheme.menuButtonTextStyle ?? theme.textTheme.small,
    };

    final accent = sidebarTheme.accentColor ?? theme.colorScheme.sidebarAccent;
    final accentForeground =
        sidebarTheme.accentForegroundColor ??
        theme.colorScheme.sidebarAccentForeground;
    final foreground =
        sidebarTheme.foregroundColor ?? theme.colorScheme.sidebarForeground;

    final radius = sidebarTheme.menuButtonBorderRadius ?? theme.radii.sm;
    final gap = sidebarTheme.menuButtonGap ?? 8;

    final outline = variant == UnaSidebarMenuButtonVariant.outline;
    final borderColor =
        sidebarTheme.borderColor ?? theme.colorScheme.sidebarBorder;

    final ringColor = sidebarTheme.ringColor ?? theme.colorScheme.sidebarRing;
    final ringWidth = sidebarTheme.ringWidth ?? 2;

    Widget content(Set<WidgetState> states) {
      final highlighted =
          enabled &&
          (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed) ||
              selected);
      final contentColor = highlighted ? accentForeground : foreground;

      // Every fixed-width part after the icon animates to zero on the same
      // timeline as the button's width, so at any point of the collapse the
      // row's minimum width fits the animated bounds — a plain SizedBox gap
      // (or an instantly-dropped trailing) overflows the 16px inner width of
      // the 32px square.
      Widget row = Row(
        children: [
          if (leading != null) ...[
            IconTheme.merge(
              data: IconThemeData(size: iconSize, color: contentColor),
              child: leading!,
            ),
            AnimatedContainer(
              duration: duration,
              curve: curve,
              width: collapsed ? 0 : gap,
            ),
          ],
          Expanded(
            child: DefaultTextStyle.merge(
              style: textStyle.copyWith(
                color: contentColor,
                fontWeight: selected ? FontWeight.w500 : null,
              ),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              child: child,
            ),
          ),
          // The reference hides badges and actions in the icon rail; here
          // they shrink away instead of vanishing, for the same
          // fits-at-every-frame reason.
          if (trailing != null)
            ClipRect(
              child: AnimatedAlign(
                duration: duration,
                curve: curve,
                alignment: AlignmentDirectional.centerEnd,
                widthFactor: collapsed ? 0 : 1,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: gap),
                  child: IconTheme.merge(
                    data: IconThemeData(size: iconSize, color: contentColor),
                    child: DefaultTextStyle.merge(
                      style: textStyle.copyWith(color: contentColor),
                      // An action in the row is not reached in the rail.
                      child: ExcludeFocus(
                        excluding: collapsed,
                        child: trailing!,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );

      if (leading == null && collapsed) {
        // Nothing to shrink to: keep the label clipped instead of an empty
        // box.
        row = Center(child: row);
      }

      return Decorator(
        focused: states.contains(WidgetState.focused),
        decoration: UnaDecoration(
          border: UnaBorder.all(borderRadius: radius, width: 0),
          secondaryFocusedBorder: UnaBorder.all(
            borderRadius: radius.add(BorderRadius.circular(ringWidth)),
            width: ringWidth,
            offset: ringWidth,
            color: ringColor,
          ),
        ),
        // The sidebar lays its content out at the expanded width even
        // while the rail is collapsed (see UnaSidebar), so the square form
        // needs an explicit width; the LayoutBuilder below supplies the
        // expanded target so both ends of the animation are finite.
        child: LayoutBuilder(
          builder: (context, constraints) {
            final expandedWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : null;
            return AnimatedContainer(
              duration: duration,
              curve: curve,
              width: collapsed ? collapsedSize : expandedWidth,
              constraints: heightConstraints,
              padding: padding,
              decoration: ShadowDecoration.box(
                color: highlighted
                    ? accent
                    : outline
                    ? theme.colorScheme.background
                    : null,
                borderRadius: radius,
                // `shadow-[0_0_0_1px_...]`: a spread-only shadow, which the
                // CSS clip turns into a crisp hairline ring outside the
                // button without taking part in layout.
                shadows: outline
                    ? [
                        BoxShadow(
                          color: highlighted ? accent : borderColor,
                          spreadRadius: 1,
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
              child: row,
            );
          },
        ),
      );
    }

    Widget button = Pressable(
      // A row with no callback is still a Tab stop, as it always was; only
      // `enabled: false` takes it out.
      enabled: enabled,
      onPressed: enabled ? onPressed : null,
      selected: selected,
      focusNode: focusNode,
      semanticContainer: true,
      pressScale: 1,
      builder: (context, states) => content(states),
    );

    if (!enabled) {
      button = Opacity(opacity: theme.disabledOpacity, child: button);
    }

    if (tooltip != null && collapsed && !scope.isMobile) {
      // The tooltip hangs off the button's inner side — away from the
      // screen edge the rail sits on — with the arrow pointing back at it.
      final towardEnd = scope.side == UnaSidebarSide.start;
      final physicalRight =
          towardEnd == (Directionality.of(context) == TextDirection.ltr);
      button = UnaTooltip(
        anchor: Anchor(
          childAlignment: towardEnd
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          overlayAlignment: towardEnd
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.centerEnd,
          offset: Offset(physicalRight ? 8 : -8, 0),
        ),
        arrowDirection: physicalRight
            ? AxisDirection.left
            : AxisDirection.right,
        builder: (context) => Text(tooltip!),
        child: button,
      );
    }

    // Pin the (possibly square) button to the start edge: its parent stays at
    // the expanded width in the icon rail, and stretch would re-widen it.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: button,
    );
  }
}

/// A count or status marker at the end of a menu row, shadcn/ui's
/// `UnaSidebarMenuBadge`.
class UnaSidebarMenuBadge extends StatelessWidget {
  /// Creates a badge that shows [child].
  const UnaSidebarMenuBadge({super.key, required this.child});

  /// The content of the badge, usually a short text.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final sidebarTheme = theme.sidebarTheme;
    return Container(
      height: 20,
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      child: DefaultTextStyle.merge(
        style: sidebarTheme.badgeTextStyle ?? theme.textTheme.small,
        child: child,
      ),
    );
  }
}

/// A small hover-accent icon control, shadcn/ui's `SidebarMenuAction` and
/// `SidebarGroupAction`: put it in a menu button's `trailing` or a group's
/// `action` slot.
class UnaSidebarMenuAction extends StatelessWidget {
  /// Creates an action button that shows [icon].
  const UnaSidebarMenuAction({
    super.key,
    required this.icon,
    this.onPressed,
    this.semanticLabel,
  });

  /// The icon to show, sized by the sidebar theme's icon size.
  final Widget icon;

  /// Called when the action is tapped. Null disables the action.
  final VoidCallback? onPressed;

  /// The label read by screen readers.
  final String? semanticLabel;

  /// The side of the square that takes a tap: larger than the 20-point
  /// control drawn in it, the smallest target WCAG allows.
  static const double _hitSize = 24;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final sidebarTheme = theme.sidebarTheme;
    final accent = sidebarTheme.accentColor ?? theme.colorScheme.sidebarAccent;
    final accentForeground =
        sidebarTheme.accentForegroundColor ??
        theme.colorScheme.sidebarAccentForeground;
    final foreground =
        sidebarTheme.foregroundColor ?? theme.colorScheme.sidebarForeground;
    final radius = sidebarTheme.menuButtonBorderRadius ?? theme.radii.sm;

    return Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      semanticContainer: true,
      builder: (context, states) {
        final hot =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        return SizedBox.square(
          dimension: _hitSize,
          child: Center(
            child: FocusRing(
              visible: states.contains(WidgetState.focused),
              borderRadius: radius,
              child: AnimatedFill(
                color: hot ? accent : null,
                borderRadius: radius,
                child: SizedBox.square(
                  dimension: 20,
                  child: IconTheme.merge(
                    data: IconThemeData(
                      size: sidebarTheme.iconSize ?? 16,
                      color: hot ? accentForeground : foreground,
                    ),
                    child: Center(child: icon),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// An indented, bordered list nested under a menu row, shadcn/ui's
/// `UnaSidebarMenuSub`. Hidden entirely in the icon rail.
class UnaSidebarMenuSub extends StatelessWidget {
  /// Creates a sub-menu with the given rows.
  const UnaSidebarMenuSub({super.key, required this.children});

  /// The rows, typically [UnaSidebarMenuSubButton]s.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final sidebarTheme = theme.sidebarTheme;
    final scope = UnaSidebarScope.of(context);
    if (scope.collapsed) return const SizedBox.shrink();

    final borderColor =
        sidebarTheme.borderColor ?? theme.colorScheme.sidebarBorder;
    final gap = sidebarTheme.menuGap ?? 4;

    return Container(
      margin:
          sidebarTheme.subMenuMargin ??
          const EdgeInsets.symmetric(horizontal: 14),
      padding:
          sidebarTheme.subMenuPadding ??
          const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        border: BorderDirectional(start: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A row inside a [UnaSidebarMenuSub], shadcn/ui's `SidebarMenuSubButton`.
class UnaSidebarMenuSubButton extends StatelessWidget {
  /// Creates a sub-menu row.
  const UnaSidebarMenuSubButton({
    super.key,
    this.onPressed,
    this.leading,
    required this.child,
    this.selected = false,
    this.small = false,
    this.focusNode,
  });

  /// Called when the row is tapped.
  final VoidCallback? onPressed;

  /// The icon at the start of the row.
  final Widget? leading;

  /// The label.
  final Widget child;

  /// Whether this row is the current one; keeps the accent highlight.
  /// Defaults to false.
  final bool selected;

  /// Whether to render at the `sm` (text-xs) size.
  final bool small;

  /// The focus node of the row. When null, the row creates its own.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final sidebarTheme = theme.sidebarTheme;

    final accent = sidebarTheme.accentColor ?? theme.colorScheme.sidebarAccent;
    final accentForeground =
        sidebarTheme.accentForegroundColor ??
        theme.colorScheme.sidebarAccentForeground;
    final foreground =
        sidebarTheme.foregroundColor ?? theme.colorScheme.sidebarForeground;

    var textStyle = sidebarTheme.subButtonTextStyle ?? theme.textTheme.small;
    if (small) textStyle = textStyle.copyWith(fontSize: 12);

    final ringColor = sidebarTheme.ringColor ?? theme.colorScheme.sidebarRing;
    final ringWidth = sidebarTheme.ringWidth ?? 2;
    final radius = sidebarTheme.menuButtonBorderRadius ?? theme.radii.sm;
    final gap = sidebarTheme.menuButtonGap ?? 8;
    final height = sidebarTheme.subButtonHeight ?? 28;

    return Pressable(
      // A Tab stop with or without a callback, as it always was.
      enabled: true,
      onPressed: onPressed,
      selected: selected,
      focusNode: focusNode,
      semanticContainer: true,
      pressScale: 1,
      builder: (context, states) {
        final highlighted =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed) ||
            selected;
        final contentColor = highlighted ? accentForeground : foreground;
        return Decorator(
          focused: states.contains(WidgetState.focused),
          decoration: UnaDecoration(
            border: UnaBorder.all(borderRadius: radius, width: 0),
            secondaryFocusedBorder: UnaBorder.all(
              borderRadius: radius.add(BorderRadius.circular(ringWidth)),
              width: ringWidth,
              offset: ringWidth,
              color: ringColor,
            ),
          ),
          child: Container(
            // A floor once text is scaled, so the label is not cut off.
            constraints: BoxConstraints(
              minHeight: height,
              maxHeight: textScaledMaxHeight(context, height),
            ),
            padding:
                sidebarTheme.subButtonPadding ??
                const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: highlighted ? accent : null,
              borderRadius: radius,
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  IconTheme.merge(
                    // `[&>svg]:text-sidebar-accent-foreground`: sub icons
                    // always take the accent foreground.
                    data: IconThemeData(
                      size: sidebarTheme.iconSize ?? 16,
                      color: accentForeground,
                    ),
                    child: leading!,
                  ),
                  SizedBox(width: gap),
                ],
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: textStyle.copyWith(color: contentColor),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A placeholder menu row while content loads, shadcn/ui's
/// `UnaSidebarMenuSkeleton`.
class UnaSidebarMenuSkeleton extends StatefulWidget {
  /// Creates a placeholder row.
  const UnaSidebarMenuSkeleton({super.key, this.showIcon = false});

  /// Whether to show a square placeholder for the icon. Defaults to false.
  final bool showIcon;

  @override
  State<UnaSidebarMenuSkeleton> createState() => _SidebarMenuSkeletonState();
}

class _SidebarMenuSkeletonState extends State<UnaSidebarMenuSkeleton> {
  // Random width between 50% and 90%, stable for this row's lifetime.
  final widthFactor = 0.5 + math.Random().nextDouble() * 0.4;

  @override
  Widget build(BuildContext context) {
    final sidebarTheme = UnaTheme.of(context).sidebarTheme;
    final iconSize = sidebarTheme.iconSize ?? 16;
    final gap = sidebarTheme.menuButtonGap ?? 8;
    return Container(
      height: sidebarTheme.menuButtonHeight ?? 32,
      padding:
          sidebarTheme.menuButtonPadding ??
          const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          if (widget.showIcon) ...[
            UnaSkeleton(width: iconSize, height: iconSize),
            SizedBox(width: gap),
          ],
          Expanded(
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: widthFactor,
              child: const UnaSkeleton(height: 16),
            ),
          ),
        ],
      ),
    );
  }
}

/// A hairline between sidebar sections, shadcn/ui's `SidebarSeparator`.
class UnaSidebarDivider extends StatelessWidget {
  /// Creates a separator.
  const UnaSidebarDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaDivider(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: theme.sidebarTheme.borderColor ?? theme.colorScheme.sidebarBorder,
    );
  }
}
