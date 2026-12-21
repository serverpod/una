# Installation and app setup

Add `una` to your project:

```bash
flutter pub add una
```

Then add its skills, so a coding agent writes `una` the way the
documentation does:

```bash
dart run skills@ get una
```

Everything ships through one import: components, theme, motion and the
Phosphor icons. Nothing else is needed, and a una app imports neither
Material nor Cupertino.

```dart
import 'package:una/una.dart';
import 'package:flutter/widgets.dart';
```

una needs Flutter 3.47 or later (Dart 3.13).

The one exception is Markdown. `UnaMarkdown` and `UnaMarkdownSelectionArea`
are in a package of their own, `una_markdown`, because the parser under
them needs Flutter 3.50 (see
[components/markdown.md](../components/markdown.md)). Add it only for an
app that renders Markdown:

```bash
flutter pub add una_markdown
```

```dart
import 'package:una_markdown/una_markdown.dart';
```

Its theme, `UnaMarkdownTheme` (`UnaThemeData.markdownTheme`), and its
strings are una's.

## UnaApp

`UnaApp` takes the place of `MaterialApp`. It installs the theme, the
localizations, the navigator with `UnaPageRoute` transitions, the
scroll behaviour, the toaster and the overlay layer the floating
components use. With no theme it uses the Slate colour scheme and the
`fluid` style, and lays itself out for a desktop or a phone from the
window width (see [form-factors.md](form-factors.md)).

```dart
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaApp(
      title: 'My app',
      theme: UnaThemeData(),
      darkTheme: UnaThemeData(brightness: Brightness.dark),
      themeMode: UnaThemeMode.system,
      home: const HomePage(),
    );
  }
}
```

- `themeMode` is una's own `UnaThemeMode` (`system`, `light`, `dark`).
  A switch between themes is one rebuild and a short cross-fade.
- An app on the `Router` API uses `UnaApp.router(routerConfig: ...)`.
- `UnaApp.custom` puts una inside a `MaterialApp` or `CupertinoApp`
  of your own (see [theming.md](theming.md)).
- The package's strings (Cancel, Back, the date picker's labels...) are
  localised into 82 languages by `GlobalUnaLocalizations`, which
  `UnaApp` adds. Pass `locale` / `supportedLocales` as usual; read a
  string with `UnaLocalizations.of(context)`.

## A first screen

A screen is a `UnaScaffold` with a `UnaAppBar`. Its content goes in a
`UnaPageContainer`, which supplies the page margins and the maximum width,
and its rhythm comes from the gap scale:

```dart
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaScaffold(
      appBar: const UnaAppBar(title: Text('Home')),
      body: UnaPageContainer(
        scrollable: true,
        child: UnaColumn(
          gap: GapSize.lg,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const UnaCard(
              title: Text('Welcome'),
              description: Text('Everything here follows the theme.'),
            ),
            UnaButton(
              leading: const PhosphorIcon(PhosphorIconsRegular.plus),
              onPressed: () {},
              child: const Text('New post'),
            ),
          ],
        ),
      ),
    );
  }
}
```

The bars are laid over the body, and the body's `MediaQuery` padding
includes their heights, so a `UnaPageContainer`, a `ListView` or a `SafeArea`
clears them without being told. An app with several top-level
destinations uses `UnaNavigationScaffold` instead; see
[app-structure.md](app-structure.md).

## Next

- [theming.md](theming.md) and [styles.md](styles.md): colours, styles,
  component overrides.
- [layout.md](layout.md): the gap scale, rows, columns and padding.
- [icons.md](icons.md): the Phosphor classes and `PhosphorIcon`.
- Each page under `components/` pairs a description with the example
  source that ships in the example app.
