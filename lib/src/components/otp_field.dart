import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/src/components/disabled.dart';
import 'package:una/src/components/input_decorator.dart';
import 'package:una/src/components/text_field.dart';
import 'package:una/src/i18n/localizations_delegate.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/motion.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/border.dart';
import 'package:una/src/utils/provider.dart';
import 'package:una/src/utils/separated_iterable.dart';
import 'package:una/src/utils/text_editing_controller.dart';

/// A zero-width space. An empty slot holds it, so that a backspace in an
/// empty slot still changes the text and can move focus to the previous
/// slot.
const kInvisibleCharCode = '​';

/// A one-time password field: one box per character, with the focus moving
/// from slot to slot as the code is typed, pasted or filled in by the
/// platform.
///
/// The value is a string of [maxLength] characters in which a space stands
/// for an empty slot, so a code typed out of order keeps its positions.
/// Like the other fields it is **controlled** when given a [value] — it
/// shows that value, reports edits through [onChanged] and waits to be given
/// the new one — and holds its own state when [value] is null, starting
/// from [initialValue]:
///
/// ```dart
/// UnaOtpField(
///   maxLength: 6,
///   value: _code,
///   onChanged: (code) => setState(() => _code = code),
///   children: const [
///     UnaOtpFieldGroup(
///       children: [UnaOtpFieldSlot(), UnaOtpFieldSlot(), UnaOtpFieldSlot()],
///     ),
///     UnaOtpFieldGroup(
///       children: [UnaOtpFieldSlot(), UnaOtpFieldSlot(), UnaOtpFieldSlot()],
///     ),
///   ],
/// )
/// ```
///
/// Setting the value to `''` from outside clears every slot.
class UnaOtpField extends StatefulWidget {
  /// Creates a one-time password field of [maxLength] slots, laid out by
  /// [children].
  const UnaOtpField({
    super.key,
    required this.maxLength,
    required this.children,
    this.value,
    this.initialValue,
    this.onChanged,
    this.onCompleted,
    this.enabled = true,
    this.gap,
    this.jumpToNextWhenFilled = true,
    this.inputFormatters,
    this.keyboardType,
    this.autofillHints = const [AutofillHints.oneTimeCode],
    this.obscureText = false,
    this.semanticLabel,
  }) : assert(
         value == null || initialValue == null,
         'Give a UnaOtpField a value (controlled) or an initialValue '
         '(uncontrolled), not both.',
       );

  /// {@template UnaOtpField.maxLength}
  /// The number of characters in the code, and of slots among [children].
  /// {@endtemplate}
  final int maxLength;

  /// {@template UnaOtpField.value}
  /// The code to show, which makes the field controlled: an edit is
  /// reported through [onChanged] and shown once it is handed back here.
  /// Shorter than [maxLength], the remaining slots are empty; a space is an
  /// empty slot. Null lets the field hold its own value.
  /// {@endtemplate}
  final String? value;

  /// {@template UnaOtpField.initialValue}
  /// The code an uncontrolled field starts with. To skip a slot, pass a
  /// space in its place. May not be combined with [value].
  /// {@endtemplate}
  final String? initialValue;

  /// {@template UnaOtpField.onChanged}
  /// Called when the user changes the code, with all [maxLength]
  /// characters: a space stands for an empty slot. A pasted or autofilled
  /// code is reported once, not slot by slot, and a value set from outside
  /// is not reported at all.
  /// {@endtemplate}
  final ValueChanged<String>? onChanged;

  /// {@template UnaOtpField.onCompleted}
  /// Called with the code when the user fills the last empty slot.
  /// {@endtemplate}
  final ValueChanged<String>? onCompleted;

  /// {@template UnaOtpField.enabled}
  /// Whether the input is enabled, defaults to true
  /// {@endtemplate}
  final bool enabled;

  /// {@template UnaOtpField.gap}
  /// The gap between each slot, defaults to 8
  /// {@endtemplate}
  final double? gap;

  /// {@template UnaOtpField.children}
  /// The layout of the field: [UnaOtpFieldGroup]s of [UnaOtpFieldSlot]s, with
  /// any separators between them. Always laid out left to right, as a code is
  /// read, whatever the text direction.
  /// {@endtemplate}
  final List<Widget> children;

  /// {@template UnaOtpField.jumpToNextWhenFilled}
  /// Whether to jump to the next slot when the current slot is filled,
  /// defaults to true
  /// {@endtemplate}
  final bool jumpToNextWhenFilled;

  /// {@template UnaOtpField.inputFormatters}
  /// The input formatters for the input of each slot, unless overridden in the
  /// slot
  /// {@endtemplate}
  final List<TextInputFormatter>? inputFormatters;

  /// {@template UnaOtpField.keyboardType}
  /// The keyboard type for the input of each slot, unless overridden in the
  /// slot
  /// {@endtemplate}
  final TextInputType? keyboardType;

  /// {@template UnaOtpField.autofillHints}
  /// What the platform may fill the slots with. Defaults to
  /// [AutofillHints.oneTimeCode], which is what offers the code from a text
  /// message above the keyboard; the whole code lands in the focused slot
  /// and is spread over the slots like a paste. Pass an empty list to opt
  /// out.
  /// {@endtemplate}
  final Iterable<String> autofillHints;

  /// {@template UnaOtpField.obscureText}
  /// Whether a filled slot shows a dot in place of its character, as a PIN
  /// is entered. The character is still what [onChanged] reports. Defaults
  /// to false.
  /// {@endtemplate}
  final bool obscureText;

  /// {@template UnaOtpField.semanticLabel}
  /// The field's name for assistive technology, in place of the label of
  /// the `InputDecorator` around it. Each slot is read as this name and its
  /// place: "Verification code, digit 2 of 6".
  ///
  /// An [obscureText] field marks every slot obscured and gives away no
  /// digit, only whether the slot is filled.
  /// {@endtemplate}
  final String? semanticLabel;

  @override
  State<UnaOtpField> createState() => _OtpFieldState();
}

/// The state of a [UnaOtpField].
///
/// Its slots and groups register with it to share the value and to move
/// focus between slots.
class _OtpFieldState extends State<UnaOtpField> {
  /// The focus node and controller of each registered slot, in order.
  final registeredOTPs =
      <({FocusNode focusNode, TextEditingController controller})>[];

  /// Per-slot listeners, kept so a slot can be dropped when it unmounts.
  final _slotListeners = <TextEditingController, VoidCallback>{};

  /// The focus ring of the currently focused slot, painted by the strip.
  ///
  /// shadcn lifts the active slot with `z-10` so its ring overlaps the
  /// neighbouring slots; Flutter paints siblings in order, so a slot that
  /// painted its own outward ring would get the next sibling's hairlines
  /// drawn across it. The focused slot therefore publishes its ring here and
  /// [_OtpFieldRingOverlay] paints it after every slot.
  final _focusedRing = ValueNotifier<_OtpFieldRingSpec?>(null);

  // ignore: use_setters_to_change_properties, reads as _hideRing's pair
  void _showRing(_OtpFieldRingSpec? spec) {
    _focusedRing.value = spec;
  }

  void _hideRing(BuildContext slotContext) {
    // Only the owner may clear: when focus moves between slots the loser's
    // notification can arrive after the winner's.
    if (identical(_focusedRing.value?.slotContext, slotContext)) {
      _focusedRing.value = null;
    }
  }

  /// The character in each slot; an empty slot holds an empty string.
  late final values = List<String>.filled(widget.maxLength, '');

  /// The code the slots show, padded with spaces to [UnaOtpField.maxLength]:
  /// what was last reported, or last taken from outside.
  late String _shown;

  /// While true the slots are being written as a whole — a value from
  /// outside, a paste — and their listeners record without reporting.
  bool _silent = false;

  bool _syncScheduled = false;

  /// By slot, the character [_show] took out of it while it did not have the
  /// focus: what [isEcho] looks for.
  final _replaced = <int, String>{};

  /// The number of registered [UnaOtpFieldGroup]s.
  int groups = 0;

  bool get _controlled => widget.value != null;

  String _pad(String? value) {
    final padded = (value ?? '').padRight(widget.maxLength);
    return padded.length > widget.maxLength
        ? padded.substring(0, widget.maxLength)
        : padded;
  }

  @override
  void initState() {
    super.initState();
    _shown = _pad(widget.value ?? widget.initialValue);
  }

  @override
  void dispose() {
    // Slots are unmounted before the strip's own dispose runs, so the
    // notifier is no longer listened to nor written at this point.
    _focusedRing.dispose();
    super.dispose();
  }

  /// Registers a slot and returns its index. The slot takes its character
  /// from the field's value.
  int registerSlot({
    required FocusNode focusNode,
    required TextEditingController controller,
  }) {
    registeredOTPs.add((focusNode: focusNode, controller: controller));

    final index = registeredOTPs.length - 1;

    if (index < _shown.length) {
      if (controller.text == kInvisibleCharCode && _shown[index] != ' ') {
        controller.text = _shown[index];
      }
      // A slot can come with a character of its own.
      values[index] = _characterOf(controller);
    }

    listenToSlot(index);
    return index;
  }

  /// Drops a slot that has unmounted.
  ///
  /// Registration is otherwise append-only, so a strip whose slots remount —
  /// re-keyed, reordered, rebuilt behind an [AnimatedSwitcher] — grows past
  /// [UnaOtpField.maxLength] and then writes out of range in [listenToSlot].
  void unregisterSlot(TextEditingController controller) {
    final listener = _slotListeners.remove(controller);
    if (listener != null) controller.removeListener(listener);
    registeredOTPs.removeWhere(
      (slot) => identical(slot.controller, controller),
    );
  }

  @override
  void didUpdateWidget(covariant UnaOtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Whatever the parent now says is shown: the value it accepted, the one
    // it kept after refusing an edit, or one it set by itself.
    if (_controlled && _pad(widget.value) != _shown) _scheduleSync();
  }

  /// Registers a group and returns its index; the pair of [unregisterGroup].
  int registerGroup() {
    groups++;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
    return groups - 1;
  }

  /// Drops a group that has unmounted; the pair of [registerGroup].
  void unregisterGroup() {
    if (groups > 0) groups--;
  }

  static String _characterOf(TextEditingController controller) {
    final text = controller.text.replaceAll(kInvisibleCharCode, '');
    if (text.isEmpty || text.trim().isEmpty) return '';
    return text.characters.last;
  }

  /// Starts copying the text of the slot at [index] into [values], and
  /// reporting the change.
  void listenToSlot(int index) {
    final slot = registeredOTPs[index];

    void listener() {
      // Resolved per notification rather than captured: unregistering an
      // earlier slot shifts every later one down.
      final currentIndex = registeredOTPs.indexWhere(
        (s) => identical(s.controller, slot.controller),
      );
      if (currentIndex < 0 || currentIndex >= values.length) return;
      // Anything but an empty slot or a single character is an edit in
      // flight — a key beside the placeholder, a pasted code, a character
      // the formatters may refuse — which the slot settles before anything
      // is recorded: see [settle].
      final text = slot.controller.text;
      final settled =
          text == kInvisibleCharCode ||
          (!text.contains(kInvisibleCharCode) && text.characters.length == 1);
      if (!settled) return;
      values[currentIndex] = _characterOf(slot.controller);
      if (!_silent) _report();
    }

    _slotListeners[slot.controller] = listener;
    slot.controller.addListener(listener);
  }

  /// Called by a slot once it has settled an edit: reads every slot again
  /// and reports. The listeners alone miss an edit that left a slot's text
  /// as it was.
  void settle() {
    for (var i = 0; i < registeredOTPs.length && i < values.length; i++) {
      values[i] = _characterOf(registeredOTPs[i].controller);
    }
    if (!_silent) _report();
  }

  /// Tells the parent what the slots now hold, if that is news.
  void _report() {
    final whole = values.map((value) => value.isEmpty ? ' ' : value).join();
    if (whole == _shown) return;
    final completed = _shown.contains(' ') && !whole.contains(' ');
    _shown = whole;
    widget.onChanged?.call(whole);
    if (completed) widget.onCompleted?.call(whole);
    // A controlled field shows what it is given. The parent usually hands
    // the reported value straight back; if it keeps the old one, the slots
    // go back to it after this frame.
    if (_controlled) _scheduleSync();
  }

  /// After the frame, writes the controlled value into the slots unless
  /// they show it already.
  ///
  /// Not during the build that brings the value: a text field told to
  /// change while its parent is building marks widgets outside that build
  /// dirty (its selection overlay), which the framework refuses.
  void _scheduleSync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _syncScheduled = false;
        if (!mounted || !_controlled) return;
        final wanted = _pad(widget.value);
        if (wanted != _shown) _show(wanted);
      })
      ..ensureVisualUpdate();
  }

  /// Writes [padded] into the slots without reporting it.
  void _show(String padded) {
    _silent = true;
    for (var i = 0; i < registeredOTPs.length && i < padded.length; i++) {
      final text = padded[i] == ' ' ? kInvisibleCharCode : padded[i];
      final (:focusNode, :controller) = registeredOTPs[i];
      if (controller.text == text) continue;
      final replaced = _characterOf(controller);
      if (!focusNode.hasFocus && replaced.isNotEmpty) _replaced[i] = replaced;
      controller.text = text;
    }
    _silent = false;
    _shown = padded;
  }

  /// Focuses the slot at [index], and empties it when [clear] is true.
  ///
  /// Does nothing when [UnaOtpField.jumpToNextWhenFilled] is false.
  void jumpToSlot(int index, {bool clear = false}) {
    if (!widget.jumpToNextWhenFilled) return;
    if (index >= 0 && index < registeredOTPs.length) {
      final nextSlot = registeredOTPs[index];
      nextSlot.focusNode.requestFocus();
      if (clear) nextSlot.controller.text = kInvisibleCharCode;
    }
  }

  /// Moves focus to the slot after the focused one.
  void jumpToNextSlot() {
    final focusedSlotIndex = registeredOTPs.indexWhere(
      (slot) => slot.focusNode.hasFocus,
    );
    if (focusedSlotIndex == registeredOTPs.length - 1) return;
    jumpToSlot(focusedSlotIndex + 1);
  }

  /// Moves focus to the slot before the focused one, and empties it when
  /// [clear] is true.
  void jumpToPreviousSlot({bool clear = false}) {
    final focusedSlotIndex = registeredOTPs.indexWhere(
      (slot) => slot.focusNode.hasFocus,
    );
    if (focusedSlotIndex == 0) return;
    jumpToSlot(focusedSlotIndex - 1, clear: clear);
  }

  /// Whether an edit that puts [text] into the slot at [index] only brings
  /// back what the value has since replaced.
  ///
  /// In an [AutofillGroup] the web engine keeps an input per field and does
  /// not hear of a change to one without the focus. The next time a field in
  /// the group takes the focus, it reads the old character there as the
  /// browser's autofill and reports it: a code cleared while the field was
  /// disabled had its last digit back.
  bool isEcho(int index, String text) {
    if (registeredOTPs[index].focusNode.hasFocus) {
      _replaced.remove(index);
      return false;
    }
    final character = text.replaceAll(kInvisibleCharCode, '');
    return character.isNotEmpty && _replaced[index] == character;
  }

  /// Writes [code] into the slots, one character each, starting at the slot
  /// at [from], and moves the focus to the last slot written: what a paste
  /// or an autofilled code does. Characters past the last slot are dropped.
  /// Reported once.
  void spread(String code, {required int from}) {
    final characters = code.characters.toList();
    var last = from;
    _silent = true;
    for (var i = 0; i < characters.length; i++) {
      final index = from + i;
      if (index >= registeredOTPs.length) break;
      registeredOTPs[index].controller.text = characters[i];
      last = index;
    }
    _silent = false;
    _report();
    jumpToSlot(last);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveGap = widget.gap ?? 8;
    return Provider(
      data: this,
      child: Disabled(
        enabled: widget.enabled,
        child: _OtpFieldRingOverlay(
          ring: _focusedRing,
          child: Row(
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            children: widget.children.separatedBy(
              SizedBox(width: effectiveGap),
            ),
          ),
        ),
      ),
      notifyUpdate: (_) => true,
    );
  }
}

/// A run of [UnaOtpFieldSlot]s in a [UnaOtpField], drawn as one joined
/// strip. shadcn's `InputOTPGroup`.
class UnaOtpFieldGroup extends StatefulWidget {
  /// Creates a group of [children].
  const UnaOtpFieldGroup({
    super.key,
    required this.children,
  });

  /// The slots in the group, usually [UnaOtpFieldSlot]s.
  final List<Widget> children;

  @override
  State<UnaOtpFieldGroup> createState() => _OtpFieldGroupState();
}

class _OtpFieldGroupState extends State<UnaOtpFieldGroup> {
  late final otpProvider = context.read<_OtpFieldState>();

  @override
  void initState() {
    super.initState();
    otpProvider.registerGroup();
  }

  @override
  void dispose() {
    otpProvider.unregisterGroup();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.ltr,
      mainAxisSize: MainAxisSize.min,
      children: widget.children,
    );
  }
}

/// A box for one character of a [UnaOtpField]. shadcn's `InputOTPSlot`.
class UnaOtpFieldSlot extends StatefulWidget {
  /// Creates a slot. It must be inside a [UnaOtpField].
  const UnaOtpFieldSlot({
    super.key,
    this.focusNode,
    this.controller,
    this.inputFormatters,
    this.keyboardType,
    this.style,
    this.width,
    this.height,
    this.padding,
    this.decoration,
    this.firstBorderRadius,
    this.lastBorderRadius,
    this.singleBorderRadius,
    this.middleBorderRadius,
    this.initialValue,
    this.textInputAction,
    this.keyboardToolbarBuilder,
  });

  /// {@template UnaOtpFieldSlot.focusNode}
  /// The focus node for the input of the slot
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template UnaOtpFieldSlot.controller}
  /// The controller for the input of the slot
  /// {@endtemplate}
  final UnaTextEditingController? controller;

  /// {@template UnaOtpFieldSlot.inputFormatters}
  /// The input formatters for the input of the slot
  /// {@endtemplate}
  final List<TextInputFormatter>? inputFormatters;

  /// {@template UnaOtpFieldSlot.keyboardType}
  /// The keyboard type for the input of the slot
  /// {@endtemplate}
  final TextInputType? keyboardType;

  /// {@template UnaOtpFieldSlot.style}
  /// The style for the input of the slot, defaults to
  /// ```dart
  /// textTheme.muted.copyWith(
  ///   color: theme.colorScheme.foreground,
  ///   fontFeatures: const [FontFeature.tabularFigures()],
  /// )
  /// ```
  /// Tabular figures keep every digit the same width without a monospace
  /// font, as the reference's slots do.
  /// {@endtemplate}
  final TextStyle? style;

  /// {@template UnaOtpFieldSlot.width}
  /// The width of the slot, defaults to 40
  /// {@endtemplate}
  final double? width;

  /// {@template UnaOtpFieldSlot.height}
  /// The height of the slot, defaults to 40
  /// {@endtemplate}
  final double? height;

  /// {@template UnaOtpFieldSlot.padding}
  /// The padding of the slot, defaults to [EdgeInsets.zero].
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template UnaOtpFieldSlot.decoration}
  /// The decoration of the slot.
  ///
  /// A radius on its border rounds the ends of each group in place of
  /// [firstBorderRadius], [lastBorderRadius] and [singleBorderRadius] from
  /// the theme; radii set on the slot itself still win.
  /// {@endtemplate}
  final UnaDecoration? decoration;

  /// {@template UnaOtpFieldSlot.firstBorderRadius}
  /// The radius applied to the first slot of each group
  /// {@endtemplate}
  final BorderRadius? firstBorderRadius;

  /// {@template UnaOtpFieldSlot.lastBorderRadius}
  /// The radius applied to the last slot of each group
  /// {@endtemplate}
  final BorderRadius? lastBorderRadius;

  /// {@template UnaOtpFieldSlot.singleBorderRadius}
  /// The radius applied to the single slot of each group.
  /// Used only if the group has only one slot
  /// {@endtemplate}
  final BorderRadius? singleBorderRadius;

  /// {@template UnaOtpFieldSlot.middleBorderRadius}
  /// The radius applied to the middle slots of each group.
  /// If there are 4 slots in a group, the middle slots are the 2nd and 3rd
  /// {@endtemplate}
  final BorderRadius? middleBorderRadius;

  /// {@template UnaOtpFieldSlot.initialValue}
  /// The initial value of the slot.
  /// {@endtemplate}
  final String? initialValue;

  /// {@template UnaOtpFieldSlot.textInputAction}
  /// The text input action for the slot, defaults to null
  /// {@endtemplate}
  final TextInputAction? textInputAction;

  /// {@macro UnaKeyboardToolbar.toolbarBuilder}
  final WidgetBuilder? keyboardToolbarBuilder;

  @override
  State<UnaOtpFieldSlot> createState() => _OtpFieldSlotState();
}

class _OtpFieldSlotState extends State<UnaOtpFieldSlot> {
  late final otpProvider = context.read<_OtpFieldState>();

  /// Grows each rounded corner of [radius] by [delta], leaving square
  /// corners square — what keeps an outward ring concentric with a box that
  /// is only rounded on some corners, like the ends of the OTP strip.
  static BorderRadius _inflateCorners(BorderRadius radius, double delta) {
    Radius inflate(Radius corner) => corner == Radius.zero
        ? Radius.zero
        : Radius.elliptical(corner.x + delta, corner.y + delta);
    return BorderRadius.only(
      topLeft: inflate(radius.topLeft),
      topRight: inflate(radius.topRight),
      bottomLeft: inflate(radius.bottomLeft),
      bottomRight: inflate(radius.bottomRight),
    );
  }

  FocusNode? _focusNode;
  FocusNode get focusNode => widget.focusNode ?? _focusNode!;
  UnaTextEditingController? _controller;
  UnaTextEditingController get controller => widget.controller ?? _controller!;
  late final int index;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _focusNode = FocusNode(
        onKeyEvent: (node, event) {
          // Handle the arrow keys
          if (event is KeyUpEvent) return KeyEventResult.ignored;
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            otpProvider.jumpToPreviousSlot();
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            otpProvider.jumpToNextSlot();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
      );
    }
    if (widget.controller == null) {
      _controller = UnaTextEditingController();
    }

    controller.text = widget.initialValue ?? kInvisibleCharCode;
    index = otpProvider.registerSlot(
      focusNode: focusNode,
      controller: controller,
    );
    focusNode.addListener(_syncRing);
  }

  /// Refuses an echo before it is in the slot, where it would be reported.
  late final _echoFormatter = TextInputFormatter.withFunction(
    (oldValue, newValue) =>
        otpProvider.isEcho(index, newValue.text) ? oldValue : newValue,
  );

  /// What an edit that left [text] in the slot added to it. In a slot that
  /// already held a character, the platform sends that character too, before
  /// or after the new ones, unless the edit replaced it.
  String _addedTo(TextEditingValue previous, String text) {
    final held = previous.text.replaceAll(kInvisibleCharCode, '');
    if (held.isEmpty || text.length <= held.length) return text;

    // The character was selected, so it is gone, even where the new text
    // happens to start or end with the same one.
    final selection = previous.selection;
    if (selection.isValid && !selection.isCollapsed) return text;

    // An autofilled code replaces the text with nothing selected. With
    // exactly a code's length it is one, unless all it adds is one key.
    final length = text.characters.length;
    if (length == otpProvider.widget.maxLength &&
        length - held.characters.length > 1) {
      return text;
    }

    final after = text.startsWith(held) ? text.substring(held.length) : null;
    final before = text.endsWith(held)
        ? text.substring(0, text.length - held.length)
        : null;
    final caretAtStart = selection.isValid && selection.baseOffset == 0;
    return (caretAtStart ? before ?? after : after ?? before) ?? text;
  }

  /// The ring the strip should paint over the neighbours while this slot is
  /// focused; computed in [build], null when the decorator paints it itself.
  _OtpFieldRingSpec? _ringSpec;

  void _syncRing() {
    if (focusNode.hasFocus) {
      otpProvider._showRing(_ringSpec);
    } else {
      otpProvider._hideRing(context);
    }
  }

  @override
  void dispose() {
    focusNode.removeListener(_syncRing);
    otpProvider
      .._hideRing(context)
      ..unregisterSlot(controller);
    _focusNode?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);

    // Watching the OTP provider for changes
    final otpProvider = context.watch<_OtpFieldState>();

    final defaultStyle =
        widget.style ??
        theme.otpFieldTheme.style ??
        theme.textTheme.muted.copyWith(
          color: theme.colorScheme.foreground,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

    // A focused slot is treated like any other focused field: the border
    // takes the ring colour and the ring itself sits outside it, at the
    // theme's width and opacity. It used to be an opaque 2px border with no
    // ring at all, which read as a different component.
    final defaultDecoration = UnaDecoration(
      focusedBorder: UnaBorder.all(color: theme.colorScheme.ring, width: 1),
      border: UnaBorder(
        top: UnaBorderSide(color: theme.colorScheme.border, width: 1),
        bottom: UnaBorderSide(color: theme.colorScheme.border, width: 1),
        right: UnaBorderSide(color: theme.colorScheme.border, width: 1),
        padding: const EdgeInsets.all(1),
      ),
    );
    final mergedDecoration = defaultDecoration
        .merge(theme.otpFieldTheme.decoration)
        .merge(widget.decoration);

    // A radius on the decoration's border rounds the ends of each group, as
    // the theme's radii do at the control radius, and takes their place. A
    // slot's own radii still win.
    final textDirection = Directionality.of(context);
    final decorationRadius = mergedDecoration.border?.borderRadius?.resolve(
      textDirection,
    );

    final firstRadius =
        widget.firstBorderRadius ??
        decorationRadius?.copyWith(
          topRight: Radius.zero,
          bottomRight: Radius.zero,
        ) ??
        theme.otpFieldTheme.firstBorderRadius ??
        BorderRadius.only(
          topLeft: theme.radius.topLeft,
          bottomLeft: theme.radius.bottomLeft,
        );

    final lastRadius =
        widget.lastBorderRadius ??
        decorationRadius?.copyWith(
          topLeft: Radius.zero,
          bottomLeft: Radius.zero,
        ) ??
        theme.otpFieldTheme.lastBorderRadius ??
        BorderRadius.only(
          topRight: theme.radius.topRight,
          bottomRight: theme.radius.bottomRight,
        );

    final singleRadius =
        widget.singleBorderRadius ??
        decorationRadius ??
        theme.otpFieldTheme.singleBorderRadius ??
        theme.radius;

    final middleRadius =
        widget.middleBorderRadius ??
        theme.otpFieldTheme.middleBorderRadius ??
        BorderRadius.zero;

    final lastIndexForGroup = otpProvider.widget.maxLength / otpProvider.groups;
    final isLastInGroup = (index + 1) % lastIndexForGroup == 0;

    final isFirstInGroup = index % lastIndexForGroup == 0;

    final BorderRadius effectiveRadius;

    if (isFirstInGroup && isLastInGroup) {
      // Radius on all the sides
      effectiveRadius = singleRadius;
    } else {
      if (isFirstInGroup) {
        // only first side radius
        effectiveRadius = firstRadius;
      } else if (isLastInGroup) {
        // only last side radius
        effectiveRadius = lastRadius;
      } else {
        // middle radius
        effectiveRadius = middleRadius;
      }
    }
    final effectiveInputFormatters =
        widget.inputFormatters ?? otpProvider.widget.inputFormatters ?? [];

    final effectiveKeyboardType =
        widget.keyboardType ?? otpProvider.widget.keyboardType;

    // Zero by default, *not* UnaTextField's field padding: 12px on each side of
    // a 36px slot leaves less than a glyph's width for the text, which
    // clipped it and dragged it off-centre.
    final effectivePadding =
        widget.padding ?? theme.otpFieldTheme.padding ?? EdgeInsets.zero;

    // A slot is a fixed box around a single glyph, so it has to grow with the
    // text scale or the digit is clipped.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final effectiveWidth =
        (widget.width ?? theme.otpFieldTheme.width ?? 40.0) * textScale;
    final effectiveHeight =
        (widget.height ?? theme.otpFieldTheme.height ?? 40.0) * textScale;

    // `first:border-l`: the first slot of a group draws its left edge like
    // the edges the decoration gives it.
    final leftEdge =
        mergedDecoration.border?.left ?? mergedDecoration.border?.right;

    // Where the decoration puts the ring; the theme's ring width (flush)
    // when it does not say.
    final ringOffset =
        mergedDecoration.secondaryFocusedBorder?.offset ??
        theme.style.ringWidth;

    final effectiveDecoration = mergedDecoration.merge(
      UnaDecoration(
        border: UnaBorder(
          borderRadius: effectiveRadius,
          // Same colour whether or not it is drawn: `Border` requires
          // colour-uniform sides before it will paint a radius, and only the
          // ends of the strip are rounded.
          left: UnaBorderSide(
            color: leftEdge?.color ?? theme.colorScheme.input,
            width: isFirstInGroup ? leftEdge?.width ?? 1 : 0,
          ),
        ),
        focusedBorder: UnaBorder(borderRadius: effectiveRadius),
        // Outside the slot, flush against it by default, like every other
        // field (`data-[active=true]:ring-3`).
        //
        // The ring is painted on a rect inflated by its offset, so each
        // *rounded* corner grows by the same amount to stay concentric with
        // the slot's — keeping the slot's radius left a gap at the corners.
        // Square corners stay square.
        secondaryFocusedBorder: UnaBorder(
          borderRadius: _inflateCorners(effectiveRadius, ringOffset),
          offset: ringOffset,
        ),
      ),
    );

    // Resolve the ring the decorator would paint for the focused slot —
    // the same merge chain UnaTextField and Decorator apply.
    final resolvedDecoration = theme.decoration.merge(
      (theme.textFieldTheme.decoration ?? const UnaDecoration()).merge(
        effectiveDecoration,
      ),
    );
    final disableSecondaryBorder =
        resolvedDecoration.disableSecondaryBorder ??
        theme.disableSecondaryBorder;
    final hasError = resolvedDecoration.hasError ?? false;
    var ringBorder = resolvedDecoration.secondaryFocusedBorder;
    if ((resolvedDecoration.fallbackToBorder ?? true) && ringBorder == null) {
      ringBorder = resolvedDecoration.secondaryBorder;
    }

    // shadcn lifts the active slot with `z-10` so its ring overlaps the
    // neighbours; Flutter paints siblings in order, so a ring painted by the
    // slot's own decorator gets the next slot's hairlines drawn across it.
    // Instead the ring is published to the strip, which paints it above every
    // slot. The decorator keeps painting it itself in the cases the strip
    // does not reproduce: error rings, and a secondary border that carries
    // layout (a `padding`).
    final liftRing =
        !disableSecondaryBorder &&
        !hasError &&
        ringBorder != null &&
        ringBorder.hasBorder &&
        ringBorder.padding == null;

    _ringSpec = liftRing
        ? _OtpFieldRingSpec(
            slotContext: context,
            border: ringBorder.toBorder(),
            radius:
                ringBorder.borderRadius?.resolve(textDirection) ??
                BorderRadius.zero,
            offset: ringBorder.offset ?? 0,
            textDirection: textDirection,
          )
        : null;
    // Keep a published ring in step with theme changes while focused; the
    // notifier ignores value-equal updates.
    if (focusNode.hasFocus) {
      otpProvider._showRing(_ringSpec);
    }

    final inputDecoration = liftRing
        ? effectiveDecoration.merge(
            const UnaDecoration(disableSecondaryBorder: true),
          )
        : effectiveDecoration;

    final obscure = otpProvider.widget.obscureText;
    final l = UnaLocalizations.of(context);
    final fieldLabel =
        otpProvider.widget.semanticLabel ??
        InputDecoratorScope.maybeOf(context)?.label;
    final digit = l.otpField.digit(
      index: index + 1,
      count: otpProvider.widget.maxLength,
    );
    final slotLabel = fieldLabel == null ? digit : '$fieldLabel, $digit';
    // An obscured slot keeps its character in the field — the caret, the
    // selection and the input connection are unchanged — and draws it
    // unseen, with a dot over it while it holds one. `obscureText` on the
    // field itself would draw the empty slot's placeholder as a dot too.
    final fieldStyle = obscure
        ? defaultStyle.copyWith(color: const Color(0x00000000))
        : defaultStyle;
    Widget slot = UnaTextField(
      focusNode: focusNode,
      controller: controller,
      decoration: inputDecoration,
      textAlign: TextAlign.center,
      // RenderEditable reserves `cursorWidth + 1` at the right edge of the
      // line for the caret (regardless of text direction), so centred text
      // sits half of that left of centre — visible in a slot this narrow.
      // Reserving the same amount on the left recentres the glyph on the
      // slot's midline.
      inputPadding: EdgeInsets.only(
        left: (theme.textFieldTheme.cursorWidth ?? 2.0) + 1,
      ),
      textInputAction: widget.textInputAction,
      semanticLabel: slotLabel,
      // Also what keeps the platform from learning or offering the digits;
      // the glyph it draws is as unseen as the character.
      obscureText: obscure,
      // The slot's own placeholder character is one too: an empty slot is
      // read as nothing, not as a dot.
      obscuringCharacter: kInvisibleCharCode,
      onChanged: (v) {
        // sanitize the text and format it
        var sanitizedV = v.replaceAll(kInvisibleCharCode, '');
        final result = TextEditingValue(text: sanitizedV);
        final formattedValue = effectiveInputFormatters.fold<TextEditingValue>(
          result,
          (TextEditingValue newValue, TextInputFormatter formatter) =>
              formatter.formatEditUpdate(result, newValue),
        );

        final hasBeenFormatted = formattedValue.text != sanitizedV;
        sanitizedV = formattedValue.text;

        final previous = controller.previousValue ?? TextEditingValue.empty;
        final previousText = previous.text;
        sanitizedV = _addedTo(previous, sanitizedV);

        if (sanitizedV.characters.length > 1) {
          // A pasted or autofilled code. A whole one starts at the first
          // slot wherever the caret was; a shorter one where it was put.
          final whole =
              sanitizedV.characters.length >= otpProvider.widget.maxLength;
          otpProvider.spread(sanitizedV, from: whole ? 0 : index);
        } else {
          if (sanitizedV.isEmpty) {
            controller.text = kInvisibleCharCode;
            // Jump to the previous slot only if the formatter was not
            // applied
            if (!hasBeenFormatted) {
              otpProvider.jumpToPreviousSlot(
                clear: previousText == kInvisibleCharCode,
              );
            }
          } else {
            controller.value = controller.value.copyWith(
              text: sanitizedV,
              selection: TextSelection.collapsed(offset: sanitizedV.length),
              composing: TextRange.empty,
            );
            otpProvider.jumpToNextSlot();
          }
          otpProvider.settle();
        }
      },
      autofillHints: otpProvider.widget.autofillHints,
      inputFormatters: [_echoFormatter],
      maxLength: otpProvider.widget.maxLength + 1,
      maxLengthEnforcement: MaxLengthEnforcement.truncateAfterCompositionEnds,
      padding: effectivePadding,
      style: fieldStyle,
      keyboardType: effectiveKeyboardType,
      keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
    );
    if (obscure) {
      final dotSize = (defaultStyle.fontSize ?? 14) * .5 * textScale;
      final field = slot;
      slot = Stack(
        fit: StackFit.expand,
        children: [
          // One node, obscured: a filled slot says a dot, an empty one
          // nothing — never the digit.
          MergeSemantics(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, child) => Semantics(
                obscured: true,
                value: value.text.replaceAll(kInvisibleCharCode, '').isNotEmpty
                    ? '•'
                    : null,
                child: child,
              ),
              child: field,
            ),
          ),
          IgnorePointer(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final filled = value.text
                    .replaceAll(kInvisibleCharCode, '')
                    .isNotEmpty;
                return Center(
                  child: AnimatedScale(
                    scale: filled ? 1 : 0,
                    duration: Motion.of(context).fast,
                    child: Container(
                      width: dotSize,
                      height: dotSize,
                      decoration: BoxDecoration(
                        color: defaultStyle.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    }
    return SizedBox(
      width: effectiveWidth,
      height: effectiveHeight,
      child: slot,
    );
  }
}

/// What the strip needs to paint a focused slot's ring: where (the slot's
/// element, resolved to a [RenderBox] at paint time, so the ring follows the
/// slot through relayouts) and how (the resolved outward border).
@immutable
class _OtpFieldRingSpec {
  const _OtpFieldRingSpec({
    required this.slotContext,
    required this.border,
    required this.radius,
    required this.offset,
    required this.textDirection,
  });

  final BuildContext slotContext;
  final Border border;
  final BorderRadius radius;
  final double offset;
  final TextDirection textDirection;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _OtpFieldRingSpec &&
        identical(other.slotContext, slotContext) &&
        other.border == border &&
        other.radius == radius &&
        other.offset == offset &&
        other.textDirection == textDirection;
  }

  @override
  int get hashCode =>
      Object.hash(slotContext, border, radius, offset, textDirection);
}

/// Paints the focused slot's ring after (and therefore above) every slot.
///
/// This is the strip's stand-in for shadcn's `z-10` on the active slot: the
/// ring overlaps the neighbouring slots, and painting it from the slot itself
/// would let the next sibling draw its hairlines across it.
class _OtpFieldRingOverlay extends SingleChildRenderObjectWidget {
  const _OtpFieldRingOverlay({required this.ring, super.child});

  final ValueListenable<_OtpFieldRingSpec?> ring;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOtpFieldRingOverlay(ring);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderOtpFieldRingOverlay renderObject,
  ) {
    renderObject.ring = ring;
  }
}

class _RenderOtpFieldRingOverlay extends RenderProxyBox {
  _RenderOtpFieldRingOverlay(this._ring);

  ValueListenable<_OtpFieldRingSpec?> _ring;
  ValueListenable<_OtpFieldRingSpec?> get ring => _ring;
  set ring(ValueListenable<_OtpFieldRingSpec?> value) {
    if (identical(value, _ring)) return;
    if (attached) _ring.removeListener(markNeedsPaint);
    _ring = value;
    if (attached) _ring.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _ring.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _ring.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final spec = _ring.value;
    if (spec == null) return;
    final slotBox = spec.slotContext.findRenderObject();
    if (slotBox is! RenderBox || !slotBox.attached || !slotBox.hasSize) return;
    final origin = MatrixUtils.transformPoint(
      slotBox.getTransformTo(this),
      Offset.zero,
    );
    // Same geometry as OutwardBorderPainter: the rect is inflated by the
    // ring's offset and the border strokes inside it, flush with the slot.
    spec.border.paint(
      context.canvas,
      ((origin + offset) & slotBox.size).inflate(spec.offset),
      borderRadius: spec.radius,
      textDirection: spec.textDirection,
    );
  }
}
