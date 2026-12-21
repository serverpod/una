<h1 align="center">Interfaces that feel at home, on every screen.</h1>

<p align="center">
  Over a hundred beautifully crafted components that adapt seamlessly across desktop, mobile, and web.<br>
  Liquid Glass on Apple platforms. Includes skills for agentic engineering.
</p>

<p align="center">
  <a href="https://pub.dev/packages/una"><img src="https://img.shields.io/pub/v/una.svg" alt="pub package"></a>
  <a href="https://github.com/serverpod/una/actions/workflows/flutter-test.yaml"><img src="https://github.com/serverpod/una/actions/workflows/flutter-test.yaml/badge.svg" alt="Flutter test"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT licence"></a>
</p>

<p align="center">
  <a href="https://una.serverpod.dev/"><b>Component library</b></a> ·
  <a href="#live-demos">Live demos</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="#theming">Theming</a> ·
  <a href="#skills-for-coding-agents">Agent skills</a>
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/serverpod/una/main/doc/images/components-dark.webp">
  <img src="https://raw.githubusercontent.com/serverpod/una/main/doc/images/components-light.webp" alt="A wall of una components, among them a chart, a sign-up form, a calendar, a chat, a settings list, a command palette, toasts and a one-time code field">
</picture>

`una` is a design system for Flutter. One `UnaThemeData` themes every widget, the same code lays itself out for a desktop window and for a phone, and the bars, sheets and controls become Liquid Glass on iOS and macOS. It does not depend on Material.

```bash
flutter pub add una
dart run skills@ get una
```

## Live demos

Four apps that showcase what you can build with `una`. The apps adapt seamlessly to any device, so try them on different-sized windows.

<table>
  <tr>
    <td width="50%" valign="top">
      <a href="https://social.unakit.dev/"><img src="https://raw.githubusercontent.com/serverpod/una/main/doc/images/app-social.webp" alt="Una Social in a desktop window and on a phone"></a>
      <p><b>Una Social</b><br>A feed, stories, groups, a marketplace and a messenger.<br><a href="https://social.unakit.dev/">Open the app</a> · <a href="https://github.com/serverpod/una_social">Source</a></p>
    </td>
    <td width="50%" valign="top">
      <a href="https://cowork.unakit.dev/"><img src="https://raw.githubusercontent.com/serverpod/una/main/doc/images/app-cowork.webp" alt="Una Cowork in a desktop window and on a phone"></a>
      <p><b>Una Cowork</b><br>Team boards with cards you drag, an inbox and templates.<br><a href="https://cowork.unakit.dev/">Open the app</a> · <a href="https://github.com/serverpod/una_cowork">Source</a></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="https://banking.unakit.dev/"><img src="https://raw.githubusercontent.com/serverpod/una/main/doc/images/app-banking.webp" alt="Una Banking in a desktop window and on a phone"></a>
      <p><b>Una Banking</b><br>Accounts, cards, payments, savings and analytics.<br><a href="https://banking.unakit.dev/">Open the app</a> · <a href="https://github.com/serverpod/una_banking">Source</a></p>
    </td>
    <td width="50%" valign="top">
      <a href="https://dating.unakit.dev/"><img src="https://raw.githubusercontent.com/serverpod/una/main/doc/images/app-dating.webp" alt="Una Dating in a desktop window and on a phone"></a>
      <p><b>Una Dating</b><br>Profiles to swipe, matches and chat.<br><a href="https://dating.unakit.dev/">Open the app</a> · <a href="https://github.com/serverpod/una_dating">Source</a></p>
    </td>
  </tr>
</table>

## Liquid Glass on Apple platforms

![Five phone screens from the iOS Simulator, with a glass tab bar over a photograph, a glass sheet over a blurred feed, a glass segmented control, switch and slider, and glass bar buttons](https://raw.githubusercontent.com/serverpod/una/main/doc/images/liquid-glass.webp)

On iOS and macOS, natively and in a browser, the bars, sheets, menus and lens controls (switch, slider, segmented control, tab bar) are drawn with [`liquid_glass_widgets`](https://pub.dev/packages/liquid_glass_widgets). Nothing in your code changes. On every other platform the same surfaces are `una`'s own frosted glass. The screens above are captures from the iOS Simulator.

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Loads the shaders, so the first glass is not a frame late.
  await LiquidGlass.initialize();
  runApp(const MyApp());
}
```

`UnaThemeData(liquidGlass: const LiquidGlassTheme(mode: LiquidGlassMode.never))` keeps the frosted look everywhere, and `LiquidGlassMode.always` shows the glass on any platform.

## One theme, two form factors

![One screen of Una Banking in a desktop window and on a phone, built from the same widgets, with the phone's larger controls and a floating tab bar](https://raw.githubusercontent.com/serverpod/una/main/doc/images/form-factors.webp)

Every style has desktop metrics and phone metrics, and `UnaApp` picks one from the window's width. A `UnaButton` is 36 points tall on a desktop and 44 on a phone, with no `if (isMobile)` in your code. Where a screen is *arranged* differently on a phone, branch on the theme, not on the window.

```dart
FormFactorBuilder(
  mobile: (context) => const ConversationList(),
  desktop: (context) => const Row(
    children: [ConversationList(), Expanded(child: Conversation())],
  ),
)
```

Spacing comes from the theme too. Name the relationship between two things and the theme picks the number.

```dart
UnaPageContainer(
  scrollable: true,
  child: UnaColumn(
    gap: GapSize.lg, // 16 on a desktop, 12 on a phone
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('Jobs'),
      UnaRow(gap: GapSize.md, children: stats),
      const Gap.xl(),
      results,
    ],
  ),
)
```

## Theming

![The same card in the fluid, crisp, pebble and sharp styles, light above and dark below, each on a different colour scheme](https://raw.githubusercontent.com/serverpod/una/main/doc/images/themes.webp)

`UnaThemeData()` is the default look, the `fluid` style on the Slate colour scheme. A theme is a style, a colour scheme and a text theme, and each can be replaced on its own.

```dart
UnaThemeData(
  style: StyleTokens.crisp,
  colorScheme: const IrisColorScheme.light().copyWith(
    primary: const Color(0xFF6D28D9),
  ),
  radius: const BorderRadius.all(Radius.circular(6)),
)
```

- **Four styles.** `fluid` is the default, with glass, springs and soft radii. `crisp` is compact and neutral, `pebble` is round and roomy, and `sharp` is square and dense.
- **Seven colour schemes**, each light and dark on one ladder of lightness, so none is louder than another. `UnaColorScheme.fromSeed` makes one from any colour.
- **Every token is yours.** A style is a set of measured tokens (control heights, radii, shadows, type roles, glass, spacing, motion), changed with `StyleTokens.fluid.copyWith(...)`; each component also has its own theme on `UnaThemeData`.
- **Motion on springs.** Durations and springs live on the style, an interrupted animation keeps its velocity, and reduced motion is honoured everywhere.

The [theme editor](https://una.serverpod.dev/) restyles the whole component library while you pick a look, a colour and a font, then hands you the `UnaThemeData` as code.

[![The component library at una.serverpod.dev with the theme editor docked beside it](https://raw.githubusercontent.com/serverpod/una/main/doc/images/theme-editor.webp)](https://una.serverpod.dev/)

## Quick start

```bash
flutter pub add una
dart run skills@ get una
```

```dart
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaApp(
      theme: UnaThemeData(),
      darkTheme: UnaThemeData(brightness: Brightness.dark),
      themeMode: UnaThemeMode.system,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: UnaCard(
        style: const UnaCardTheme(width: 320),
        title: const Text('Create project'),
        description: const Text('Deploy your new project in one click.'),
        footer: UnaButton(
          onPressed: () {},
          child: const Text('Deploy'),
        ),
        child: const UnaTextField(placeholder: Text('Name of your project')),
      ),
    );
  }
}
```

The [component library](https://una.serverpod.dev/) is the full reference, with a page per component and guides on theming, layout, form factors, motion, forms and overlays.

## Skills for coding agents

[`skills/una-overview/`](skills/una-overview) is an [Agent Skill](https://agentskills.io) that holds `una`'s API as an agent reads it, with a page per component and its examples, and guides on app structure, theming, layout, forms, overlays and the mistakes to avoid. Add it to your project with `dart run skills@ get una` after adding the package, and the agent writes `una` the way the documentation does. The component pages are generated from the same source as the component library, so the two do not drift.

## Good to know

- **Names.** Every component and theme type carries the `Una` prefix, as in `UnaButton`, `UnaCard`, `UnaTheme` and `UnaThemeData`, and so does everything named after one (`UnaButtonVariant`, `UnaButtonTheme`, `showUnaDialog`). Utilities and tokens such as `Gap`, `Pressable`, `Motion` and `StyleTokens` have none. No component shares its name with a Material widget, so a file can import both libraries. `InputDecorator`, `TimeOfDay`, `DateTimeRange` and `DayPeriod` do share Material's names, and there you hide one side.
- **Icons.** The [Phosphor](https://phosphoricons.com) icons are bundled in six weights and drawn with `const PhosphorIcon(PhosphorIconsRegular.house)`. A release build keeps only the glyphs your app uses.
- **Fonts.** `una` bundles no text fonts, so text is set in the platform's font until you choose one. Use `UnaThemeData(textTheme: UnaTextTheme.fromGoogleFont(GoogleFonts.inter))` with [`google_fonts`](https://pub.dev/packages/google_fonts), or `UnaTextTheme(family: 'Inter')` with your own files. The default look was designed around [Geist](https://vercel.com/font).
- **Material and Cupertino.** Opt in with `package:una/material.dart` and wrap the app in a `UnaMaterial`, as in `UnaApp(builder: (context, child) => UnaMaterial(child: child!), ...)`. It derives a Material theme from the `una` theme.
- **Accessibility.** Reviewed against the WAI-ARIA patterns and WCAG 2.2 AA. A control is one named node, a composite is one Tab stop walked with the arrow keys, and what changes out of focus is announced.
- **Localised** in 82 locales.
- **Platforms.** Android, iOS, macOS, Windows, Linux and the web, including WebAssembly. Requires Flutter 3.47.3 or later (Dart 3.13).
- **Markdown.** `UnaMarkdown`, for an assistant's replies, is in a package of its own, [`una_markdown`](https://github.com/serverpod/una/tree/main/packages/una_markdown), as its parser needs Flutter 3.50.
- **Versioning.** `una` is at 0.x, so the API can still change between minor versions, with no deprecation shims. Every change is in the [changelog](CHANGELOG.md).

## Contributing

Contributions are welcome, and [CONTRIBUTING.md](CONTRIBUTING.md) says how. To report a security problem, see [SECURITY.md](SECURITY.md).

## Credits

`una` is made by [Serverpod](https://serverpod.dev). It is a fork of [shad](https://pub.dev/packages/shad), which began as [flutter-shadcn-ui](https://github.com/nank1ro/flutter-shadcn-ui) by [Alexandru Mariuti](https://github.com/nank1ro), a Flutter port of [shadcn/ui](https://ui.shadcn.com). Its icons are [Phosphor Icons](https://phosphoricons.com), bundled under the MIT License, and its Liquid Glass is drawn by [`liquid_glass_widgets`](https://pub.dev/packages/liquid_glass_widgets).

## Licence

[MIT](LICENSE)
