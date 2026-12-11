import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

/// What the software keyboard does to a screen: the page ends at it, the
/// field being typed in is brought into what is left, whole, and what floats
/// (a popover, a dialog) stays on what is left too.
///
/// The keyboard is the view's own inset, as a device reports it, so the
/// widgets that watch the window's metrics hear of it.
void main() {
  const screen = Size(390, 844);
  const keyboard = 336.0;
  final keyboardTop = screen.height - keyboard;

  void useScreen(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    addTearDown(tester.view.reset);
  }

  Future<void> showKeyboard(WidgetTester tester, [double height = keyboard]) {
    tester.view.viewInsets = FakeViewPadding(bottom: height);
    return _settle(tester);
  }

  group('the field being typed in', () {
    Widget form({int count = 12, String? errorOn}) => UnaApp(
      home: UnaScaffold(
        appBar: const UnaAppBar(title: Text('Profile')),
        body: UnaPageContainer(
          scrollable: true,
          child: UnaForm(
            child: UnaColumn(
              gap: GapSize.lg,
              children: [
                for (var i = 0; i < count; i++)
                  UnaTextFormField(
                    id: 'field$i',
                    label: Text('Label $i'),
                    description: Text('Help $i'),
                    forceErrorText: errorOn == 'field$i' ? 'Error $i' : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    testWidgets('is brought above the keyboard with its label, its '
        'description and its error', (tester) async {
      useScreen(tester);
      await tester.pumpWidget(form(errorOn: 'field5'));
      await _settle(tester);

      // Under where the keyboard will be.
      final field = find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is UnaTextFormField && w.id == 'field5',
        ),
        matching: find.byType(EditableText),
      );
      expect(tester.getRect(field).top, greaterThan(keyboardTop));

      await tester.tap(field);
      await showKeyboard(tester);

      final bar = tester.getRect(find.byType(UnaAppBar)).bottom;
      expect(tester.getRect(find.text('Label 5')).top, greaterThan(bar));
      expect(tester.getRect(field).bottom, lessThan(keyboardTop));
      expect(tester.getRect(find.text('Help 5')).bottom, lessThan(keyboardTop));
      expect(
        tester.getRect(find.text('Error 5')).bottom,
        lessThan(keyboardTop),
      );
    });

    testWidgets('scrolled half out at the top is brought back with its '
        'label when it is typed in', (tester) async {
      useScreen(tester);
      await tester.pumpWidget(form());
      await _settle(tester);
      final field = find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is UnaTextFormField && w.id == 'field2',
        ),
        matching: find.byType(EditableText),
      );
      await tester.tap(field);
      await showKeyboard(tester);

      // The label goes under the bar, the caret's line stays in view.
      final bar = tester.getRect(find.byType(UnaAppBar)).bottom;
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.jumpTo(
        position.pixels + tester.getRect(find.text('Label 2')).bottom - bar,
      );
      await tester.pump();
      expect(tester.getRect(find.text('Label 2')).top, lessThan(bar));

      await tester.enterText(field, 'a');
      await _settle(tester);
      expect(tester.getRect(find.text('Label 2')).top, greaterThan(bar));
    });

    testWidgets('keeps to its caret when the field is taller than what is '
        'left of the page', (tester) async {
      useScreen(tester);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final lines = List.generate(60, (i) => 'Line $i').join('\n');
      await tester.pumpWidget(
        UnaApp(
          home: UnaScaffold(
            body: UnaPageContainer(
              scrollable: true,
              child: UnaColumn(
                children: [
                  const SizedBox(height: 300),
                  UnaTextarea(
                    focusNode: focus,
                    initialValue: lines,
                    minHeight: 1400,
                    maxHeight: 1400,
                  ),
                  const SizedBox(height: 300),
                ],
              ),
            ),
          ),
        ),
      );
      await _settle(tester);
      focus.requestFocus();
      await showKeyboard(tester);

      // The caret, at the end of the text, shows; the field's top does not.
      final editable = tester.state<EditableTextState>(
        find.byType(EditableText),
      );
      final caret = MatrixUtils.transformRect(
        editable.renderEditable.getTransformTo(null),
        editable.renderEditable.getLocalRectForCaret(
          editable.textEditingValue.selection.extent,
        ),
      );
      expect(caret.top, greaterThanOrEqualTo(0));
      expect(caret.bottom, lessThanOrEqualTo(keyboardTop));
      expect(tester.takeException(), isNull);
    });
  });

  group('what floats', () {
    testWidgets('a popover under an anchor at the keyboard opens above it', (
      tester,
    ) async {
      useScreen(tester);
      final controller = UnaPopoverController();
      addTearDown(controller.dispose);
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      await tester.pumpWidget(
        UnaApp(
          home: UnaScaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: UnaPopover(
                controller: controller,
                builder: (_) => const SizedBox(
                  key: ValueKey('content'),
                  width: 200,
                  height: 200,
                ),
                child: const SizedBox(
                  key: ValueKey('anchor'),
                  width: 200,
                  height: 40,
                ),
              ),
            ),
          ),
        ),
      );
      controller.open();
      await _settle(tester);

      final anchor = tester.getRect(find.byKey(const ValueKey('anchor')));
      final content = tester.getRect(find.byKey(const ValueKey('content')));
      // The anchor stands on the keyboard: under it there is no room.
      expect(anchor.bottom, moreOrLessEquals(keyboardTop, epsilon: 1));
      expect(content.bottom, lessThanOrEqualTo(anchor.top));
      expect(content.top, greaterThanOrEqualTo(0));
    });

    testWidgets('a popover is no taller than what the keyboard leaves', (
      tester,
    ) async {
      useScreen(tester);
      final controller = UnaPopoverController();
      addTearDown(controller.dispose);
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      await tester.pumpWidget(
        UnaApp(
          home: UnaScaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: UnaPopover(
                controller: controller,
                padding: EdgeInsets.zero,
                builder: (_) => const SingleChildScrollView(
                  key: ValueKey('content'),
                  child: SizedBox(width: 200, height: 900),
                ),
                child: const SizedBox(width: 200, height: 40),
              ),
            ),
          ),
        ),
      );
      controller.open();
      await _settle(tester);

      final content = tester.getRect(find.byKey(const ValueKey('content')));
      expect(content.bottom, lessThanOrEqualTo(keyboardTop));
      expect(content.height, lessThanOrEqualTo(keyboardTop));
    });

    testWidgets('a popover that is open follows the keyboard coming up', (
      tester,
    ) async {
      useScreen(tester);
      final controller = UnaPopoverController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        UnaApp(
          home: Align(
            alignment: const Alignment(0, .1),
            child: UnaPopover(
              controller: controller,
              builder: (_) => const SizedBox(
                key: ValueKey('content'),
                width: 200,
                height: 200,
              ),
              child: const SizedBox(
                key: ValueKey('anchor'),
                width: 200,
                height: 40,
              ),
            ),
          ),
        ),
      );
      controller.open();
      await _settle(tester);
      final anchor = tester.getRect(find.byKey(const ValueKey('anchor')));
      expect(
        tester.getRect(find.byKey(const ValueKey('content'))).top,
        greaterThanOrEqualTo(anchor.bottom),
      );

      await showKeyboard(tester);
      expect(
        tester.getRect(find.byKey(const ValueKey('content'))).bottom,
        lessThanOrEqualTo(anchor.top),
      );
    });

    testWidgets('showUnaPopover keeps clear of the keyboard', (tester) async {
      useScreen(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      await tester.pumpWidget(
        const UnaApp(home: UnaScaffold(body: SizedBox.expand())),
      );
      final context = tester.element(find.byType(SizedBox).first);
      unawaited(
        showUnaPopover<void>(
          context: context,
          anchorRect: Rect.fromLTWH(100, keyboardTop - 60, 100, 40),
          builder: (_) =>
              const SizedBox(key: ValueKey('content'), width: 200, height: 200),
        ),
      );
      await _settle(tester);

      final content = tester.getRect(find.byKey(const ValueKey('content')));
      expect(content.bottom, lessThanOrEqualTo(keyboardTop - 60));
    });

    testWidgets('a sheet follows the keyboard at once, so the field that '
        'showed itself is not closed over', (tester) async {
      useScreen(tester);
      await tester.pumpWidget(
        const UnaApp(home: UnaScaffold(body: SizedBox.expand())),
      );
      unawaited(
        showUnaSheet<void>(
          context: tester.element(find.byType(SizedBox).first),
          builder: (context) => UnaSheet(
            title: const Text('New task'),
            actions: [UnaButton(onPressed: () {}, child: const Text('Add'))],
            child: UnaColumn(
              gap: GapSize.md,
              children: [
                for (var i = 0; i < 6; i++)
                  UnaTextFormField(id: 'sheet$i', label: Text('Field $i')),
              ],
            ),
          ),
        ),
      );
      await _settle(tester);

      final last = find.byType(EditableText).last;
      await tester.showKeyboard(last);
      // One frame, as a browser and an old Android report it.
      await showKeyboard(tester);

      final add = tester.getRect(find.text('Add'));
      expect(add.bottom, lessThanOrEqualTo(keyboardTop));
      expect(tester.getRect(last).bottom, lessThan(add.top));
      expect(tester.getRect(last).top, greaterThan(0));
    });

    testWidgets('a dialog stands in what the keyboard leaves and tells its '
        'content of no keyboard', (tester) async {
      useScreen(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      await tester.pumpWidget(
        const UnaApp(home: UnaScaffold(body: SizedBox.expand())),
      );
      EdgeInsets? seen;
      unawaited(
        showUnaDialog<void>(
          context: tester.element(find.byType(SizedBox).first),
          builder: (_) => UnaDialog(
            title: const Text('Rename'),
            child: Builder(
              builder: (context) {
                seen = MediaQuery.viewInsetsOf(context);
                return const UnaTextField(key: ValueKey('name'));
              },
            ),
          ),
        ),
      );
      await _settle(tester);

      expect(seen, EdgeInsets.zero);
      // Centred in what is left: the title and the field are as far from
      // the top of the screen as from the keyboard.
      final top = tester.getRect(find.text('Rename')).top;
      final bottom = tester.getRect(find.byKey(const ValueKey('name'))).bottom;
      expect(bottom, lessThan(keyboardTop));
      expect(
        (top + bottom) / 2,
        moreOrLessEquals(keyboardTop / 2, epsilon: 24),
      );
    });
  });

  group('a conversation over a composer', () {
    Widget chat({EdgeInsets? padding}) => UnaApp(
      home: UnaScaffold(
        appBar: const UnaAppBar(title: Text('Ada')),
        footer: const SizedBox(
          key: ValueKey('composer'),
          height: 64,
          width: double.infinity,
          child: UnaTextField(placeholder: Text('Message')),
        ),
        body: UnaChatList<int>(
          messages: [for (var i = 0; i < 40; i++) i],
          idOf: (m) => m,
          padding: padding,
          itemBuilder: (context, item) =>
              SizedBox(height: 40, child: Text('Message ${item.message}')),
        ),
      ),
    );

    testWidgets('rests its newest message on the composer, also on the '
        'keyboard, and stops its oldest under the bar', (tester) async {
      useScreen(tester);
      await tester.pumpWidget(chat());
      await _settle(tester);

      Rect composer() => tester.getRect(find.byKey(const ValueKey('composer')));
      expect(composer().bottom, screen.height);
      expect(
        tester.getRect(find.text('Message 39')).bottom,
        lessThanOrEqualTo(composer().top),
      );

      await tester.showKeyboard(find.byType(EditableText));
      await showKeyboard(tester);
      expect(composer().bottom, keyboardTop);
      expect(
        tester.getRect(find.text('Message 39')).bottom,
        lessThanOrEqualTo(composer().top),
      );

      // The far end of a lazy list is a guess until it is built.
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      for (var i = 0; i < 6; i++) {
        position.jumpTo(position.minScrollExtent);
        await tester.pump();
      }
      expect(
        tester.getRect(find.text('Message 0')).top,
        greaterThanOrEqualTo(tester.getRect(find.byType(UnaAppBar)).bottom),
      );
    });

    testWidgets('uses a padding it is given as it is', (tester) async {
      useScreen(tester);
      await tester.pumpWidget(chat(padding: const EdgeInsets.all(8)));
      await _settle(tester);
      expect(
        tester.getRect(find.text('Message 39')).bottom,
        screen.height - 8,
      );
    });
  });

  group('KeyboardAvoider', () {
    testWidgets('ends its child at the keyboard and tells it of none', (
      tester,
    ) async {
      useScreen(tester);
      EdgeInsets? seen;
      var builds = 0;
      Widget app({required bool enabled}) => UnaApp(
        home: KeyboardAvoider(
          enabled: enabled,
          child: _Counted(
            onInit: () => builds++,
            child: Builder(
              builder: (context) {
                seen = MediaQuery.viewInsetsOf(context);
                return const SizedBox.expand(key: ValueKey('page'));
              },
            ),
          ),
        ),
      );
      await tester.pumpWidget(app(enabled: true));
      expect(tester.getSize(find.byKey(const ValueKey('page'))), screen);

      await showKeyboard(tester);
      expect(
        tester.getRect(find.byKey(const ValueKey('page'))).bottom,
        keyboardTop,
      );
      expect(seen!.bottom, 0);

      // Switched off, the child is where it would be without it, and is
      // the same child.
      await tester.pumpWidget(app(enabled: false));
      await tester.pump();
      expect(tester.getSize(find.byKey(const ValueKey('page'))), screen);
      expect(seen!.bottom, keyboard);
      expect(builds, 1);
    });

    testWidgets('a UnaSidebarScaffold ends its body at the keyboard unless '
        'told not to', (tester) async {
      useScreen(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      Widget app({required bool resize}) => UnaApp(
        home: UnaSidebarScaffold(
          resizeToAvoidBottomInset: resize,
          sidebar: const UnaSidebar(),
          body: const SizedBox.expand(key: ValueKey('page')),
        ),
      );
      await tester.pumpWidget(app(resize: true));
      await tester.pump();
      expect(
        tester.getRect(find.byKey(const ValueKey('page'))).bottom,
        keyboardTop,
      );

      await tester.pumpWidget(app(resize: false));
      await tester.pump();
      expect(
        tester.getRect(find.byKey(const ValueKey('page'))).bottom,
        screen.height,
      );
    });
  });

  group('dragging a scroll view', () {
    Widget page(FocusNode focus, {ScrollBehavior? behavior, Widget? field}) =>
        UnaApp(
          scrollBehavior: behavior ?? const UnaScrollBehavior(),
          home: UnaScaffold(
            body: ListView(
              key: const ValueKey('list'),
              children: [
                field ?? UnaTextField(focusNode: focus),
                for (var i = 0; i < 40; i++)
                  SizedBox(height: 48, child: Text('Row $i')),
              ],
            ),
          ),
        );

    Future<void> dragList(WidgetTester tester) async {
      await tester.dragFrom(const Offset(195, 600), const Offset(0, -120));
      await tester.pump();
    }

    testWidgets('lets the keyboard go on a touch platform', (tester) async {
      useScreen(tester);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(page(focus));
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasFocus, isTrue);

      await dragList(tester);
      expect(focus.hasFocus, isFalse);
    });

    testWidgets("is the platform's to decide: a touch platform lets the "
        'keyboard go, a desktop keeps it', (tester) async {
      for (final platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        try {
          late ScrollViewKeyboardDismissBehavior behavior;
          await tester.pumpWidget(
            UnaApp(
              home: Builder(
                builder: (context) {
                  behavior = ScrollConfiguration.of(
                    context,
                  ).getKeyboardDismissBehavior(context);
                  return const SizedBox.shrink();
                },
              ),
            ),
          );
          final touch = switch (platform) {
            TargetPlatform.android ||
            TargetPlatform.iOS ||
            TargetPlatform.fuchsia => true,
            _ => false,
          };
          expect(
            behavior,
            touch
                ? ScrollViewKeyboardDismissBehavior.onDrag
                : ScrollViewKeyboardDismissBehavior.manual,
            reason: '$platform',
          );
          await tester.pumpWidget(const SizedBox.shrink());
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      }
    });

    testWidgets('keeps it where the app or the scroll view says so', (
      tester,
    ) async {
      useScreen(tester);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        page(
          focus,
          behavior: const UnaScrollBehavior(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();

      await dragList(tester);
      expect(focus.hasFocus, isTrue);
    });

    testWidgets("keeps it for the field's own text, scrolled in the field", (
      tester,
    ) async {
      useScreen(tester);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        page(
          focus,
          field: UnaTextarea(
            focusNode: focus,
            initialValue: List.generate(60, (i) => 'Line $i').join('\n'),
            minHeight: 160,
            maxHeight: 160,
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();

      final listBefore = tester.getTopLeft(find.text('Row 0'));
      await tester.dragFrom(
        tester.getCenter(find.byType(EditableText)),
        const Offset(0, -60),
      );
      await tester.pump();
      // The text moved, not the page, and the field still has the focus.
      expect(tester.getTopLeft(find.text('Row 0')), listBefore);
      expect(focus.hasFocus, isTrue);
    });

    testWidgets('keeps it for a list in a popover under the field', (
      tester,
    ) async {
      useScreen(tester);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final controller = UnaPopoverController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        page(
          focus,
          field: UnaPopover(
            controller: controller,
            requestFocus: false,
            padding: EdgeInsets.zero,
            builder: (_) => SizedBox(
              width: 240,
              height: 160,
              child: ListView(
                key: const ValueKey('suggestions'),
                children: [
                  for (var i = 0; i < 30; i++)
                    SizedBox(height: 40, child: Text('Suggestion $i')),
                ],
              ),
            ),
            child: UnaTextField(focusNode: focus),
          ),
        ),
      );
      focus.requestFocus();
      controller.open();
      await _settle(tester);

      await tester.drag(
        find.byKey(const ValueKey('suggestions')),
        const Offset(0, -80),
      );
      await tester.pump();
      expect(find.text('Suggestion 0').hitTestable(), findsNothing);
      expect(focus.hasFocus, isTrue);
    });
  });

  group('a debug build says so', () {
    Future<List<String>> printedWhile(
      WidgetTester tester,
      Widget app,
      FocusNode focus,
    ) async {
      final printed = <String>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
      try {
        await tester.pumpWidget(app);
        focus.requestFocus();
        await showKeyboard(tester);
        await tester.pump(
          KeyboardCoverCheckSettle.duration + const Duration(milliseconds: 50),
        );
        // Once: more of the keyboard changes nothing.
        await showKeyboard(tester, keyboard + 20);
        await tester.pump(
          KeyboardCoverCheckSettle.duration + const Duration(milliseconds: 50),
        );
      } finally {
        debugPrint = original;
      }
      return printed;
    }

    testWidgets('when a field is typed in behind the keyboard with nothing '
        'that scrolls', (tester) async {
      useScreen(tester);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final printed = await printedWhile(
        tester,
        UnaApp(
          home: Align(
            alignment: Alignment.bottomCenter,
            child: UnaTextField(focusNode: focus, semanticLabel: 'Email'),
          ),
        ),
        focus,
      );
      expect(printed, hasLength(1));
      expect(printed.single, contains('behind the keyboard'));
      expect(printed.single, contains('"Email"'));
      expect(printed.single, contains('No vertical scroll view'));
    });

    testWidgets('when the scroll view around the field reaches under the '
        'keyboard', (tester) async {
      useScreen(tester);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final printed = await printedWhile(
        tester,
        UnaApp(
          home: UnaScaffold(
            resizeToAvoidBottomInset: false,
            body: ListView(
              children: [
                const SizedBox(height: 700),
                UnaTextField(focusNode: focus),
              ],
            ),
          ),
        ),
        focus,
      );
      expect(printed, hasLength(1));
      expect(printed.single, contains('reaches under the keyboard'));
    });

    testWidgets('and says nothing of a field a scaffold page scrolled into '
        'view, nor when it is switched off', (tester) async {
      useScreen(tester);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      Widget covered() => UnaApp(
        home: Align(
          alignment: Alignment.bottomCenter,
          child: UnaTextField(focusNode: focus),
        ),
      );
      final scrolled = await printedWhile(
        tester,
        UnaApp(
          home: UnaScaffold(
            body: ListView(
              children: [
                const SizedBox(height: 700),
                UnaTextField(focusNode: focus),
                const SizedBox(height: 700),
              ],
            ),
          ),
        ),
        focus,
      );
      expect(scrolled, isEmpty);

      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpWidget(const SizedBox.shrink());
      KeyboardAvoider.debugCheckCoveredFields = false;
      try {
        expect(await printedWhile(tester, covered(), focus), isEmpty);
      } finally {
        KeyboardAvoider.debugCheckCoveredFields = true;
      }
    });
  });
}

/// Frames enough for a reveal, a popover's entrance and a dialog's.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// How long the check waits; see `KeyboardCoverCheck.settle`, which the
/// barrel does not export.
abstract final class KeyboardCoverCheckSettle {
  static const duration = Duration(milliseconds: 500);
}

class _Counted extends StatefulWidget {
  const _Counted({required this.onInit, required this.child});

  final VoidCallback onInit;
  final Widget child;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
