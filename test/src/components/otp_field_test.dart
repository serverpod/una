import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/material.dart';
import 'package:una/src/app.dart';
import 'package:una/src/components/otp_field.dart';
import 'package:una/src/components/text_field.dart';
import 'package:una/src/icons/phosphor_icons.dart';
import 'package:una/src/theme/color_scheme/graphite.dart';
import 'package:una/src/theme/components/decorator.dart';
import 'package:una/src/theme/components/otp_field.dart';
import 'package:una/src/theme/data.dart';
import 'package:una/src/theme/style.dart';
import 'package:una/src/theme/theme.dart';
import 'package:una/src/utils/border.dart';

void main() {
  // Helper method to create a test widget wrapped in UnaApp and Scaffold
  Widget createTestWidget(Widget child, {UnaThemeData? theme}) {
    return UnaApp(
      builder: (context, child) => UnaMaterial(child: child!),
      theme: theme,
      home: Scaffold(body: child),
    );
  }

  group('UnaOtpField', () {
    testWidgets('UnaOtpField matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const UnaOtpField(
            maxLength: 6,
            children: [
              UnaOtpFieldGroup(
                children: [
                  UnaOtpFieldSlot(),
                  UnaOtpFieldSlot(),
                  UnaOtpFieldSlot(),
                ],
              ),
              Icon(PhosphorIconsRegular.dotOutline),
              UnaOtpFieldGroup(
                children: [
                  UnaOtpFieldSlot(),
                  UnaOtpFieldSlot(),
                  UnaOtpFieldSlot(),
                ],
              ),
            ],
          ),
        ),
      );

      await expectLater(
        find.byType(UnaOtpField),
        matchesGoldenFile('goldens/input_otp.png'),
      );
    });
  });

  group('slot rendering', () {
    const strip = UnaOtpField(
      maxLength: 6,
      initialValue: 'ABC',
      children: [
        UnaOtpFieldGroup(
          children: [
            UnaOtpFieldSlot(),
            UnaOtpFieldSlot(),
            UnaOtpFieldSlot(),
          ],
        ),
        // A fixed-width separator keeps every slot at an integer offset so
        // the pixel samples below never land on an anti-aliased edge.
        SizedBox(width: 16),
        UnaOtpFieldGroup(
          children: [
            UnaOtpFieldSlot(),
            UnaOtpFieldSlot(),
            UnaOtpFieldSlot(),
          ],
        ),
      ],
    );

    testWidgets('glyphs are centred and unclipped in their slots', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget(strip));
      await tester.pump();

      final slotRect = tester.getRect(find.byType(UnaOtpFieldSlot).first);
      final editable = tester.allRenderObjects
          .whereType<RenderEditable>()
          .first;
      final points = editable.getEndpointsForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 1),
      );
      final glyphLeft = editable.localToGlobal(points.first.point).dx;
      final glyphRight = editable.localToGlobal(points.last.point).dx;

      // Inside the slot — the 12px field padding used to leave the glyph
      // less horizontal room than its own width, which clipped it.
      expect(glyphLeft, greaterThanOrEqualTo(slotRect.left));
      expect(glyphRight, lessThanOrEqualTo(slotRect.right));

      // And centred on the slot's midline, caret reservation compensated.
      final glyphCenter = (glyphLeft + glyphRight) / 2;
      expect(glyphCenter, closeTo(slotRect.center.dx, 1));
    });

    testWidgets('focused ring paints above the neighbouring slots', (
      tester,
    ) async {
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        createTestWidget(
          RepaintBoundary(
            key: boundaryKey,
            child: const ColoredBox(
              color: Color(0xFFFFFFFF),
              child: Padding(padding: EdgeInsets.all(16), child: strip),
            ),
          ),
          // The pixel maths below needs transparent slots and an opaque
          // hairline to tell "ring over hairline" from the reverse. That is
          // shadcn's nova on neutral; una fills its slots with a
          // translucent wash and outlines them with one, which blend to
          // within the tolerance in either order.
          theme: UnaThemeData(
            style: StyleTokens.crisp,
            colorScheme: const GraphiteColorScheme.light(),
          ),
        ),
      );
      // The first slot of the second group: its ring overlaps the next
      // slot, whose hairlines used to be painted across it.
      await tester.tap(find.byType(UnaOtpFieldSlot).at(3));
      await tester.pump();

      late final ui.Image image;
      await tester.runAsync(() async {
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        image = await boundary.toImage();
      });
      final data = (await tester.runAsync(() => image.toByteData()))!;

      final boundaryRect = tester.getRect(find.byKey(boundaryKey));
      Color pixel(Offset global) {
        final local = global - boundaryRect.topLeft;
        final index = (local.dy.floor() * image.width + local.dx.floor()) * 4;
        return Color.fromARGB(
          data.getUint8(index + 3),
          data.getUint8(index),
          data.getUint8(index + 1),
          data.getUint8(index + 2),
        );
      }

      void expectColor(Color actual, Color expected, String reason) {
        for (final (a, b) in [
          (actual.r, expected.r),
          (actual.g, expected.g),
          (actual.b, expected.b),
        ]) {
          expect((a - b).abs(), lessThan(3 / 255), reason: reason);
        }
      }

      final theme = UnaTheme.of(tester.element(find.byType(UnaOtpField)));
      final ringWidth = theme.style.ringWidth;
      final ring = theme.colorScheme.ring.withValues(
        alpha: theme.style.ringOpacity,
      );
      const white = Color(0xFFFFFFFF);
      final hairline = Color.alphaBlend(theme.colorScheme.input, white);

      final slotRect = tester.getRect(find.byType(UnaOtpFieldSlot).at(3));

      // Mid-height of the ring's overhang into the next slot: the ring over
      // the white background.
      expectColor(
        pixel(Offset(slotRect.right + ringWidth / 2, slotRect.center.dy)),
        Color.alphaBlend(ring, white),
        'ring should overhang into the neighbouring slot',
      );

      // The same overhang where the neighbour's top hairline runs: the ring
      // must be painted over the hairline, not the other way round.
      expectColor(
        pixel(Offset(slotRect.right + ringWidth / 2, slotRect.top + 0.5)),
        Color.alphaBlend(ring, hairline),
        "the neighbour's hairline should sit under the ring",
      );

      // The ring's outer corner is rounded (the slot radius grown by the
      // ring width), so the corner of its bounding box stays unpainted.
      expectColor(
        pixel(
          Offset(
            slotRect.left - ringWidth + 0.5,
            slotRect.top - ringWidth + 0.5,
          ),
        ),
        white,
        'the ring should follow the rounded corner',
      );
    });

    testWidgets(
      'no-secondary-border variant leaves the ring to the decorator',
      (tester) async {
        await tester.pumpWidget(
          UnaApp(
            builder: (context, child) => UnaMaterial(child: child!),
            theme: UnaThemeData(disableSecondaryBorder: true),
            home: const Scaffold(body: strip),
          ),
        );
        await tester.pump();
        await tester.tap(find.byType(UnaOtpFieldSlot).at(3));
        await tester.pump();

        // This variant focuses with an inner 2px border instead of an
        // outward ring, so the strip must not paint one: the slot's
        // decoration reaches the input with the secondary border still
        // enabled (the theme-wide flag is what disables it), and no custom
        // paint in the strip draws outside the focused slot.
        final input = tester.widget<UnaTextField>(
          find.descendant(
            of: find.byType(UnaOtpFieldSlot).at(3),
            matching: find.byType(UnaTextField),
          ),
        );
        expect(input.decoration?.disableSecondaryBorder, isNot(true));
      },
    );

    testWidgets('the first slot of a group draws its left edge as themed', (
      tester,
    ) async {
      const color = Color(0xFFFF0000);
      await tester.pumpWidget(
        createTestWidget(
          strip,
          theme: UnaThemeData(
            otpFieldTheme: UnaOtpFieldTheme(
              decoration: UnaDecoration(
                border: UnaBorder.all(color: color, width: 4),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      UnaBorderSide? leftOf(int slot) => tester
          .widget<UnaTextField>(
            find.descendant(
              of: find.byType(UnaOtpFieldSlot).at(slot),
              matching: find.byType(UnaTextField),
            ),
          )
          .decoration
          ?.border
          ?.left;

      // Slots 0 and 3 start a group. The left edge used to be a 1px line in
      // `colorScheme.input`, whatever the theme said.
      for (final slot in [0, 3]) {
        expect(leftOf(slot)?.color, color);
        expect(leftOf(slot)?.width, 4);
      }
      // The others share the edge with the slot before them.
      expect(leftOf(1)?.width, 0);
      // `Border` paints a radius only over sides of one colour.
      expect(leftOf(1)?.color, color);
    });

    UnaDecoration? decorationOf(WidgetTester tester, int slot) => tester
        .widget<UnaTextField>(
          find.descendant(
            of: find.byType(UnaOtpFieldSlot).at(slot),
            matching: find.byType(UnaTextField),
          ),
        )
        .decoration;

    testWidgets('a radius on the decoration rounds the ends of each group', (
      tester,
    ) async {
      const radius = Radius.circular(12);
      final theme = UnaThemeData(
        otpFieldTheme: UnaOtpFieldTheme(
          decoration: UnaDecoration(
            border: UnaBorder.all(
              borderRadius: const BorderRadius.all(radius),
            ),
          ),
        ),
      );
      await tester.pumpWidget(createTestWidget(strip, theme: theme));
      await tester.pump();

      // The theme's own radii, at the control radius, used to win whatever
      // radius the decoration gave.
      BorderRadiusGeometry? radiusOf(int slot) =>
          decorationOf(tester, slot)?.border?.borderRadius;
      for (final first in [0, 3]) {
        expect(
          radiusOf(first),
          const BorderRadius.only(topLeft: radius, bottomLeft: radius),
        );
        expect(radiusOf(first + 1), BorderRadius.zero);
        expect(
          radiusOf(first + 2),
          const BorderRadius.only(topRight: radius, bottomRight: radius),
        );
      }

      // A group of one is rounded all round.
      await tester.pumpWidget(
        createTestWidget(
          const UnaOtpField(
            maxLength: 1,
            children: [
              UnaOtpFieldGroup(children: [UnaOtpFieldSlot()]),
            ],
          ),
          theme: theme,
        ),
      );
      await tester.pump();
      expect(radiusOf(0), const BorderRadius.all(radius));

      // A slot's own radius still wins.
      const own = BorderRadius.all(Radius.circular(2));
      await tester.pumpWidget(
        createTestWidget(
          const UnaOtpField(
            maxLength: 2,
            children: [
              UnaOtpFieldGroup(
                children: [
                  UnaOtpFieldSlot(firstBorderRadius: own),
                  UnaOtpFieldSlot(),
                ],
              ),
            ],
          ),
          theme: theme,
        ),
      );
      await tester.pump();
      expect(radiusOf(0), own);
    });

    testWidgets('the ring keeps the offset the decoration gives it', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          strip,
          theme: UnaThemeData(
            otpFieldTheme: UnaOtpFieldTheme(
              decoration: UnaDecoration(
                secondaryFocusedBorder: UnaBorder.all(width: 1, offset: 1),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // It used to be moved out to the theme's ring width.
      final decoration = decorationOf(tester, 0);
      final ring = decoration?.secondaryFocusedBorder;
      expect(ring?.offset, 1);
      // Still concentric with the slot: each rounded corner grows by the
      // offset.
      final slotCorner =
          (decoration!.border!.borderRadius! as BorderRadius).topLeft;
      final ringCorner = (ring!.borderRadius! as BorderRadius).topLeft;
      expect(ringCorner.x, slotCorner.x + 1);
    });
  });

  testWidgets('slots grow with the text scale', (tester) async {
    // A slot is a fixed box around one glyph, so it has to follow the text
    // scaler or the digit is clipped.
    Future<Size> slotSize(double scale) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: createTestWidget(
            const UnaOtpField(
              maxLength: 2,
              children: [
                UnaOtpFieldGroup(
                  children: [UnaOtpFieldSlot(), UnaOtpFieldSlot()],
                ),
              ],
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(UnaOtpFieldSlot).first);
    }

    final normal = await slotSize(1);
    final large = await slotSize(2);

    expect(large.width, normal.width * 2);
    expect(large.height, normal.height * 2);
  });
}
