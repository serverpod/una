import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/chat_list/chat_list_basic.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

void main() {
  // A preview is a card in the middle of a page, under none of the page's
  // bars. Told about them, a scroll view in an example kept room for them:
  // a chat list on a phone stopped a bottom bar's height short of its end.
  testWidgets('an example does not inherit the page insets', (tester) async {
    EdgeInsets? seen;
    await tester.pumpWidget(
      UnaApp(
        home: MediaQuery(
          data: const MediaQueryData(
            padding: EdgeInsets.fromLTRB(4, 100, 4, 90),
            viewPadding: EdgeInsets.fromLTRB(4, 100, 4, 90),
          ),
          child: SingleChildScrollView(
            child: ExamplePreview(
              child: Builder(
                builder: (context) {
                  seen = MediaQuery.paddingOf(context);
                  return const SizedBox(height: 10);
                },
              ),
            ),
          ),
        ),
      ),
    );
    expect(seen, EdgeInsets.zero);
  });

  testWidgets("a chat list's newest message rests at its end in a preview", (
    tester,
  ) async {
    await tester.pumpWidget(
      UnaApp(
        home: const MediaQuery(
          data: MediaQueryData(
            size: Size(390, 844),
            padding: EdgeInsets.only(top: 100, bottom: 90),
          ),
          child: SingleChildScrollView(
            child: ExamplePreview(child: ChatListBasicExample()),
          ),
        ),
      ),
    );
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final list = tester.getRect(
      find.byWidgetPredicate(
        (w) => '${w.runtimeType}'.startsWith('UnaChatList<'),
      ),
    );
    var lowest = 0.0;
    for (final bubble in tester.widgetList(find.byType(UnaChatBubble))) {
      final rect = tester.getRect(find.byWidget(bubble));
      if (rect.bottom > lowest) lowest = rect.bottom;
    }
    // The list's own padding, and nothing for the page's bar.
    expect(list.bottom - lowest, lessThan(20));
  });
}
