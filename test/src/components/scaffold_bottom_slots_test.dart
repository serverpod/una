import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

const _button = Key('button');
const _second = Key('second');
const _bar = Key('bar');

/// A phone screen, with nothing in the way at its edges.
const _screen = Size(390, 844);

Widget _save({Key key = _button}) =>
    UnaButton(key: key, onPressed: () {}, child: const Text('Save'));

Widget _bottomBar() => UnaBottomNavigationBar(
  key: _bar,
  floating: false,
  selectedIndex: 0,
  onDestinationSelected: (_) {},
  destinations: const [
    UnaNavigationDestination(icon: SizedBox(), label: 'Home'),
    UnaNavigationDestination(icon: SizedBox(), label: 'Settings'),
  ],
);

/// Puts a button above the bottom bar, as an app would. The ways an app
/// does that most often are also the ways that used to put the button in
/// the middle of the screen, or off it.
void main() {
  late MediaQueryData page;

  Future<void> pump(WidgetTester tester, Widget scaffold) async {
    tester.view.physicalSize = _screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UnaApp(home: scaffold));
    await tester.pump(const Duration(seconds: 1));
  }

  Widget body() => Builder(
    builder: (context) {
      page = MediaQuery.of(context);
      return const SizedBox.expand();
    },
  );

  Rect rect(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

  group('a footer is as tall as its content', () {
    for (final (name, footer) in <(String, Widget Function())>[
      ('Center', () => Center(child: _save())),
      ('Align', () => Align(child: _save())),
      (
        'Container(alignment:)',
        () => Container(alignment: Alignment.center, child: _save()),
      ),
      ('Column', () => Column(children: [_save()])),
      ('SafeArea + Padding', () => SafeArea(child: Center(child: _save()))),
    ]) {
      testWidgets('around a $name', (tester) async {
        await pump(
          tester,
          UnaScaffold(
            footer: footer(),
            bottomNavigationBar: _bottomBar(),
            body: body(),
          ),
        );
        final button = rect(tester, _button);
        final bar = rect(tester, _bar);
        // Right on the bar, in the middle of the line.
        expect(button.bottom, moreOrLessEquals(bar.top));
        expect(button.center.dx, moreOrLessEquals(_screen.width / 2));
        // And the page is told the footer is a button high, not a screen.
        expect(
          page.padding.bottom,
          moreOrLessEquals(_screen.height - button.top),
        );
      });
    }

    testWidgets('two buttons in a Column stack above the bar', (tester) async {
      await pump(
        tester,
        UnaScaffold(
          footer: Column(
            children: [
              _save(),
              _save(key: _second),
            ],
          ),
          bottomNavigationBar: _bottomBar(),
          body: body(),
        ),
      );
      expect(
        rect(tester, _second).bottom,
        moreOrLessEquals(rect(tester, _bar).top),
      );
      expect(rect(tester, _button).bottom, rect(tester, _second).top);
    });

    testWidgets('one taller than the screen is held to the screen', (
      tester,
    ) async {
      await pump(
        tester,
        UnaScaffold(
          footer: const SizedBox(key: _button, height: 2000),
          body: body(),
        ),
      );
      expect(rect(tester, _button).height, _screen.height);
    });

    testWidgets('a banner too', (tester) async {
      await pump(
        tester,
        UnaScaffold(
          banner: const Center(child: SizedBox(key: _button, height: 40)),
          body: body(),
        ),
      );
      expect(page.padding.top, moreOrLessEquals(40));
    });
  });

  group('a slot that takes the whole screen is reported', () {
    for (final (name, scaffold, hint) in <(String, Widget Function(), String)>[
      (
        'floatingActionButton',
        () => UnaScaffold(
          floatingActionButton: Center(child: _save()),
          body: const SizedBox.expand(),
        ),
        'floatingActionButtonLocation',
      ),
      (
        'bottomSheet',
        () => UnaScaffold(
          bottomSheet: Center(child: _save()),
          body: const SizedBox.expand(),
        ),
        'footer',
      ),
      (
        'bottomNavigationBar',
        () => UnaScaffold(
          bottomNavigationBar: Center(child: _save()),
          body: const SizedBox.expand(),
        ),
        'footer',
      ),
    ]) {
      testWidgets('in $name, once', (tester) async {
        await pump(tester, scaffold());
        final error = tester.takeException();
        expect(error, isA<FlutterError>());
        final message = '$error';
        expect(message, contains('UnaScaffold.$name took the whole screen'));
        expect(message, contains(hint));
        // Not again on every frame that lays it out.
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('not for slots given their content', (tester) async {
      await pump(
        tester,
        UnaScaffold(
          floatingActionButton: UnaFloatingActionButton(
            icon: const PhosphorIcon(PhosphorIconsRegular.plus),
            semanticLabel: 'Add',
            onPressed: () {},
          ),
          bottomSheet: const SizedBox(height: 80),
          bottomNavigationBar: _bottomBar(),
          body: const SizedBox.expand(),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('not for an inline sheet at its detents', (tester) async {
      await pump(
        tester,
        const UnaScaffold(
          bottomSheet: UnaSheet(
            detents: [UnaSheetDetent.height(112), UnaSheetDetent.fraction(.6)],
            draggable: true,
            child: SizedBox(height: 400),
          ),
          body: SizedBox.expand(),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
