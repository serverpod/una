---
name: una-overview
description: How to build Flutter apps with una, a Material-free design system (a fork of shad, the Flutter port of shadcn/ui) whose widgets follow one UnaThemeData (four styles, seven colour schemes), a desktop and a phone form factor, and Liquid Glass on Apple platforms. Use when writing, reviewing or debugging Flutter code that imports package:una, or that uses UnaApp, UnaScaffold, UnaAppBar, UnaNavigationScaffold, UnaButton, UnaCard, UnaTextField, UnaSelect, UnaPopover, UnaSheet, UnaToaster, UnaListTile, UnaBoard, UnaChatList, PhosphorIcon or other una widgets; when theming a una app or making its screens look finished; or when looking up a una component's API and examples.
---

# una: a design system for Flutter

`una` is a complete design system as plain Flutter widgets, themed by
one `UnaThemeData`. It began as a fork of `shad` (the Flutter port of
shadcn/ui), so many components and three of its four styles come from
shadcn, but it has its own default look, app-structure widgets (scaffolds,
bars, navigation, sheets, pickers, lists) and a theme that knows whether
it is on a desktop or a phone. Docs: <https://una.serverpod.dev/>;
source: <https://github.com/serverpod/una>.

- **No Material, no Cupertino.** One import, `package:una/una.dart`,
  next to `package:flutter/widgets.dart`. Material widgets can be mixed in
  through `package:una/material.dart` ([theming.md](guides/theming.md)).
- **Four styles**: `StyleTokens.fluid` (the default: soft glass, lively
  motion), and `crisp`, `pebble` and `sharp`, made from shadcn's styles
  ([styles.md](guides/styles.md)). **Seven colour schemes** in light and
  dark: `ColorSchemes.slate` (the default), `ocean`, `graphite`, `forest`,
  `iris`, `ember`, `rose`, and chart palettes (`UnaChartPalette.green` by
  default; `multicolor`, `slate` and one per hue)
  ([theming.md](guides/theming.md)).
- **Liquid Glass on iOS and macOS**, by itself: bars, sheets, menus and
  some controls switch material; app code does not change
  ([liquid-glass.md](guides/liquid-glass.md)).
- **Two form factors**: below the `md` breakpoint (768) the same widgets
  get phone metrics (44-point controls, 15-point body text, 16-point
  margins) and present themselves as a phone expects (bottom sheets,
  bottom bars). See [form-factors.md](guides/form-factors.md).
- **Phosphor icons are bundled**: `PhosphorIconsRegular`, `Fill`, `Bold`,
  `Light`, `Thin`, `Duotone` ([icons.md](guides/icons.md)).

## A complete app

```dart
import 'package:una/una.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return UnaApp(
      theme: UnaThemeData(), // StyleTokens.fluid on SlateColorScheme
      darkTheme: UnaThemeData(brightness: Brightness.dark),
      themeMode: UnaThemeMode.system,
      home: const CounterPage(),
    );
  }
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaScaffold(
      appBar: const UnaAppBar(title: Text('Counter')),
      body: UnaPageContainer(
        child: UnaColumn(
          gap: GapSize.lg,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('You have pressed the button', style: theme.textTheme.muted),
            Text('$_count', style: theme.textTheme.h1),
            UnaButton(
              leading: const PhosphorIcon(PhosphorIconsRegular.plus),
              onPressed: () {
                setState(() => _count++);
                UnaToaster.of(context).show(
                  UnaToast(title: Text('Now $_count')),
                );
              },
              child: const Text('Add one'),
            ),
          ],
        ),
      ),
    );
  }
}
```

`UnaApp` installs the theme, localizations, the navigator
(`UnaPageRoute` transitions), the toaster and the overlay layer. A
screen is a `UnaScaffold` with a `UnaAppBar`; its content is a
`UnaPageContainer` (page margins, maximum width) laid out with the gap
scale. An app with several sections uses `UnaNavigationScaffold`
([app-structure.md](guides/app-structure.md)).

**To make it look like the example and demo apps, read
[recipes.md](guides/recipes.md)** (finished screens: a shell, page
headers, content cards, settings, two arrangements, empty states) **and
check the result against [mistakes.md](guides/mistakes.md).**

## Rules to follow when writing una code

**Names**

- Every component and everything named after it has a `Una` prefix: the
  widget, its parts, theme, controller, variants and data classes
  (`UnaButton`, `UnaButtonVariant`, `UnaButtonTheme`, `UnaCard`,
  `UnaPopoverController`, `UnaSheetDetent`, `UnaSelectOption`, `UnaTab`),
  the theme types (`UnaTheme`, `UnaThemeData`, `UnaThemeMode`,
  `UnaColorScheme`, `UnaTextTheme`) and the show functions
  (`showUnaDialog`, `showUnaSheet`, `showUnaPopover`, `showUnaMenu`,
  `showUnaActionSheet`). Utilities, tokens and primitives have none:
  `Gap`, `GapSize`, `Pressable`, `FocusRing`, `Motion`, `Haptics`,
  `StyleTokens`, `Radii`, `Spacing`, `FormFactor`, `FormFactorBuilder`,
  `Portal`, `Backdrop`, `ShadowDecoration`, `LiquidGlass`,
  `LiquidGlassTheme`, `PhosphorIcon`, the named colour schemes
  (`SlateColorScheme`, `ColorSchemes`). So una's names do not clash with
  Flutter's widgets layer or with Material's widgets (`UnaCard` and
  Material's `Card` live side by side without a `hide`); only
  `InputDecorator` and three value types (`TimeOfDay`, `DateTimeRange`,
  `DayPeriod`) share a name with Material's.
- After the prefix, Flutter's vocabulary where it exists:
  `UnaTextField`/`UnaTextFormField` (not Input), `UnaDivider` (not
  Separator), `UnaProgressBar`, `UnaOtpField`. Components with no Flutter
  counterpart keep shadcn's name: `UnaSelect`, `UnaSheet`, `UnaPopover`,
  `UnaTextarea`, `UnaCommand`.
- None of these exist: una's names without the prefix (`Button`, `Card`,
  `ThemeData`, `Theme.of`, `showSheet`; Flutter's own `showDialog` is not
  una's `showUnaDialog`), `Shad*`, `ShadApp`, `LucideIcons`, `Sonner`,
  `UnaButton.raw` (no component has a `.raw`; `Gap.raw` is an off-scale
  gap), `UnaButtonSize.icon`, `TooltipController`,
  `HoverStrategies`, `EntranceEffect`, `flutter_animate` effects; the
  styles `StyleTokens.una`/`nova`/`maia`/`lyra` (now `fluid`/`crisp`/
  `pebble`/`sharp`) and `vega`/`mira`/`luma`/`sera`/`rhea`; the schemes
  `TealColorScheme`, `NeutralColorScheme`, `ZincColorScheme`,
  `StoneColorScheme`, `BlueColorScheme`; `AccentScheme` and
  `applyAccentScheme` (use `applyAccent(Color)` and `copyWith`).

**Values and callbacks**

- Value controls are controlled: `value` + `onChanged`; a control that can
  hold its own state takes `initialValue` instead, never both. A
  `controller` exists only for more than the value (open/close, scroll,
  text editing). See [forms.md](guides/forms.md).
- Open state is `open`, `initiallyOpen`, `onOpenChanged`; controllers have
  `isOpen`, `open()`, `close()`, `toggle()`, `setOpen(bool)`. One
  `UnaPopoverController` drives popovers, menus, tooltips and selects.
- `onPressed` on buttons and button-like controls; `onTap` on rows, cards
  and text fields; `onSelected` for picking from a list; `onChanged` for a
  value.
- Slots: `leading`/`trailing`; `title` + `subtitle` on tiles; `title` +
  `description` on surfaces (card, dialog, sheet, toast, alert); `label` +
  `description` on controls; `child` for the one content widget. Icons
  are widgets, never `IconData` parameters.
- `enabled` (not `disabled`), `semanticLabel`, `borderRadius` for a
  `BorderRadius`, `mouseCursor`. Components take no `textDirection`
  (only `UnaRow`/`UnaColumn`, mirroring `Flex`): wrap in a
  `Directionality` and write `start`/`end`.
- The unnamed constructor takes `variant:`; named constructors are
  shortcuts (`UnaButton.outline`, `UnaBadge.secondary`, `UnaDialog.alert`).
- A button's look is one `style:` object (`UnaButtonTheme`, `UnaToggleTheme`
  for `UnaToggle`), merged over its variant's theme, not colour or size
  parameters ([building-blocks.md](guides/building-blocks.md)). `UnaCard`,
  `UnaDialog` and `UnaSheet` likewise:
  `UnaCard(style: UnaCardTheme(padding: ...))`.
- **Buttons in a `UnaAppBar` or `UnaSliverAppBar` name no variant**:
  `UnaIconButton(icon: ..., semanticLabel: ..., onPressed: ...)`. The bar
  picks ghost on its surface, an outline disc over a photo and plain icons
  on Liquid Glass. Elsewhere (cards, toolbars, content) name it:
  `UnaIconButton.ghost`, `UnaButton.outline`.

**Look and size come from the theme**

- Never hard-code a control height, text size, page margin or the gap
  between components. Space between components is a `GapSize` (`xs`,
  `sm`, `md`, `lg`, `xl`): `UnaColumn(gap: GapSize.lg)`,
  `const Gap.md()`. Text is a `theme.textTheme` role, copied for a weight
  or colour (`theme.textTheme.p.copyWith(fontWeight: FontWeight.w600)`),
  never a bare `TextStyle(fontWeight:)`. Radii are `theme.radii`.
- `UnaPadding` takes spacing steps, not pixels, and has only `.all`,
  `.symmetric`, `.only` and `.directional`
  ([layout.md](guides/layout.md)).
- Never read the window width to pick a size. Branch on
  `UnaTheme.of(context).formFactor` (or `FormFactorBuilder`) only where the
  layout *rearranges*; a `LayoutBuilder` decides how many desktop columns
  fit. Never branch on the platform (`Platform.isIOS`, `kIsWeb`).
- Pages go in a `UnaPageContainer` (margins, maximum width, the bars'
  insets); a screen never pads itself by a bar's height. Read a gap as a
  number with `theme.layoutTheme.gap(GapSize.md)`.
- Icons: `PhosphorIcon(PhosphorIconsRegular.x)`, with no `size` inside a
  component (the component hands the size down); `PhosphorIconsFill.x` for
  the selected state. An icon-only control needs a `semanticLabel`.
- Panels are `UnaCard`, `UnaListSection`, `UnaSurface` or `UnaGlass`
  ([surfaces.md](guides/surfaces.md)), never a `Container` with a colour
  and a shadow. Outer shadows go through `ShadowDecoration.box`, not
  `BoxDecoration.boxShadow`.
- Colours are scheme tokens, never hex: `foreground` for what matters,
  `mutedForeground` (`textTheme.muted`, `caption`) for what supports it,
  `foregroundSubtle` between the two, `tint` for brand ink drawn on a
  surface (links, selected icons), `primary` only as a fill under
  `primaryForeground`.

**The keyboard** ([keyboard.md](guides/keyboard.md))

- A screen with a text field scrolls: a `UnaScaffold` whose body is a
  `UnaPageContainer(scrollable: true)`, a `ListView` or a
  `CustomScrollView`. The scaffold ends the page at the software keyboard
  and the focused field brings itself into view, label and error included.
  A fixed `Column` of fields overflows or leaves a field behind the keys.
- What stays at the bottom (a composer, Save) is the scaffold's `footer`,
  which rides the keyboard. Sheets, dialogs and popovers keep clear of it
  by themselves.
- Never pad by `MediaQuery.viewInsets`, never call
  `Scrollable.ensureVisible` on focus, never switch off
  `resizeToAvoidBottomInset` to hide an overflow. Outside a scaffold, a
  sheet or a dialog, wrap the screen in a `KeyboardAvoider`.
- Test every screen with a text field with the keyboard up
  (`expectFieldsClearTheKeyboard`, in the guide).

**Motion, haptics, strings**

- Read motion with `Motion.of(context)` (never `theme.motion`); it honours
  reduced motion. No component takes `effects:` or animation durations
  (only the motion primitives do) ([motion.md](guides/motion.md)).
- Fade state colours with `AnimatedFill`, not `AnimatedContainer`.
- Haptics go through `Haptics.selection(context)` /
  `Haptics.impact(context, HapticImpact.medium)`, never `HapticFeedback`.
- The package's strings come from `UnaLocalizations.of(context)`.

**Performance** ([performance.md](guides/performance.md))

- Few backdrop filters: `UnaGlass(frosted: false)` inside scrolling content.
  A feed is a lazy list. Build themes once; no `UnaThemeData(...)` or
  `copyWith` in a hot `build`. Never `GoogleFonts.getFont` or
  `GoogleFonts.asMap`.

## Guides

| Guide | Covers |
| --- | --- |
| [installation.md](guides/installation.md) | Adding the package, `UnaApp`, localizations, a first screen. |
| [recipes.md](guides/recipes.md) | Finished screens in the demo apps' idiom: what a finished screen does, app root, shell, page header, content card, summary strip, settings, two arrangements, empty/loading/error states, a pushed detail page. |
| [mistakes.md](guides/mistakes.md) | Wrong-and-right pairs for what compiles but looks or behaves off: imports and names, spacing and size, colour and type, bars, glass and motion, behaviour. |
| [app-structure.md](guides/app-structure.md) | `UnaScaffold` slots and insets, `UnaAppBar`, buttons in bars, `UnaSliverAppBar` (large, cover pictures), `UnaNavigationScaffold`, `UnaSidebarScaffold`, `UnaListDetailLayout`, routes and back gestures, tabs and segments, insets for floating things. |
| [form-factors.md](guides/form-factors.md) | Desktop and phone metrics, how the form factor is chosen, `FormFactorBuilder`, `withFormFactor`, breakpoints. |
| [layout.md](guides/layout.md) | The gap scale, `UnaRow`/`UnaColumn`, `Gap`, the layout theme, `UnaPageContainer` and page margins, edge-to-edge strips, columns that fit, inside a card (sections, form actions), spacing steps, `UnaPadding`. |
| [theming.md](guides/theming.md) | Which colour token to use, the seven colour schemes, `applyAccent`, `UnaColorScheme.fromSeed`, `copyWith`, component themes, radius, menus, focus rings, Material interop. |
| [styles.md](guides/styles.md) | The four styles, picking one at runtime, custom styles, translucency tokens, spacing, motion and icons. |
| [typography.md](guides/typography.md) | Text roles, weights, fonts, Google Fonts, your own text styles, text case. |
| [icons.md](guides/icons.md) | Phosphor classes, `PhosphorIcon` and optical weight, selected states, duotone, sizing, direction, other icon sets. |
| [surfaces.md](guides/surfaces.md) | Choosing a panel; `UnaCard`, `UnaSurface`, `UnaGlass`, `Backdrop`, `ShadowDecoration`, building your own. |
| [liquid-glass.md](guides/liquid-glass.md) | Liquid Glass on iOS and macOS: what app code does (nothing), `LiquidGlassTheme`, per-component overrides, what switches, sizes, the web's solid bar. |
| [overlays.md](guides/overlays.md) | Popovers, anchors, menus, tooltips, dialogs, sheets and detents, action sheets, toasts, command palette, `Portal`. |
| [lists.md](guides/lists.md) | `UnaListTile`, sections, lazy lists, reordering, swipe actions, pull to refresh, tables. |
| [forms.md](guides/forms.md) | Controlled values, pickers, `UnaForm` and every `*FormField`, text input details. |
| [keyboard.md](guides/keyboard.md) | The software keyboard: what makes room for it, how the focused field is brought into view, footers and composers, sheets and dialogs, `KeyboardAvoider`, dismissing it, the debug warning, a widget test that simulates it. |
| [board-and-chat.md](guides/board-and-chat.md) | `UnaBoard`, `UnaChatList`, `UnaChatBubble`, `UnaStreamingText`. |
| [motion.md](guides/motion.md) | The `Motion` tokens, what already moves, springs and the motion primitives, rules. |
| [building-blocks.md](guides/building-blocks.md) | Restyling buttons, `Pressable`, `FocusRing`, `AnimatedFill`, focus helpers, haptics. |
| [accessibility.md](guides/accessibility.md) | Semantics, keyboard, text scale, right to left, reduced motion, localised strings. |
| [performance.md](guides/performance.md) | The rules that keep an app cheap per frame. |

## Components by job

Each page under `components/` is generated from the example app's docs:
a description, then every example's real source. Regenerate with
`dart run scripts/generate_skills.dart`; do not edit them by hand.

**Screens and navigation**

- [Scaffold](components/scaffold.md): the frame of a screen; also
  `UnaNavigationScaffold` and `DestinationStack`.
- [App Bar](components/app-bar.md), [Sliver App
  Bar](components/sliver-app-bar.md):
  the bar over a page; the one that scrolls and collapses.
- [Navigation Bar](components/navigation-bar.md) (top and bottom; a
  rail down the side is `UnaNavigationScaffold`'s `UnaNavigationLayout.rail`),
  [Navigation Menu](components/navigation-menu.md) (site-style links),
  [Sidebar](components/sidebar.md).
- [Toolbar](components/toolbar.md): actions along the bottom.
  [Floating Action Button](components/floating-action-button.md).
  [Back Button](components/back-button.md) (and `UnaCloseButton`).
- [Page Route](components/page-route.md): `UnaPageRoute`, back
  gestures. [List Detail Layout](components/list-detail-layout.md).
  [Page Container](components/page-container.md): page margins.
- [Tabs](components/tabs.md), [Tab Bar](components/tab-bar.md):
  sections shown one at a time.
- [Breadcrumb](components/breadcrumb.md),
  [Pagination](components/pagination.md),
  [Stepper](components/stepper.md): where you are.
- [Resizable](components/resizable.md) panels,
  [Scroll Area](components/scroll-area.md).

**Actions**

- [Button](components/button.md), [Icon Button](components/icon-button.md),
  [Button Group](components/button-group.md).
- [Toggle](components/toggle.md), [Toggle Group](components/toggle-group.md),
  [Chip](components/chip.md) (filters, choices, tags; `UnaChipGroup`).
- [Pressable](components/pressable.md): a control of your own.
  [Kbd](components/kbd.md): a key cap.

**Text input**

- [Text Field](components/text-field.md), [Textarea](components/textarea.md),
  [Search Field](components/search-field.md),
  [Autocomplete](components/autocomplete.md).
- [Number Field](components/number-field.md),
  [OTP Field](components/otp-field.md), [Tag Field](components/tag-field.md).
- [Card Fields](components/card-fields.md): a payment card's number,
  expiry and security code, formatted as they are typed
  (`UnaCardNumberField`, `UnaCardExpiryField`, `UnaCardCvcField`).
- [Keyboard Toolbar](components/keyboard-toolbar.md),
  [Selection Area](components/selection-area.md).

**Choosing a value**

- [Checkbox](components/checkbox.md), [Switch](components/switch.md),
  [Radio Group](components/radio-group.md),
  [Segmented Control](components/segmented-control.md).
- [Select](components/select.md), [Slider](components/slider.md),
  [Rating](components/rating.md), [Color Picker](components/color-picker.md).
- Dates and times: [Calendar](components/calendar.md),
  [Date Picker](components/date-picker.md),
  [Date Field](components/date-field.md),
  [Time Picker](components/time-picker.md),
  [Time Field](components/time-field.md),
  [Wheel Picker](components/wheel-picker.md).

**Overlays**

- [Popover](components/popover.md), [Dropdown
  Menu](components/dropdown-menu.md),
  [Context Menu](components/context-menu.md), [Menubar](components/menubar.md).
- [Tooltip](components/tooltip.md), [Hover Card](components/hover-card.md).
- [Dialog](components/dialog.md), [Sheet](components/sheet.md),
  [Action Sheet](components/action-sheet.md).
- [Toast](components/toast.md), [Command](components/command.md),
  [Search View](components/search-view.md).

**Lists and data**

- [List Tile](components/list-tile.md), [List
  Section](components/list-section.md),
  [Expansion Tile](components/expansion-tile.md).
- [Reorderable List View](components/reorderable-list-view.md),
  [Swipe Actions](components/swipe-actions.md),
  [Refresh Indicator](components/refresh-indicator.md).
- [Table](components/table.md) (`UnaTable`, the grid),
  [Data Table](components/data-table.md) (sorting, selection, paging,
  remote rows).
- [Board](components/board.md): kanban columns.
  [Timeline](components/timeline.md).
- [Carousel](components/carousel.md),
  [Page Indicator](components/page-indicator.md).

**Conversation**

- [Chat List](components/chat-list.md) (pinning a question, loading
  history, going to any message), [Chat
  Bubble](components/chat-bubble.md),
  [Streaming Text](components/streaming-text.md).
- [Markdown](components/markdown.md): an assistant's reply, streamed,
  selectable and in the app's theme. In the `una_markdown` package, which
  needs Flutter 3.50.

**Surfaces and content**

- [Card](components/card.md), [Surface](components/surface.md),
  [Glass](components/glass.md) (and when to use each).
- [Accordion](components/accordion.md),
  [Collapsible](components/collapsible.md),
  [Divider](components/divider.md).
- [Avatar](components/avatar.md), [Avatar Group](components/avatar-group.md),
  [Badge](components/badge.md) (a static label),
  [Indicator Badge](components/indicator-badge.md) (a count on a corner),
  [Icon Tile](components/icon-tile.md) (and `UnaStatTile`),
  [Reveal Image](components/reveal-image.md) (a picture that develops in
  as it loads).
- [Alert](components/alert.md), [Empty](components/empty.md) (empty,
  loading and error states), [License Page](components/license-page.md).

**Progress and loading**

- [Progress Bar](components/progress-bar.md),
  [Progress Ring](components/progress-ring.md),
  [Spinner](components/spinner.md), [Skeleton](components/skeleton.md).

**Data**

- [Charts](components/charts.md): `UnaLineChart`, `UnaBarChart`,
  `UnaDonutChart`, `UnaSparkline` and `UnaChartLegend`, in the scheme's
  `chart1`…`chart5` (`UnaThemeData(chartPalette:)`).

## Testing una widgets

- Wrap a widget under test in a `UnaApp` (or a `UnaTheme` with a
  `UnaThemeData`). A narrow test window gives the phone form factor; pass
  `formFactor:` to pin one.
- `pumpAndSettle` never returns while a `UnaSpinner` or `UnaSkeleton` is on
  screen, or while `UnaStreamingText` is still streaming: pump fixed frames.
  After a state change, pump the fade (200 ms) or the spring (400 ms)
  before reading a colour or position.
- An overlay's entrance starts a frame or two after it opens and takes
  about 300 ms; pump before tapping inside it.
- `find.byType(Icon)` does not find a `PhosphorIcon`; use
  `find.byIcon(...)` or `find.bySubtype<Icon>()`.
- Haptics are silent in tests unless `Haptics.debugEnabledInTests` is set.

## What the package exports besides its own widgets

- The Phosphor constants and `PhosphorIcon` / `PhosphorDuotoneIcon`: the
  fonts are bundled in una. Do not add `phosphor_flutter` or
  `lucide_icons_flutter`.
- From
  [two_dimensional_scrollables](https://pub.dev/packages/two_dimensional_scrollables):
  the span and cell types `UnaTable` builds on (`TableSpan`, `TableViewCell`,
  `TableVicinity`, ...).
- From [intl](https://pub.dev/packages/intl): `DateFormat` and
  `NumberFormat`, used by the calendar, date pickers and pagination.

Text fonts are not bundled: text uses the platform font until a
`UnaTextTheme` names one ([typography.md](guides/typography.md)).
