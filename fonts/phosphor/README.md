# Phosphor icon fonts

The six weights of [Phosphor Icons](https://phosphoricons.com), from the
[`phosphor_flutter`](https://pub.dev/packages/phosphor_flutter) package,
version 2.1.0 (`lib/fonts/`), with their contours reoriented (below).

| File | Font family | Dart class |
| --- | --- | --- |
| `Phosphor.ttf` | `PhosphorRegular` | `PhosphorIconsRegular` |
| `Phosphor-Bold.ttf` | `PhosphorBold` | `PhosphorIconsBold` |
| `Phosphor-Fill.ttf` | `PhosphorFill` | `PhosphorIconsFill` |
| `Phosphor-Light.ttf` | `PhosphorLight` | `PhosphorIconsLight` |
| `Phosphor-Thin.ttf` | `PhosphorThin` | `PhosphorIconsThin` |
| `Phosphor-Duotone.ttf` | `PhosphorDuotone` | `PhosphorIconsDuotone` |

The Dart constants in `lib/src/icons/` are generated from the same package's
code points, with Phosphor's own names (`pictureInPicture`, where
`phosphor_flutter` has `pictureInpicture`). Before reorienting, the files
matched Phosphor's latest release, 2.1 (`@phosphor-icons/web` 2.1.2), byte for
byte: 1,512 icons a weight. Phosphor's web build also lists 18 retired v1
names (`activity` for `pulse`, `folder-notch` for `folder`, …) that point at
the same glyphs; they are left out.

## Contour directions

Phosphor's fonts (and the SVGs they are made from) wind the contours of many
glyphs both ways: in `arrows-counter-clockwise` one arrow runs clockwise and
the other counter-clockwise, though neither is a hole. A non-zero fill does
not care, but macOS font smoothing emboldens a glyph by pushing every contour
out along its direction, so there a contour wound against the rest came out
thinner (0.78 of its line for that top arrow, 1.22 for the bottom one).
`scripts/orient_phosphor_contours.py` winds every outer contour clockwise and
every hole counter-clockwise, as TrueType asks, changing only the order of
each contour's points, and checks that every glyph fills the same as before.
`test/src/icons/phosphor_contours_test.dart` fails on a font that has not been
through it.

Phosphor Icons are distributed under the MIT License, reproduced in
[`LICENSE`](LICENSE) next to this file and in the package's root `LICENSE`,
which is what Flutter bundles into an app's licence page.

To update: replace the six files and `LICENSE` from a newer release,
run `python3 scripts/orient_phosphor_contours.py fonts/phosphor/*.ttf`
(`pip install fonttools numpy`) unless the release has fixed its contours,
regenerate `lib/src/icons/phosphor_icons_*.dart` from its code points, and
update the version named here, in the comment in `pubspec.yaml` and in the
Phosphor section of the root `LICENSE` if it changed.
