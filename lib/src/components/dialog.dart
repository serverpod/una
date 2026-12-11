import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:boxy/flex.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/button.dart';
import 'package:una/src/components/icon_button.dart';
import 'package:una/src/i18n/localizations_delegate.dart';
import 'package:una/src/icons/phosphor_icons.dart';
import 'package:una/src/liquid_glass/liquid_glass.dart';
import 'package:una/src/theme/components/button.dart';
import 'package:una/src/theme/components/dialog.dart';
import 'package:una/src/theme/form_factor.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/theme/themes/shadows.dart';
import 'package:una/src/utils/backdrop.dart';
import 'package:una/src/utils/barrier.dart';
import 'package:una/src/utils/entrance.dart';
import 'package:una/src/utils/expanded_actions_theme.dart';
import 'package:una/src/utils/extensions/text_style.dart';
import 'package:una/src/utils/hit_area.dart';
import 'package:una/src/utils/margin_clip.dart';
import 'package:una/src/utils/position.dart';
import 'package:una/src/utils/route_theme.dart';
import 'package:una/src/utils/separated_iterable.dart';
import 'package:una/src/utils/shadow.dart';

/// {@template UnaDialogRoute}
/// A custom dialog route that allows specifying a `reverseTransitionDuration`.
/// Tapping the barrier pops the route when [barrierDismissible] is true.
///
/// Used internally by [showUnaDialog].
/// {@endtemplate}
class UnaDialogRoute<T> extends PopupRoute<T> {
  /// {@macro UnaDialogRoute}
  UnaDialogRoute({
    required this.pageBuilder,
    this.barrierDismissible = true,
    this.barrierLabel,
    this.barrierColor = const Color(0x1a000000),
    this.barrierBlurSigma = 2,
    this.transitionDuration = const Duration(milliseconds: 200),
    this.reverseTransitionDuration = const Duration(milliseconds: 200),
    this.transitionBuilder,
    this.anchorPoint,
    this.opaque = false,
    super.settings,
  });

  /// Builds the content of the route, usually a [UnaDialog].
  final WidgetBuilder pageBuilder;

  @override
  final bool barrierDismissible;

  @override
  final String? barrierLabel;

  @override
  final Color? barrierColor;

  /// {@template UnaDialog.barrierBlurSigma}
  /// The gaussian blur applied to whatever is behind the barrier, shadcn/ui's
  /// `backdrop-blur-xs`.
  ///
  /// Zero disables it. A blurred barrier is what lets the colour stay as light
  /// as `black/10` and still separate the dialog from the page.
  /// {@endtemplate}
  final double barrierBlurSigma;

  @override
  final Duration transitionDuration;

  @override
  final Duration reverseTransitionDuration;

  /// Builds the enter and exit transition. Defaults to a fade.
  final RouteTransitionsBuilder? transitionBuilder;

  /// Not used by this route. It is kept to match the arguments of
  /// [showUnaDialog].
  final Offset? anchorPoint;

  @override
  final bool opaque;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Builder(builder: pageBuilder);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final content = transitionBuilder != null
        ? transitionBuilder!(context, animation, secondaryAnimation, child)
        : FadeTransition(opacity: animation, child: child);

    if (barrierBlurSigma <= 0) return content;

    return Stack(children: [_barrierBlur(animation), content]);
  }

  Widget? _blurLayer;
  Animation<double>? _blurAnimation;

  /// The blur behind the dialog, growing with [animation].
  ///
  /// The framework calls [buildTransitions] on every tick; the layer is made
  /// once per animation and handed back as the same widget, so a tick
  /// rebuilds it through its own listener only, not a second time from
  /// above.
  ///
  /// The filter sits above the barrier and below the dialog, and grows with
  /// the route so the page does not snap out of focus. It is not faded in:
  /// under an opacity layer a backdrop filter samples that layer, which is
  /// empty, so on some renderers the blur was missing for the whole
  /// transition and appeared at its end. It must not hit-test either: the
  /// ColoredBox that gives the filter its extent is opaque to taps even
  /// when fully transparent, and without the IgnorePointer it eats the
  /// outside tap that should reach the ModalBarrier and dismiss the route.
  Widget _barrierBlur(Animation<double> animation) {
    final cached = _blurLayer;
    if (cached != null && identical(animation, _blurAnimation)) return cached;
    _blurAnimation = animation;
    return _blurLayer = Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: animation,
          child: const ColoredBox(color: Color(0x00000000)),
          builder: (context, child) {
            final sigma = barrierBlurSigma * animation.value;
            return BackdropFilter(
              enabled: sigma > 0,
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

/// How a dialog leaves: a fade, and a slight shrink, on the exit curve.
@immutable
class _DialogExit {
  const _DialogExit({
    required this.duration,
    required this.curve,
    required this.scale,
  });

  /// The exit for [motion]: quicker than the entrance, and with reduced
  /// motion a short fade.
  factory _DialogExit.of(Motion motion) => _DialogExit(
    duration: motion.normal <= Duration.zero
        ? Duration.zero
        : (motion.reduced ? motion.fast : motion.normal),
    curve: motion.exit,
    scale: motion.reduced ? 1 : (1 + motion.overlayScale) / 2,
  );

  final Duration duration;
  final Curve curve;

  /// The scale the dialog shrinks to while it fades.
  final double scale;

  @override
  bool operator ==(Object other) =>
      other is _DialogExit &&
      other.duration == duration &&
      other.curve == curve &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(duration, curve, scale);
}

/// Plays a dialog's entrance and exit around the route's content.
///
/// A route's transition is rebuilt on every tick of its animation, each
/// time around a new [child]. Building the animation there made every
/// render object below drop its listener and subscribe again sixty times a
/// second. Here it is made once per direction and kept, with a
/// [_RouteChildSlot] where the content goes: a tick reaches the slot through
/// [_RouteChild] and leaves the motion alone.
class _DialogTransition extends StatefulWidget {
  const _DialogTransition({
    required this.animation,
    required this.enter,
    required this.exit,
    required this.child,
  });

  /// The route's animation. Only its status is read: the dialog moves on a
  /// controller of its own, for the lengths the route was given.
  final Animation<double> animation;

  final EntranceSpec enter;
  final _DialogExit exit;
  final Widget child;

  @override
  State<_DialogTransition> createState() => _DialogTransitionState();
}

class _DialogTransitionState extends State<_DialogTransition> {
  Widget? _animated;
  bool _entering = false;

  @override
  void didUpdateWidget(_DialogTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enter != oldWidget.enter || widget.exit != oldWidget.exit) {
      _animated = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // The status changes on a tick, so the rebuild that tick causes is
    // enough to see it; no listener of its own.
    final status = widget.animation.status;
    var content = _animated;
    if (status == AnimationStatus.completed) {
      // At rest the dialog is under no transform at all.
      content = const _RouteChildSlot();
    } else {
      final entering = status == AnimationStatus.forward;
      if (content == null || entering != _entering) {
        _entering = entering;
        content = _animated = _DialogMotion(
          entering: entering,
          enter: widget.enter,
          exit: widget.exit,
          child: const _RouteChildSlot(),
        );
      }
    }
    return _RouteChild(routeChild: widget.child, child: content);
  }
}

/// The dialog on its way in or on its way out.
///
/// One controller for both: it starts after the frame that first builds
/// this widget, and starts over at once when the direction changes — a
/// dialog closed before it had arrived.
class _DialogMotion extends StatefulWidget {
  const _DialogMotion({
    required this.entering,
    required this.enter,
    required this.exit,
    required this.child,
  });

  final bool entering;
  final EntranceSpec enter;
  final _DialogExit exit;
  final Widget child;

  @override
  State<_DialogMotion> createState() => _DialogMotionState();
}

class _DialogMotionState extends State<_DialogMotion>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );

  Duration get _duration =>
      widget.entering ? widget.enter.duration : widget.exit.duration;

  /// How far in the entrance had got when the exit took over: the exit
  /// starts there rather than jumping back into full view.
  ({double opacity, double scale}) _exitFrom = (opacity: 1, scale: 1);

  /// The exit's fade and shrink, made when the exit they are for changes:
  /// an animation made in `build` is a new listener on every build.
  _DialogExit? _exitFor;
  late Animation<double> _exitFade;
  late Animation<double> _exitScale;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.forward(from: 0);
    });
  }

  @override
  void didUpdateWidget(_DialogMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entering && !widget.entering) {
      _exitFrom = oldWidget.enter.isInstant
          ? (opacity: 1, scale: 1)
          : OverlayEntrance.paintedAt(
              _controller,
              oldWidget.enter,
              Motion.of(context),
            );
      _exitFor = null;
    }
    final duration = _duration;
    if (widget.entering != oldWidget.entering ||
        duration != _controller.duration) {
      _controller
        ..duration = duration
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Either way the fade goes through a host: a glass dialog takes it
    // over; see [BackdropFade].
    if (widget.entering) {
      if (widget.enter.isInstant) return widget.child;
      return OverlayEntrance(
        controller: _controller,
        spec: widget.enter,
        autoPlay: false,
        child: widget.child,
      );
    }
    final exit = widget.exit;
    if (exit.duration <= Duration.zero) return widget.child;
    if (exit != _exitFor) {
      _exitFor = exit;
      final from = _exitFrom;
      final progress = _controller.drive(CurveTween(curve: exit.curve));
      _exitFade = progress.drive(Tween<double>(begin: from.opacity, end: 0));
      // A dialog that had not grown as far as the exit shrinks to stays
      // the size it was.
      _exitScale = progress.drive(
        Tween<double>(
          begin: from.scale,
          end: math.min(from.scale, exit.scale),
        ),
      );
    }
    final Widget faded = BackdropFadeHost(
      opacity: _exitFade,
      child: widget.child,
    );
    if (exit.scale == 1 && _exitFrom.scale == 1) return faded;
    return ScaleTransition(scale: _exitScale, child: faded);
  }
}

/// Carries a route's content past widgets that must not be rebuilt for it.
class _RouteChild extends InheritedWidget {
  const _RouteChild({required this.routeChild, required super.child});

  final Widget routeChild;

  @override
  bool updateShouldNotify(_RouteChild oldWidget) =>
      routeChild != oldWidget.routeChild;
}

/// Where the content carried by the nearest [_RouteChild] is built.
class _RouteChildSlot extends StatelessWidget {
  const _RouteChildSlot();

  @override
  Widget build(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RouteChild>()!.routeChild;
}

/// Shows a [UnaDialog] as a modal route.
///
/// The dialog scales up out of the middle of the screen and leaves faster
/// than it came, on the theme's motion tokens (`Motion.of`); the barrier's
/// tint and blur ramp with the route. The future completes with the value
/// the route was popped with.
///
/// The [builder] returns the dialog — `UnaDialog(...)` or
/// `UnaDialog.alert(...)`; the variant is the widget's to state. The barrier is
/// styled by `UnaThemeData.primaryDialogTheme` for both.
Future<T?> showUnaDialog<T>({
  /// The build context in which to show the dialog.
  required BuildContext context,

  /// The builder function to create the dialog content.
  required WidgetBuilder builder,

  /// Whether the dialog can be dismissed by tapping outside the barrier.
  /// Defaults to true.
  bool barrierDismissible = true,

  /// The color of the barrier behind the dialog.
  ///
  /// Defaults to `UnaDialogTheme.barrierColor` — shadcn's `bg-black/10`,
  /// which works because the barrier is also blurred. In a phone's browser,
  /// where the barrier is not blurred by default, it is deepened two and a
  /// half times (see `UnaDialogTheme.barrierBlurInMobileBrowser`).
  Color? barrierColor,

  /// The gaussian blur applied behind the barrier.
  ///
  /// Defaults to `UnaDialogTheme.barrierBlurSigma`, which a phone's
  /// browser leaves out unless `UnaDialogTheme.barrierBlurInMobileBrowser`
  /// is true. A blur given here is applied everywhere.
  double? barrierBlurSigma,

  /// The accessibility label for the barrier, which dismisses the dialog.
  /// Defaults to the localized "Dismiss".
  String? barrierLabel,

  /// Whether to use the root navigator for routing.
  /// Defaults to true.
  bool useRootNavigator = true,

  /// Optional route settings for navigation.
  RouteSettings? routeSettings,

  /// The anchor point for positioning the dialog.
  Offset? anchorPoint,

  /// Whether the route occludes the routes behind it.
  /// When false, [MediaQuery.viewInsetsOf] from the host scaffold will be
  /// available in the dialog context, allowing keyboard-aware content.
  /// Defaults to true (standard dialog behavior).
  bool opaque = false,
}) {
  // The dialog scales up out of the middle of the screen while the route
  // ramps the barrier's tint and blur behind it, and leaves faster than it
  // came. With reduced motion both are a short fade; with none, nothing.
  final motion = Motion.of(context);
  final enter = EntranceSpec.of(motion);
  final exit = _DialogExit.of(motion);

  final ambientTheme = UnaTheme.of(context, listen: false);
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final barrier = resolveBarrier(
    ambientTheme,
    color: barrierColor,
    blurSigma: barrierBlurSigma,
  );

  return navigator.push(
    UnaDialogRoute(
      // Themed like the place it was opened from, or following the app's
      // theme live; see [routeThemedBuilder].
      pageBuilder: routeThemedBuilder(
        opener: context,
        navigator: navigator,
        builder: builder,
      ),
      barrierColor: barrier.color,
      barrierBlurSigma: barrier.blurSigma,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel ?? UnaLocalizations.of(context).dialog.dismiss,
      anchorPoint: anchorPoint,
      settings: routeSettings,
      opaque: opaque,
      // The route lasts as long as the dialog takes either way.
      transitionDuration: enter.duration,
      reverseTransitionDuration: exit.duration,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return _DialogTransition(
          animation: animation,
          enter: enter,
          exit: exit,
          child: child,
        );
      },
    ),
  );
}

/// Variants available for the [UnaDialog] widget.
enum UnaDialogVariant {
  /// A standard dialog. Like an alert it has no close button unless it is
  /// given one (`showCloseButton` or `closeButton`): it is dismissed by a tap
  /// on the barrier, by Escape, or by one of its actions.
  primary,

  /// A dialog that needs a response. It has no close button by default, so the
  /// user picks one of the actions. Styled by `alertDialogTheme`.
  alert,
}

/// A customizable dialog widget for displaying content and actions.
///
/// The [UnaDialog] widget provides a styled container for presenting a title,
/// description, custom content, and actions in a modal format. It supports
/// variants (primary and alert) and integrates with [UnaTheme] for styling.
/// Pass `variant:` or use [UnaDialog.alert], the shortcut for the alert
/// variant.
class UnaDialog extends StatelessWidget {
  /// Creates a dialog: the primary variant unless [variant] says otherwise.
  const UnaDialog({
    super.key,
    this.variant = UnaDialogVariant.primary,
    this.title,
    this.description,
    this.child,
    this.actions = const [],
    this.showCloseButton,
    this.closeIcon,
    this.closeButton,
    this.onDismissed,
    this.semanticLabel,
    this.autofocus = true,
    this.scrollable,
    this.useSafeArea,
    this.titlePinned,
    this.descriptionPinned,
    this.actionsPinned,
    this.style,
  });

  /// Creates an alert variant dialog widget, typically for warnings or
  /// critical messages.
  const UnaDialog.alert({
    super.key,
    this.title,
    this.description,
    this.child,
    this.actions = const [],
    this.showCloseButton,
    this.closeIcon,
    this.closeButton,
    this.onDismissed,
    this.semanticLabel,
    this.autofocus = true,
    this.scrollable,
    this.useSafeArea,
    this.titlePinned,
    this.descriptionPinned,
    this.actionsPinned,
    this.style,
  }) : variant = UnaDialogVariant.alert;

  /// {@template UnaDialog.title}
  /// The title widget displayed at the top of the dialog.
  /// Typically a [Text] widget, styled with the theme’s large text style.
  /// {@endtemplate}
  final Widget? title;

  /// {@template UnaDialog.description}
  /// The description widget displayed below the title.
  /// Typically a [Text] widget, styled with the theme’s muted style.
  /// {@endtemplate}
  final Widget? description;

  /// {@template UnaDialog.child}
  /// The main content widget of the dialog, displayed below the description.
  /// Expands to fill available space if scrollable.
  /// {@endtemplate}
  final Widget? child;

  /// {@template UnaDialog.variant}
  /// The variant of the dialog, either [UnaDialogVariant.primary] or
  /// [UnaDialogVariant.alert]. Determines the visual style applied through the
  /// [UnaTheme].
  /// {@endtemplate}
  final UnaDialogVariant variant;

  /// {@template UnaDialog.actions}
  /// The list of action widgets displayed at the bottom of the dialog.
  /// Typically buttons, laid out along the theme's `actionsAxis`.
  /// Defaults to an empty list if not specified.
  /// {@endtemplate}
  final List<Widget> actions;

  /// {@template UnaDialog.showCloseButton}
  /// Whether the dialog has a close button in its top end corner.
  ///
  /// Null, the default, follows the theme, and the built-in themes say no:
  /// a dialog is closed by one of its actions — a Cancel or Close button —
  /// by Escape or by a tap outside. Leave it off for any dialog a tap
  /// outside dismisses; it is for one shown with `barrierDismissible:
  /// false` that has no action to leave by.
  /// {@endtemplate}
  final bool? showCloseButton;

  /// {@template UnaDialog.closeIcon}
  /// The icon of the close button; a cross by default. Shown when
  /// [showCloseButton] is true.
  /// {@endtemplate}
  final Widget? closeIcon;

  /// {@template UnaDialog.closeButton}
  /// A widget that stands in for the close button, shown in the dialog's
  /// top end corner whatever [showCloseButton] says. It closes the dialog
  /// itself; [closeIcon] and [onDismissed] are not used.
  /// {@endtemplate}
  final Widget? closeButton;

  /// {@template UnaDialog.onDismissed}
  /// Called when the user dismisses the dialog with the default close
  /// button, in place of `Navigator.maybePop`, which respects a `PopScope`
  /// around the dialog. Not used when [closeButton] replaces the button.
  /// {@endtemplate}
  final VoidCallback? onDismissed;

  /// {@template UnaDialog.semanticLabel}
  /// The accessible name of the dialog, announced when it opens.
  ///
  /// Defaults to null, in which case the [title] names it.
  /// {@endtemplate}
  final String? semanticLabel;

  /// {@template UnaDialog.autofocus}
  /// Whether the dialog puts the keyboard focus on one of its controls when
  /// it opens, defaults to true: the first one, or in an alert dialog the
  /// first action that is not destructive (a Cancel before a Delete).
  ///
  /// A text field is passed over, so that opening a dialog does not bring
  /// up the on-screen keyboard; give the field `autofocus` for that. Nor is
  /// anything moved when a control inside took the focus by itself.
  /// {@endtemplate}
  final bool autofocus;

  /// Overrides of the variant's `UnaDialogTheme` for this dialog: its size
  /// and placement, padding and gaps, fill, filter, border, corners,
  /// shadows, the styles and alignment of its text, how its actions are
  /// laid out and where its close button sits. It is merged over the
  /// theme, so only the fields that are set change anything.
  final UnaDialogTheme? style;

  /// {@template UnaDialog.scrollable}
  /// Whether the dialog content is scrollable.
  ///
  /// Defaults to true if not specified.
  /// {@endtemplate}
  final bool? scrollable;

  /// {@template UnaDialog.useSafeArea}
  /// Whether the dialog keeps clear of system UI intrusions (a notch, the
  /// home indicator), as well as of `UnaDialogTheme.insetPadding`.
  ///
  /// Defaults to true if not specified.
  /// {@endtemplate}
  final bool? useSafeArea;

  /// {@template UnaDialog.titlePinned}
  /// Whether the title is pinned when scrolling and [scrollable] is true.
  ///
  /// Defaults to false if not specified.
  /// {@endtemplate}
  final bool? titlePinned;

  /// {@template UnaDialog.descriptionPinned}
  /// Whether the description is pinned when scrolling and [scrollable] is true.
  ///
  /// Defaults to false if not specified.
  /// {@endtemplate}
  final bool? descriptionPinned;

  /// {@template UnaDialog.actionsPinned}
  /// Whether the actions are pinned when scrolling and [scrollable] is true.
  ///
  /// Defaults to true if not specified.
  /// {@endtemplate}
  final bool? actionsPinned;

  /// Whether [action] lays buttons out side by side: a [Flex] across, or
  /// one in a [Flexible].
  static bool _isRow(Widget action) {
    final inner = action is Flexible ? action.child : action;
    return inner is Flex && inner.direction == Axis.horizontal;
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final effectiveDialogTheme = switch (variant) {
      UnaDialogVariant.primary => theme.primaryDialogTheme,
      UnaDialogVariant.alert => theme.alertDialogTheme,
    }.merge(style);

    final effectiveBackgroundColor =
        effectiveDialogTheme.backgroundColor ?? theme.colorScheme.background;

    final effectiveShowCloseButton =
        showCloseButton ?? effectiveDialogTheme.showCloseButton ?? false;

    final effectiveCloseIcon =
        closeButton ??
        (!effectiveShowCloseButton
            ? null
            // Drawn at 20, it takes pointers over the minimum target (24,
            // 44 on a phone) without moving. It sits near the top end
            // corner, so it grows mostly away from it.
            : HitArea(
                minSize: theme.formFactor == FormFactor.mobile ? 44 : 24,
                alignment: const AlignmentDirectional(1 / 3, -1 / 3),
                child: UnaIconButton.ghost(
                  icon:
                      closeIcon ??
                      effectiveDialogTheme.closeIcon ??
                      const PhosphorIcon(PhosphorIconsRegular.x, size: 16),
                  style: UnaButtonTheme(
                    width: 20,
                    height: 20,
                    padding: EdgeInsets.zero,
                    foregroundColor: theme.colorScheme.foreground.withValues(
                      alpha: .5,
                    ),
                    hoverBackgroundColor: const Color(0x00000000),
                    hoverForegroundColor: theme.colorScheme.foreground,
                    pressedForegroundColor: theme.colorScheme.foreground,
                  ),
                  semanticLabel: UnaLocalizations.of(context).dialog.close,
                  onPressed:
                      onDismissed ?? () => Navigator.of(context).maybePop(),
                ),
              ));

    final effectiveCloseIconPosition =
        effectiveDialogTheme.closeIconPosition ??
        Position.directional(
          top: 8,
          end: 8,
          textDirection: Directionality.of(context),
        );

    final effectiveRadius = effectiveDialogTheme.borderRadius ?? theme.radius;

    final effectiveConstraints =
        effectiveDialogTheme.constraints ?? const BoxConstraints(maxWidth: 512);

    final effectiveInsetPadding =
        effectiveDialogTheme.insetPadding ??
        const EdgeInsets.symmetric(horizontal: 40, vertical: 24);

    final effectiveBorder =
        effectiveDialogTheme.border ??
        Border.all(color: theme.colorScheme.border);

    final effectiveShadows = effectiveDialogTheme.shadows ?? Shadows.lg;

    final effectivePadding =
        effectiveDialogTheme.padding ?? const EdgeInsets.all(24);

    final effectiveGap = effectiveDialogTheme.gap ?? 8;

    final effectiveTitleStyle =
        (effectiveDialogTheme.titleStyle ?? theme.textTheme.large).fallback(
          color: theme.colorScheme.foreground,
        );

    final effectiveDescriptionStyle =
        (effectiveDialogTheme.descriptionStyle ?? theme.textTheme.muted)
            .fallback(
              color: theme.colorScheme.mutedForeground,
            );

    final effectiveAlignment =
        effectiveDialogTheme.alignment ?? Alignment.center;

    final effectiveMainAxisAlignment =
        effectiveDialogTheme.mainAxisAlignment ?? MainAxisAlignment.start;

    final effectiveCrossAxisAlignment =
        effectiveDialogTheme.crossAxisAlignment ?? CrossAxisAlignment.start;

    final effectiveScrollable =
        scrollable ?? effectiveDialogTheme.scrollable ?? true;

    final effectiveScrollPadding = effectiveDialogTheme.scrollPadding;

    final effectiveActionsGap = effectiveDialogTheme.actionsGap ?? 8;

    final effectiveUseSafeArea =
        useSafeArea ?? effectiveDialogTheme.useSafeArea ?? true;

    final effectiveTitlePinned =
        titlePinned ?? effectiveDialogTheme.titlePinned ?? false;

    final effectiveDescriptionPinned =
        descriptionPinned ?? effectiveDialogTheme.descriptionPinned ?? false;

    final effectiveActionsPinned =
        actionsPinned ?? effectiveDialogTheme.actionsPinned ?? true;

    // The phone layout follows the theme's form factor, not the window:
    // actions stacked and as wide as the dialog, text centred.
    final mobile = theme.formFactor == FormFactor.mobile;
    final sm = !mobile;

    final dialog = LayoutBuilder(
      builder: (context, available) {
        // On a phone a dialog takes the width it is given, inside its
        // inset and up to its maximum, so dialogs on one screen are one
        // width and stacked actions have a width to fill. On a desktop it
        // is as wide as its content.
        final constraints = mobile && available.hasBoundedWidth
            ? effectiveConstraints.copyWith(
                minWidth: math.max(
                  effectiveConstraints.minWidth,
                  math.min(available.maxWidth, effectiveConstraints.maxWidth),
                ),
              )
            : effectiveConstraints;

        final effectiveActionsAxis =
            effectiveDialogTheme.actionsAxis ??
            (sm ? Axis.horizontal : Axis.vertical);

        final effectiveActionsMainAxisSize =
            effectiveDialogTheme.actionsMainAxisSize ?? MainAxisSize.min;

        final effectiveActionsMainAxisAlignment =
            effectiveDialogTheme.actionsMainAxisAlignment ??
            MainAxisAlignment.end;

        final effectiveActionsVerticalDirection =
            effectiveDialogTheme.actionsVerticalDirection ??
            (sm ? VerticalDirection.down : VerticalDirection.up);

        final effectiveTitleTextAlign =
            effectiveDialogTheme.titleTextAlign ??
            (sm ? TextAlign.start : TextAlign.center);

        final effectiveDescriptionTextAlign =
            effectiveDialogTheme.descriptionTextAlign ??
            (sm ? TextAlign.start : TextAlign.center);

        // Stacked on a phone, the actions are as wide as the dialog.
        final expandActions = mobile && effectiveActionsAxis == Axis.vertical;
        final expandedTheme = expandActions
            ? expandedActionsThemeOf(theme)
            : null;

        Widget? effectiveActions = actions.isEmpty
            ? null
            : _DialogActions(
                child: BoxyFlexible.align(
                  crossAxisAlignment: expandActions
                      ? CrossAxisAlignment.stretch
                      : CrossAxisAlignment.end,
                  child: Flex(
                    direction: effectiveActionsAxis,
                    mainAxisSize: effectiveActionsMainAxisSize,
                    mainAxisAlignment: effectiveActionsMainAxisAlignment,
                    crossAxisAlignment: expandActions
                        ? CrossAxisAlignment.stretch
                        : CrossAxisAlignment.center,
                    verticalDirection: effectiveActionsVerticalDirection,
                    spacing: effectiveActionsGap,
                    children: [
                      for (final action in actions)
                        // A button fills the dialog's width and gives its
                        // label that width. The theme that does it reaches
                        // every button below it, so it goes around any
                        // action but a row: a button asked to be as wide as
                        // a row has no width to take, so a row of buttons
                        // is handed the width and lays out its own. In a
                        // wrap each button takes a run of its own.
                        if (expandedTheme != null && !_isRow(action))
                          UnaTheme(data: expandedTheme, child: action)
                        else
                          action,
                    ],
                  ),
                ),
              );

        if (expandActions && effectiveActions != null) {
          // A long label ellipsizes instead of overflowing its button.
          effectiveActions = DefaultTextStyle.merge(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            child: effectiveActions,
          );
        }

        final effectiveTitle = title != null
            // A heading, and the dialog's name when it has no
            // [semanticLabel], as in Flutter's own AlertDialog.
            ? Semantics(
                container: true,
                header: true,
                namesRoute: semanticLabel == null,
                child: DefaultTextStyle(
                  style: effectiveTitleStyle,
                  textAlign: effectiveTitleTextAlign,
                  child: title!,
                ),
              )
            : null;

        final effectiveDescription = description != null
            ? DefaultTextStyle(
                style: effectiveDescriptionStyle,
                textAlign: effectiveDescriptionTextAlign,
                child: description!,
              )
            : null;

        final effectiveChild = child != null
            ? DefaultTextStyle(
                style: effectiveDescriptionStyle,
                child: child!,
              )
            : null;

        Widget widget = BoxyColumn(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: effectiveMainAxisAlignment,
          crossAxisAlignment: effectiveCrossAxisAlignment,
          children: [
            // Only show title if not scrollable or scrollable but not pinned
            if (effectiveTitle != null &&
                (!effectiveScrollable || !effectiveTitlePinned))
              effectiveTitle,
            // Only show description if not scrollable or scrollable but not
            // pinned
            if (effectiveDescription != null &&
                (!effectiveScrollable || !effectiveDescriptionPinned))
              effectiveDescription,
            if (effectiveChild != null) Flexible(child: effectiveChild),
            // Only show actions if not scrollable or scrollable but not
            // pinned
            if (effectiveActions != null &&
                (!effectiveScrollable || !effectiveActionsPinned))
              effectiveActions,
          ].separatedBy(SizedBox(height: effectiveGap)),
        );

        if (effectiveScrollable) {
          final scrollSides = effectivePadding.resolve(
            Directionality.of(context),
          );
          widget = BoxyColumn(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: effectiveMainAxisAlignment,
            crossAxisAlignment: effectiveCrossAxisAlignment,
            children: [
              // Pinned title
              if (effectiveTitle != null && effectiveTitlePinned)
                effectiveTitle,
              // Pinned description
              if (effectiveDescription != null && effectiveDescriptionPinned)
                effectiveDescription,
              Flexible(
                // The dialog's padding is around the scroll view, so its
                // box is as wide as the content and a focus ring would be
                // cut off at its sides: it is clipped by the dialog's edges
                // instead, and over and under by its box and a ring's
                // width.
                child: MarginClip(
                  margin: EdgeInsets.fromLTRB(
                    scrollSides.left,
                    theme.style.ringWidth,
                    scrollSides.right,
                    theme.style.ringWidth,
                  ),
                  child: SingleChildScrollView(
                    padding: effectiveScrollPadding,
                    clipBehavior: Clip.none,
                    child: widget,
                  ),
                ),
              ),
              // Pinned actions
              if (effectiveActions != null && effectiveActionsPinned)
                effectiveActions,
            ].separatedBy(SizedBox(height: effectiveGap)),
          );
        }

        widget = Stack(
          children: [
            Padding(
              padding: effectivePadding,
              child: widget,
            ),
            if (effectiveCloseIcon != null)
              effectiveCloseIcon.positionedWith(
                effectiveCloseIconPosition,
              ),
          ],
        );

        final surfaceRadius = effectiveRadius;
        if (LiquidGlass.isActive(context, effectiveDialogTheme.liquidGlass)) {
          // The glass has its own tint, rim and shadow; the border stays as
          // padding only. It claims the route's entrance fade itself.
          return ConstrainedBox(
            constraints: constraints,
            child: LiquidGlassSurface(
              radius: surfaceRadius
                  .resolve(Directionality.of(context))
                  .topLeft
                  .x,
              overlay: true,
              child: Padding(
                padding: effectiveBorder.dimensions,
                child: widget,
              ),
            ),
          );
        }
        // Through a `BackdropSurface` even without a filter, so the
        // route's entrance fade has one place to go either way.
        return ConstrainedBox(
          constraints: constraints,
          child: BackdropSurface(
            filter: effectiveDialogTheme.filter,
            tintOpacity: effectiveBackgroundColor.a,
            borderRadius: surfaceRadius,
            // A filter is clipped, which would cut the shadow off; it is
            // painted outside the clip instead.
            shadow: effectiveDialogTheme.filter == null
                ? null
                : ShadowDecoration.box(
                    borderRadius: surfaceRadius,
                    shadows: effectiveShadows,
                  ),
            child: DecoratedBox(
              decoration: ShadowDecoration.box(
                color: effectiveBackgroundColor,
                borderRadius: surfaceRadius,
                border: effectiveBorder,
                shadows: effectiveDialogTheme.filter == null
                    ? effectiveShadows
                    : const [],
              ),
              child: widget,
            ),
          ),
        );
      },
    );

    // The dialog is centred in what the keyboard leaves, and what is in it
    // is told of no keyboard: a scaffold or a list inside would otherwise
    // make room for it a second time.
    final viewPadding = MediaQuery.viewInsetsOf(context);

    Widget result = Align(
      alignment: effectiveAlignment,
      child: Padding(
        padding: viewPadding,
        child: MediaQuery.removeViewInsets(
          context: context,
          removeLeft: true,
          removeTop: true,
          removeRight: true,
          removeBottom: true,
          // The dialog floats inside its inset and clear of the system's
          // intrusions, never under them.
          child: effectiveUseSafeArea
              ? SafeArea(
                  minimum: effectiveInsetPadding.resolve(
                    Directionality.of(context),
                  ),
                  child: dialog,
                )
              : Padding(padding: effectiveInsetPadding, child: dialog),
        ),
      ),
    );
    if (autofocus) {
      result = _DialogAutofocus(
        alert: variant == UnaDialogVariant.alert,
        child: result,
      );
    }

    return Semantics(
      // Matches what Flutter's own AlertDialog publishes: the dialog names the
      // route it scopes, and its children are described explicitly rather than
      // being flattened into one label. UnaDialogRoute extends PopupRoute, so
      // the focus trap and focus restoration already come from ModalRoute.
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: semanticLabel != null,
      label: semanticLabel,
      role: switch (variant) {
        UnaDialogVariant.primary => SemanticsRole.dialog,
        UnaDialogVariant.alert => SemanticsRole.alertDialog,
      },
      child: result,
    );
  }
}

/// Marks a dialog's actions, so its autofocus can tell them from its
/// content.
class _DialogActions extends StatelessWidget {
  const _DialogActions({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Puts the focus on one of the dialog's controls after the frame that
/// first builds it; see [UnaDialog.autofocus].
class _DialogAutofocus extends StatefulWidget {
  const _DialogAutofocus({required this.alert, required this.child});

  /// Whether the dialog is an alert, whose focus goes to the first action
  /// that is not destructive.
  final bool alert;

  final Widget child;

  @override
  State<_DialogAutofocus> createState() => _DialogAutofocusState();
}

class _DialogAutofocusState extends State<_DialogAutofocus> {
  @override
  void initState() {
    super.initState();
    // After the frame, and then after the other callbacks of that frame:
    // a text field asks for its autofocus from one of them.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => scheduleMicrotask(_focus),
    );
  }

  void _focus() {
    if (!mounted) return;
    final scope = FocusScope.of(context);
    // A control that took the focus by itself keeps it.
    final primary = FocusManager.instance.primaryFocus;
    if (primary != null &&
        primary != scope &&
        _isWithin(primary.context, context)) {
      return;
    }
    final candidates = <BuildContext, FocusNode>{
      for (final node in scope.traversalDescendants) ?node.context: node,
    };
    if (candidates.isEmpty) return;
    // In the order the dialog builds its controls: a node's children in
    // the focus tree are in the order they were attached.
    final ordered = <FocusNode>[];
    void visit(Element element) {
      final node = candidates[element];
      if (node != null) ordered.add(node);
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    final controls = [
      for (final node in ordered)
        if (node.context!.findAncestorWidgetOfExactType<EditableText>() == null)
          node,
    ];
    FocusNode? target;
    if (widget.alert) {
      target = controls.where(_isSafeAction).firstOrNull;
    }
    target ??= controls.firstOrNull;
    // As an autofocus: a control that asked for the focus itself in the
    // same frame — `UnaTextField(autofocus: true)` — is applied first, and
    // this then gives way to it.
    if (target != null) scope.autofocus(target);
  }

  /// Whether [node] is one of the actions, and not a destructive button.
  static bool _isSafeAction(FocusNode node) {
    final context = node.context!;
    if (context.findAncestorWidgetOfExactType<_DialogActions>() == null) {
      return false;
    }
    final button = context.findAncestorWidgetOfExactType<UnaButton>();
    if (button?.variant == UnaButtonVariant.destructive) return false;
    final iconButton = context.findAncestorWidgetOfExactType<UnaIconButton>();
    return iconButton?.variant != UnaButtonVariant.destructive;
  }

  static bool _isWithin(BuildContext? inner, BuildContext outer) {
    if (inner == null) return false;
    if (identical(inner, outer)) return true;
    var found = false;
    inner.visitAncestorElements((element) {
      found = identical(element, outer);
      return !found;
    });
    return found;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
