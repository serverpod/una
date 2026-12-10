"""Gives the contours of the Phosphor icon fonts the directions TrueType asks for.

Phosphor's fonts wind the contours of many glyphs both ways: in
`arrows-counter-clockwise` one arrow runs clockwise and the other
counter-clockwise, though neither is a hole. A non-zero fill does not care,
but macOS font smoothing emboldens a glyph by pushing every contour out along
its direction, so a contour wound against the rest is pushed in: on a Mac
those arrows come out at 0.78 and 1.22 times their line.

This puts every outer contour clockwise and every hole counter-clockwise, by
how deeply each contour is nested in the others, and changes nothing but the
order of each contour's points: no point moves, and no other table changes
but `head`'s checksum. It then checks, glyph by glyph, that the filled shape
(non-zero) is the same as before on a grid of sample points, and leaves a
file unwritten if one is not.

    pip install fonttools numpy
    python3 scripts/orient_phosphor_contours.py fonts/phosphor/*.ttf

Rewrites the files in place (some ten minutes for the six). Running it again
changes nothing.
"""

import sys

import numpy as np
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import GlyphCoordinates

# Points sampled along each quadratic segment when flattening a contour.
_STEPS = 8
# Sample points a side when comparing a glyph's fill before and after.
_GRID = 96


def _contours(glyph):
    """Yields (start, end) point indices of each contour, end inclusive."""
    start = 0
    for end in glyph.endPtsOfContours:
        yield start, end
        start = end + 1


def _flatten(points, on_curve):
    """A polygon through a TrueType contour (quadratic B-spline) and its curves."""
    n = len(points)
    if not any(on_curve):
        # All off-curve: the curve passes through the midpoints.
        points = [
            ((points[i][0] + points[(i + 1) % n][0]) / 2,
             (points[i][1] + points[(i + 1) % n][1]) / 2)
            for i in range(n)
        ]
        on_curve = [True] * n
    first = on_curve.index(True)
    points = points[first:] + points[:first]
    on_curve = on_curve[first:] + on_curve[:first]

    polygon = [points[0]]
    current = points[0]
    control = None

    def curve(p0, c, p1):
        for step in range(1, _STEPS + 1):
            t = step / _STEPS
            a, b, d = (1 - t) ** 2, 2 * (1 - t) * t, t * t
            polygon.append((a * p0[0] + b * c[0] + d * p1[0],
                            a * p0[1] + b * c[1] + d * p1[1]))

    for i in range(1, n + 1):
        p, on = points[i % n], on_curve[i % n]
        if on:
            if control is None:
                polygon.append(p)
            else:
                curve(current, control, p)
                control = None
            current = p
        else:
            if control is not None:
                mid = ((control[0] + p[0]) / 2, (control[1] + p[1]) / 2)
                curve(current, control, mid)
                current = mid
            control = p
    return np.array(polygon[:-1], dtype=float)


def _area(polygon):
    """Signed area, positive for counter-clockwise (font units, y up)."""
    x, y = polygon[:, 0], polygon[:, 1]
    return (np.dot(x, np.roll(y, -1)) - np.dot(np.roll(x, -1), y)) / 2


def _winding(polygons, px, py):
    """The winding number of every point (px, py) around all the polygons."""
    total = np.zeros(px.shape, dtype=int)
    for polygon in polygons:
        x1, y1 = polygon[:, 0][:, None], polygon[:, 1][:, None]
        x2 = np.roll(polygon[:, 0], -1)[:, None]
        y2 = np.roll(polygon[:, 1], -1)[:, None]
        left = (x2 - x1) * (py[None, :] - y1) - (px[None, :] - x1) * (y2 - y1)
        up = (y1 <= py[None, :]) & (y2 > py[None, :]) & (left > 0)
        down = (y2 <= py[None, :]) & (y1 > py[None, :]) & (left < 0)
        total += up.sum(axis=0) - down.sum(axis=0)
    return total


def _depths(polygons):
    """How many other contours each contour lies inside (by most of its points)."""
    depths = []
    for i, polygon in enumerate(polygons):
        depth = 0
        for j, other in enumerate(polygons):
            if i == j:
                continue
            inside = _winding([other], polygon[:, 0], polygon[:, 1]) != 0
            if inside.mean() > 0.5:
                depth += 1
        depths.append(depth)
    return depths


def _polygons(glyph):
    return [
        _flatten([tuple(p) for p in glyph.coordinates[s:e + 1]],
                 [bool(glyph.flags[k] & 1) for k in range(s, e + 1)])
        for s, e in _contours(glyph)
    ]


def orient(path):
    font = TTFont(path, recalcBBoxes=False, recalcTimestamp=False)
    glyf = font['glyf']
    changed = 0
    for name in font.getGlyphOrder():
        glyph = glyf[name]
        if glyph.numberOfContours <= 0:
            continue
        glyph.expand(glyf)
        before = _polygons(glyph)
        coordinates, flags = list(glyph.coordinates), list(glyph.flags)
        reversed_any = False
        for (start, end), polygon, depth in zip(
                _contours(glyph), before, _depths(before)):
            area = _area(polygon)
            if abs(area) < 1:
                continue  # A placeholder with no inside has no direction.
            if (area < 0) != (depth % 2 == 0):
                # Same first point, the rest in reverse order.
                order = [start] + list(range(end, start, -1))
                coordinates[start:end + 1] = [coordinates[k] for k in order]
                flags[start:end + 1] = [flags[k] for k in order]
                reversed_any = True
        if not reversed_any:
            continue
        glyph.coordinates = GlyphCoordinates(coordinates)
        glyph.flags = bytearray(flags)
        after = _polygons(glyph)

        points = np.concatenate(before)
        (x0, y0), (x1, y1) = points.min(axis=0), points.max(axis=0)
        gx, gy = np.meshgrid(np.linspace(x0, x1, _GRID), np.linspace(y0, y1, _GRID))
        px, py = gx.ravel() + 0.37, gy.ravel() + 0.29  # off the lattice of points
        if not np.array_equal(_winding(before, px, py) != 0,
                              _winding(after, px, py) != 0):
            sys.exit(f'{path}: {name} would fill differently; file not written')
        changed += 1
    font.save(path)
    print(f'{path}: reoriented contours in {changed} glyphs')


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    for font_path in sys.argv[1:]:
        orient(font_path)
