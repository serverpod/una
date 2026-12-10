// Holds the bundled Phosphor fonts to the contour directions TrueType asks
// for: every outer contour clockwise, every hole counter-clockwise.
//
// Phosphor's own fonts wind many glyphs both ways, and macOS font smoothing,
// which emboldens a glyph by pushing its contours out along their direction,
// then thins the contours wound against the rest (the top arrow of
// `arrowsCounterClockwise` came out at 0.78 of its line, the bottom one at
// 1.22). `scripts/orient_phosphor_contours.py` fixes a font; this test fails
// on one that has not been through it.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const files = [
    'Phosphor.ttf',
    'Phosphor-Bold.ttf',
    'Phosphor-Fill.ttf',
    'Phosphor-Light.ttf',
    'Phosphor-Thin.ttf',
    'Phosphor-Duotone.ttf',
  ];

  for (final file in files) {
    test(
      '$file winds outer contours clockwise and holes counter-clockwise',
      () {
        final glyphs = _readGlyphs(
          File('fonts/phosphor/$file').readAsBytesSync(),
        );
        expect(glyphs.length, greaterThan(1500));
        final wrong = <int>[];
        var checked = 0;
        for (final (index, contours) in glyphs.indexed) {
          final polygons = [for (final c in contours) _flatten(c)];
          for (final (i, polygon) in polygons.indexed) {
            final area = _area(polygon);
            if (area.abs() < 1) continue; // A placeholder: no inside.
            var depth = 0;
            for (final (j, other) in polygons.indexed) {
              if (i != j && _mostlyInside(polygon, other)) depth++;
            }
            checked++;
            // Font units have y up, so clockwise is a negative area.
            if ((area < 0) != depth.isEven) {
              wrong.add(index);
              break;
            }
          }
        }
        expect(checked, greaterThan(1500));
        expect(
          wrong,
          isEmpty,
          reason:
              '${wrong.length} glyphs have contours wound the wrong way; run '
              'scripts/orient_phosphor_contours.py on fonts/phosphor/$file',
        );
      },
    );
  }
}

typedef _Point = ({double x, double y});

/// One contour: its points and whether each is on the curve.
typedef _Contour = ({List<_Point> points, List<bool> onCurve});

/// The simple glyphs of a TrueType font, by glyph index, each as its
/// contours (composite and empty glyphs have none).
List<List<_Contour>> _readGlyphs(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final tables = <String, int>{};
  final count = data.getUint16(4);
  for (var i = 0; i < count; i++) {
    final record = 12 + 16 * i;
    final tag = String.fromCharCodes(bytes.sublist(record, record + 4));
    tables[tag] = data.getUint32(record + 8);
  }
  final longLoca = data.getInt16(tables['head']! + 50) == 1;
  final glyphCount = data.getUint16(tables['maxp']! + 4);
  final loca = tables['loca']!;
  final glyf = tables['glyf']!;
  int offset(int i) => longLoca
      ? data.getUint32(loca + 4 * i)
      : data.getUint16(loca + 2 * i) * 2;

  return [
    for (var g = 0; g < glyphCount; g++)
      if (offset(g + 1) == offset(g))
        const <_Contour>[]
      else
        _readGlyph(data, glyf + offset(g)),
  ];
}

List<_Contour> _readGlyph(ByteData data, int at) {
  final contourCount = data.getInt16(at);
  if (contourCount <= 0) return const [];
  var p = at + 10;
  final ends = [
    for (var i = 0; i < contourCount; i++) data.getUint16(p + 2 * i),
  ];
  p += 2 * contourCount;
  p += 2 + data.getUint16(p); // Instructions.
  final pointCount = ends.last + 1;
  final flags = <int>[];
  while (flags.length < pointCount) {
    final flag = data.getUint8(p++);
    flags.add(flag);
    if (flag & 8 != 0) {
      for (var r = data.getUint8(p++); r > 0; r--) {
        flags.add(flag);
      }
    }
  }
  List<int> axis(int shortBit, int sameBit) {
    final values = <int>[];
    var value = 0;
    for (final flag in flags) {
      if (flag & shortBit != 0) {
        final delta = data.getUint8(p++);
        value += flag & sameBit != 0 ? delta : -delta;
      } else if (flag & sameBit == 0) {
        value += data.getInt16(p);
        p += 2;
      }
      values.add(value);
    }
    return values;
  }

  final xs = axis(2, 16);
  final ys = axis(4, 32);
  final contours = <_Contour>[];
  var start = 0;
  for (final end in ends) {
    contours.add((
      points: [
        for (var k = start; k <= end; k++)
          (x: xs[k].toDouble(), y: ys[k].toDouble()),
      ],
      onCurve: [for (var k = start; k <= end; k++) flags[k] & 1 != 0],
    ));
    start = end + 1;
  }
  return contours;
}

/// A polygon through a contour, its quadratic curves in eight steps each.
List<_Point> _flatten(_Contour contour) {
  var points = contour.points;
  var onCurve = contour.onCurve;
  final n = points.length;
  if (!onCurve.contains(true)) {
    points = [
      for (var i = 0; i < n; i++)
        (
          x: (points[i].x + points[(i + 1) % n].x) / 2,
          y: (points[i].y + points[(i + 1) % n].y) / 2,
        ),
    ];
    onCurve = List.filled(n, true);
  }
  final first = onCurve.indexOf(true);
  final polygon = <_Point>[points[first]];
  var current = points[first];
  _Point? control;
  void curve(_Point a, _Point c, _Point b) {
    for (var step = 1; step <= 8; step++) {
      final t = step / 8;
      final u = 1 - t;
      polygon.add((
        x: u * u * a.x + 2 * u * t * c.x + t * t * b.x,
        y: u * u * a.y + 2 * u * t * c.y + t * t * b.y,
      ));
    }
  }

  for (var i = 1; i <= n; i++) {
    final point = points[(first + i) % n];
    if (onCurve[(first + i) % n]) {
      if (control == null) {
        polygon.add(point);
      } else {
        curve(current, control, point);
        control = null;
      }
      current = point;
    } else {
      if (control != null) {
        final mid = (
          x: (control.x + point.x) / 2,
          y: (control.y + point.y) / 2,
        );
        curve(current, control, mid);
        current = mid;
      }
      control = point;
    }
  }
  return polygon..removeLast();
}

/// Signed area; positive is counter-clockwise with y up.
double _area(List<_Point> polygon) {
  var sum = 0.0;
  for (var i = 0; i < polygon.length; i++) {
    final a = polygon[i];
    final b = polygon[(i + 1) % polygon.length];
    sum += a.x * b.y - b.x * a.y;
  }
  return sum / 2;
}

/// Whether most of [polygon]'s points are inside [other] (non-zero).
bool _mostlyInside(List<_Point> polygon, List<_Point> other) {
  var inside = 0;
  for (final p in polygon) {
    var winding = 0;
    for (var i = 0; i < other.length; i++) {
      final a = other[i];
      final b = other[(i + 1) % other.length];
      final left = (b.x - a.x) * (p.y - a.y) - (p.x - a.x) * (b.y - a.y);
      if (a.y <= p.y && b.y > p.y && left > 0) winding++;
      if (b.y <= p.y && a.y > p.y && left < 0) winding--;
    }
    if (winding != 0) inside++;
  }
  return inside * 2 > polygon.length;
}
