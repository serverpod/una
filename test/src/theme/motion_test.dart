import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/src/utils/entrance.dart';
import 'package:una/una.dart';

void main() {
  group('MotionSpring', () {
    test('compares by value', () {
      expect(
        const MotionSpring(duration: Duration(milliseconds: 300), bounce: .2),
        // Not const on purpose: two instances, one value.
        // ignore: prefer_const_constructors
        MotionSpring(duration: Duration(milliseconds: 300), bounce: .2),
      );
      expect(
        const MotionSpring(),
        isNot(const MotionSpring(bounce: .1)),
      );
    });

    test('reads as finished at its perceptual duration', () {
      const spring = MotionSpring();
      final simulation = spring.simulation(start: 0, end: 1);
      expect(simulation.x(.25), closeTo(1, .02));
      expect(simulation.x(.125), lessThan(.95));
      // By its settle duration less than half a percent is left.
      final settle = spring.settleDuration.inMicroseconds / 1e6;
      expect(simulation.x(settle), closeTo(1, .005));
      expect(spring.settleDuration, greaterThan(spring.duration));
      // And the simulation ends exactly on the target.
      expect(simulation.isDone(1), isTrue);
      expect(simulation.x(1), 1);
    });

    test('without bounce it never overshoots; with bounce it does', () {
      double peak(MotionSpring spring) {
        final simulation = spring.simulation(start: 0, end: 1);
        var max = 0.0;
        for (var t = 0.0; t < 2; t += .004) {
          final x = simulation.x(t);
          if (x > max) max = x;
        }
        return max;
      }

      expect(peak(const MotionSpring()), lessThanOrEqualTo(1));
      expect(peak(const MotionSpring(bounce: .3)), greaterThan(1.01));
      expect(peak(const MotionSpring(bounce: .3)), lessThan(1.2));
    });

    test('the curve runs from 0 to 1 and compares by value', () {
      const curve = MotionSpringCurve(MotionSpring());
      expect(curve.transform(0), 0);
      expect(curve.transform(1), 1);
      expect(curve.transform(.5), greaterThan(.8));
      // No pop at the end: the last few percent of the time cover almost
      // none of the distance.
      expect(curve.transform(.97), closeTo(1, .002));
      // Monotone for a spring without bounce.
      var previous = 0.0;
      for (var t = 0.0; t <= 1; t += .01) {
        final value = curve.transform(t);
        expect(value, greaterThanOrEqualTo(previous));
        previous = value;
      }
      expect(const MotionSpring().curve, curve);
      expect(MotionSpring.instant.curve.transform(.1), 1);
    });
  });

  group('Motion', () {
    test('compares by value and copies', () {
      expect(Motion.lively.copyWith(), Motion.lively);
      expect(Motion.lively, isNot(Motion.calm));
      expect(
        Motion.calm.copyWith(pressScale: .9),
        isNot(Motion.calm),
      );
      expect(Motion.calm.copyWith(pressScale: .9).pressScale, .9);
    });

    test('two motions with the same cubic, each created anew, are equal', () {
      // Not const on purpose: a `Cubic` has no `==`, and this is what a
      // `Motion` put together in a build method looks like.
      Motion build() => Motion.lively.copyWith(
        // ignore: prefer_const_constructors
        standard: Cubic(.2, 0, 0, 1),
        // ignore: prefer_const_constructors
        emphasized: Cubic(.16, 1, .3, 1),
        // ignore: prefer_const_constructors
        exit: Cubic(.4, 0, 1, 1),
      );
      expect(build(), build());
      expect(build().hashCode, build().hashCode);
      // The defaults are those numbers: equal to the constant, too.
      expect(build(), Motion.lively);
      expect(
        // ignore: prefer_const_constructors
        Motion.lively.copyWith(standard: Cubic(.3, 0, 0, 1)),
        isNot(Motion.lively),
      );
      // Any other curve is compared as Flutter compares it.
      expect(
        Motion.lively.copyWith(standard: Curves.easeInOutCubicEmphasized),
        Motion.lively.copyWith(standard: Curves.easeInOutCubicEmphasized),
      );
      expect(
        Motion.lively.copyWith(standard: Curves.linear),
        isNot(Motion.lively.copyWith(standard: Curves.decelerate)),
      );
    });

    test('the entrance of equal motions is one value', () {
      // ignore: prefer_const_constructors
      final a = Motion.lively.copyWith(standard: Cubic(.2, 0, 0, 1));
      // ignore: prefer_const_constructors
      final b = Motion.lively.copyWith(standard: Cubic(.2, 0, 0, 1));
      // Compared by value, so a theme built twice from the same tokens
      // plays the same entrance without anything being kept.
      expect(EntranceSpec.of(a), EntranceSpec.of(b));
      expect(EntranceSpec.fade(a), EntranceSpec.fade(b));
      expect(EntranceSpec.of(a).hashCode, EntranceSpec.of(b).hashCode);
      expect(
        EntranceSpec.of(a),
        isNot(
          EntranceSpec.of(
            a.copyWith(snappy: a.snappy.copyWith(bounce: .3)),
          ),
        ),
      );
      expect(
        EntranceSpec.fade(a),
        isNot(EntranceSpec.fade(a.copyWith(standard: Curves.linear))),
      );
    });

    test('reduce takes the movement out and keeps a short fade', () {
      final reduced = Motion.lively.reduce();
      expect(reduced.reduced, isTrue);
      expect(reduced.snappy.isInstant, isTrue);
      expect(reduced.smooth.isInstant, isTrue);
      expect(reduced.bouncy.isInstant, isTrue);
      expect(reduced.pressScale, 1);
      expect(reduced.indicatorStretch, 0);
      expect(reduced.overlayScale, 1);
      expect(reduced.overlayTravel, 0);
      expect(reduced.slow, Motion.lively.fast);
      expect(reduced.reduce(), same(reduced));
    });

    test('none has no duration at all', () {
      expect(Motion.none.fast, Duration.zero);
      expect(Motion.none.slow, Duration.zero);
      expect(Motion.none.snappy.isInstant, isTrue);
      expect(Motion.none.reduced, isTrue);
    });
  });

  group('the theme', () {
    test('una is lively, the shadcn styles are calm', () {
      expect(StyleTokens.fluid.motion, Motion.lively);
      expect(StyleTokens.fluidMobile.motion, Motion.lively);
      expect(StyleTokens.crisp.motion, Motion.calm);
      expect(StyleTokens.pebble.motion, Motion.calm);
      expect(StyleTokens.sharp.motion, Motion.calm);
      expect(UnaThemeData().motion, Motion.lively);
      expect(UnaThemeData(style: StyleTokens.crisp).motion, Motion.calm);
    });

    test('UnaThemeData(motion:) replaces the style motion on both form '
        'factors', () {
      final theme = UnaThemeData(motion: Motion.none);
      expect(theme.motion, Motion.none);
      expect(
        theme.withFormFactor(FormFactor.mobile).motion,
        Motion.none,
      );
      // Everything else about the style is untouched.
      expect(theme.style.buttonHeight, UnaThemeData().style.buttonHeight);
      expect(theme.primaryButtonTheme, UnaThemeData().primaryButtonTheme);
    });

    test('the override survives copyWith, and can be replaced', () {
      final theme = UnaThemeData(motion: Motion.none);
      expect(theme.copyWith(style: StyleTokens.sharp).motion, Motion.none);
      expect(
        theme.copyWith(radius: BorderRadius.zero).motion,
        Motion.none,
      );
      expect(theme.copyWith(motion: Motion.calm).motion, Motion.calm);
      expect(
        UnaThemeData().copyWith(motion: Motion.calm),
        UnaThemeData(motion: Motion.calm),
      );
    });

    test('a theme built twice with the same motion is equal', () {
      final custom = Motion.lively.copyWith(pressScale: .9);
      expect(UnaThemeData(motion: custom), UnaThemeData(motion: custom));
      expect(
        UnaThemeData(motion: Motion.lively),
        UnaThemeData(),
        reason: 'passing the style motion explicitly changes nothing',
      );
      expect(UnaThemeData(motion: custom), isNot(UnaThemeData()));
    });

    test('a theme rebuilt with an equal motion made of new curves is '
        'equal: nothing re-animates', () {
      UnaThemeData build() => UnaThemeData(
        // ignore: prefer_const_constructors
        motion: Motion.lively.copyWith(standard: Cubic(.2, 0, 0, 1)),
      );
      expect(build(), build());
      expect(build().hashCode, build().hashCode);
    });

    test('StyleTokens.copyWith(motion:) reaches the phone metrics', () {
      final style = StyleTokens.fluid.copyWith(motion: Motion.calm);
      expect(style.motion, Motion.calm);
      expect(style.forFormFactor(FormFactor.mobile).motion, Motion.calm);
    });

    // Android's Remove animations.
    testWidgets('Motion.of honours disableAnimations', (tester) async {
      late Motion plain;
      late Motion reduced;
      await tester.pumpWidget(
        UnaApp(
          home: Builder(
            builder: (context) {
              plain = Motion.of(context);
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: Builder(
                  builder: (context) {
                    reduced = Motion.of(context);
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      );
      expect(plain, Motion.lively);
      expect(reduced, Motion.lively.reduce());
      expect(reduced.reduced, isTrue);
    });

    // iOS's Reduce Motion, which is the platform's before Flutter 3.50 has
    // it in the MediaQuery: read there, and followed live under UnaApp.
    testWidgets('Motion.of honours Reduce Motion, and follows it', (
      tester,
    ) async {
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      late Motion motion;
      await tester.pumpWidget(
        UnaApp(
          home: Builder(
            builder: (context) {
              motion = Motion.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(motion, Motion.lively);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      await tester.pump();
      expect(motion, Motion.lively.reduce());

      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      expect(motion, Motion.lively);
    });

    testWidgets('Motion.of reads Reduce Motion without an UnaApp', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      late Motion motion;
      await tester.pumpWidget(
        UnaTheme(
          data: UnaThemeData(),
          child: Builder(
            builder: (context) {
              motion = Motion.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(motion.reduced, isTrue);
    });
  });
}
