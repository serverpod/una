import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

/// The window each form factor is rendered in by [pumpUna].
///
/// A common phone and a common laptop, so "does not overflow" means
/// something: the desktop size is above the theme's `md` breakpoint and the
/// phone size below it.
const Map<FormFactor, Size> kSurfaceSizes = {
  FormFactor.desktop: Size(1280, 800),
  FormFactor.mobile: Size(390, 844),
};

/// Pumps [child] as the home of a [UnaApp].
///
/// The window is sized for [formFactor] (or to [surfaceSize]) and the form
/// factor is pinned on the app, so the theme never depends on which of the
/// two this helper happened to set first. [child] is wrapped in a
/// [Directionality] for [textDirection].
///
/// Frames are pumped at fixed intervals rather than with `pumpAndSettle`:
/// several widgets under test animate forever (`UnaTypingIndicator`), and a
/// theme change between two calls is itself a 200 ms animation.
Future<void> pumpUna(
  WidgetTester tester,
  Widget child, {
  FormFactor formFactor = FormFactor.desktop,
  TextDirection textDirection = TextDirection.ltr,
  UnaThemeData? theme,
  UnaThemeData? darkTheme,
  UnaThemeMode? themeMode,
  Size? surfaceSize,
  bool pinFormFactor = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = surfaceSize ?? kSurfaceSizes[formFactor]!;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    UnaApp(
      theme: theme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      formFactor: pinFormFactor ? formFactor : null,
      home: Directionality(textDirection: textDirection, child: child),
    ),
  );
  await settle(tester);
}

/// Lets theme transitions and the short implicit animations inside the
/// widgets under test (120–200 ms) run out, without waiting for anything
/// that never ends.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump(const Duration(milliseconds: 250));
}
