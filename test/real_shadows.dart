import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// [testWidgets] with real shadows: flutter_test turns on
/// [debugDisableShadows], which drops a shadow's blur, and these tests are
/// about the blur.
///
/// The flag is put back at the end of [body], not in a tear-down: Flutter
/// before 3.50 checks that the painting debug flags are back to their
/// defaults before it runs the tear-downs, and fails the test otherwise.
void testWidgetsWithShadows(
  String description,
  WidgetTesterCallback body, {
  bool? skip,
}) {
  testWidgets(description, skip: skip, (tester) async {
    debugDisableShadows = false;
    try {
      await body(tester);
    } finally {
      debugDisableShadows = true;
    }
  });
}
