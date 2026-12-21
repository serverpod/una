import 'package:flutter/widgets.dart';

/// Whether the platform asks for less motion at [context]: Android's
/// Remove animations (`MediaQuery.disableAnimations`) or iOS's Reduce
/// Motion.
///
/// Reduce Motion is read from the platform's accessibility features, not
/// from `MediaQuery`: `MediaQueryData.reduceMotion` only exists from
/// Flutter 3.50, and una supports 3.47. Under a [ReduceMotionListener]
/// (which `UnaApp` puts around the app) a change of the setting rebuilds
/// the dependents; elsewhere it is read as it is when [context] builds.
///
/// With [listen] false nothing depends on it (a route deciding its
/// transition from the navigator's context).
bool motionReducedOf(BuildContext context, {bool listen = true}) {
  final disabled = listen
      ? MediaQuery.maybeDisableAnimationsOf(context)
      : context
            .getInheritedWidgetOfExactType<MediaQuery>()
            ?.data
            .disableAnimations;
  if (disabled ?? false) return true;
  final scope = listen
      ? context.dependOnInheritedWidgetOfExactType<_ReduceMotionScope>()
      : context.getInheritedWidgetOfExactType<_ReduceMotionScope>();
  return scope?.reduceMotion ?? _platformReducesMotion;
}

bool get _platformReducesMotion => WidgetsBinding
    .instance
    .platformDispatcher
    .accessibilityFeatures
    .reduceMotion;

/// Rebuilds what [motionReducedOf] decided below it when the platform's
/// Reduce Motion setting changes.
class ReduceMotionListener extends StatefulWidget {
  /// Listens for changes of Reduce Motion above [child].
  const ReduceMotionListener({required this.child, super.key});

  /// The subtree that reads [motionReducedOf].
  final Widget child;

  @override
  State<ReduceMotionListener> createState() => _ReduceMotionListenerState();
}

class _ReduceMotionListenerState extends State<ReduceMotionListener>
    with WidgetsBindingObserver {
  bool _reduceMotion = _platformReducesMotion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAccessibilityFeatures() {
    final reduceMotion = _platformReducesMotion;
    if (reduceMotion != _reduceMotion) {
      setState(() => _reduceMotion = reduceMotion);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _ReduceMotionScope(
      reduceMotion: _reduceMotion,
      child: widget.child,
    );
  }
}

class _ReduceMotionScope extends InheritedWidget {
  const _ReduceMotionScope({required this.reduceMotion, required super.child});

  final bool reduceMotion;

  @override
  bool updateShouldNotify(_ReduceMotionScope oldWidget) =>
      reduceMotion != oldWidget.reduceMotion;
}
