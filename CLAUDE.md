# Working notes for `una`

Things that are true about this repo and are expensive to rediscover. Written
for whoever (or whatever) picks the work up next.

## The fork

`una` is a fork of `shad` 1.0.2 (a Flutter port of shadcn/ui). The shadcn
lineage still explains most of the code — tokens are named after Tailwind
classes, three of the four styles are shadcn's — but the package now has its
own default look and its own rules.

- **Naming.** Every component carries the `Una` prefix, and so does
  everything named after it: the widget and its parts (`UnaButton`,
  `UnaAccordionItem`), its theme, controller, variants and data
  (`UnaButtonTheme`, `UnaPopoverController`, `UnaButtonVariant`,
  `UnaSheetDetent`), its form fields (`UnaSelectFormField`) and its show
  function (`showUnaDialog`, `showUnaSheet`). The theme types have it too:
  `UnaTheme`, `UnaThemeData`, `UnaThemeMode`, `UnaColorScheme`,
  `UnaTextTheme`, `UnaThemeVariant`. Utilities, primitives and tokens do
  not: `Gap`, `Pressable`, `Focusable`, `Decorator`, `Motion` and the motion
  primitives, `Haptics`, `PhosphorIcon`, `StyleTokens`, `Radii`,
  `LayoutTheme`, `FormFactorBuilder`, `Portal`, `Backdrop`, `LiquidGlass`,
  the named colour schemes (`SlateColorScheme`) and `DefaultThemeVariant`.
  Fields, files and internal types have no prefix
  (`UnaThemeData.buttonTheme`, `button.dart`, `TabList`, `PickerHost`). A
  new component follows the first rule, and `test/public_api.txt` is the
  whole list. Before adding an unprefixed public name, check it against
  `package:flutter/widgets.dart`. Four names still share Material's
  (`InputDecorator`, `TimeOfDay`, `DateTimeRange`, `DayPeriod`); a file that
  imports both libraries hides one side of those.
- **Flutter's own types where one exists.** Interaction state is
  `WidgetState` and `WidgetStatesController`, not an enum of ours;
  `WidgetStatesController.update` mutates its set in place, so a listener
  that needs to know what changed keeps its own copy of the last value.
- **Flutter vocabulary after the prefix** (`UnaTextField` not Input,
  `UnaDivider` not Separator, `UnaMenuItem`, `UnaToaster`/`UnaToast` not
  Sonner, `UnaScaffold`, `UnaSliverAppBar`, `UnaExpansionTile`,
  `UnaStepper`, …, with Flutter's shapes); components with no Flutter
  counterpart keep shadcn's name (`UnaSelect`, `UnaSheet`, `UnaPopover`,
  `UnaTextarea`, `UnaCommand`).
- **One API vocabulary**, which new code follows:
  - A value control is **controlled**: `value` + `onChanged`. One that can
    sensibly hold its own state also takes `initialValue`, never both; a
    non-null `value` is controlled, null means the widget's own state. A
    `controller` exists only where there is more to do than hold the value
    (open and close, scroll, text editing).
  - Choosing from a set: the unnamed constructor holds one value (`value`,
    `initialValue`, `onChanged`) and `.multiple` a set (`values`,
    `initialValues`, `onValuesChanged`) — `UnaSelect`, `UnaCalendar`,
    `UnaToggleGroup`, `UnaChipGroup`, and their form fields are two classes
    (`UnaSelectFormField`/`UnaSelectMultipleFormField`, and so on). A widget
    with only a list value keeps `onChanged` (`UnaRangeSlider.values`,
    `UnaTagField`). `allowDeselection` says whether the selection may become
    empty, on pickers too (`UnaDatePicker`, `UnaTimePicker`, from their themes).
    **A null callback disables the control** — `UnaButton`, `UnaIconButton`,
    `UnaToggle`, `UnaChip`, `UnaToggleGroup`, `UnaChipGroup`, `UnaRadioGroup`,
    `UnaSelect` (unless it has an `onTap`), `UnaSegmentedControl`, the pickers.
  - Open state is `open`, `initiallyOpen`, `onOpenChanged`; every
    controller has `isOpen`, `open()`, `close()`, `toggle()`,
    `setOpen(bool)`.
  - `onPressed` on buttons and button-like controls (`UnaChip`, `UnaMenuItem`,
    `UnaSwipeAction`); `onTap` on rows, tiles, cards and fields; `onSelected`
    for picking from a list; `onChanged` for values.
  - Slots: `leading`/`trailing`; `icon` only where the icon is the content;
    `title` + `subtitle` on tiles, `title` + `description` on surfaces,
    `label` + `description` on controls; `child` for the one content, and
    `body` for a scaffold's page (`UnaScaffold`, `UnaNavigationScaffold`,
    `UnaSidebarScaffold`).
  - `enabled`, never `disabled`; `semanticLabel`, `mouseCursor`, `onHover`;
    `borderRadius` for a `BorderRadius` (a name ending in `Radius` is a
    number, a `Radius` or a `RadiusToken`; `UnaThemeData.radius` is the token
    and keeps its name). Icons are `Widget`s, with no `*IconData` twin; an
    icon in a component theme is a **const** widget (theme equality),
    drawn through `IconTheme.merge`.
  - The unnamed constructor takes `variant:`; named constructors are
    shortcuts. There is no `.raw`.
  - No `effects:`, `duration:`, `curve:` or `textDirection:` parameters.
    Motion comes from `Motion.of(context)` and direction from
    `Directionality`; a caller who wants something else re-themes or wraps
    the subtree.
- **No deprecation shims.** The fork is pre-1.0; a rename is a changelog
  entry under "Changed from shad", not a `@Deprecated` typedef.
- **The default look** is `StyleTokens.fluid` on `SlateColorScheme`
  (`UnaThemeData`'s fallbacks in `lib/src/theme/data.dart`). `fluid` was
  measured from the designs of the original Demo app. The other styles are
  `crisp`, `pebble` and `sharp`, made from shadcn's Nova, Maia and Lyra
  (the notes quote shadcn's names where they quote its CSS), with
  `reference/ui/` as their source of truth. `StyleTokens.all` lists the
  four; the colour schemes are the seven of `ColorSchemes`.
- **Icons are Phosphor**, vendored and exported from the barrel
  (`PhosphorIconsRegular`, `…Fill`, `…Bold`, `…Light`, `…Thin`,
  `…Duotone`); see "Fonts".

### Form factors

Every `StyleTokens` has a second set of metrics for a phone: `style.mobile`
if it defines one (`fluid` → `fluidMobile`), otherwise derived by
`forFormFactor` (controls ≥ 44, body 15, field 16, page margins 16). The **variant**
owns the choice: `DefaultThemeVariant(style:, formFactor:)` keeps the style it
was given as `baseStyle` and exposes the resolved one as `style`, so every
component theme — and a theme lerp, which carries the variant — follows.
`UnaApp` calls `theme.withFormFactor(...)` from the window width (below the
theme's `breakpoints.md`), cached per theme in an `Expando`. Never read the
window width in a component to pick a size; read the theme.

Layout that *rearranges* on a phone uses `FormFactorBuilder`
(`lib/src/components/form_factor_builder.dart`) or
`UnaTheme.of(context).formFactor`. Layout that only *resizes* uses the gap scale
(`Gap.md()`, `UnaRow(gap: GapSize.lg)`), `UnaPageContainer` and widget
defaults, all of which read `UnaThemeData.layoutTheme`.

### Glass

Translucency is a *style* property, not a colour-scheme one: schemes hold the
solid `card`/`bar` colours and the style holds `cardOpacity`, `barOpacity`,
`glassOpacity` (each with a dark override), `glassBlur` and
`glassSaturation`. `Backdrop` (`lib/src/utils/backdrop.dart`) is the one place
that builds the filter (blur composed with CSS's saturate matrix, cached),
and returns its child untouched when there is nothing to filter. A backdrop
filter has to be clipped, which would cut off the surface's shadow, so
`UnaGlass`, `UnaCard`, the bars and `BackdropSurface` paint shadows from a
foreground `DecoratedBox` *outside* the `Backdrop`, painted **after** the
surface: a shadow painted first is blurred back into the glass as a grey
wash. `test/src/components/glass_shadow_test.dart` (and its web twin)
requires every pixel inside each shape to be the same with and without
its shadow.

### Floating surfaces are glass too

`popoverOpacity` and `tooltipOpacity` (each with a dark override) do for
popovers, menus, a select's list, the command palette and tooltips what
`barOpacity` does for the bars: below 1 (in `fluid`; 1 in the shadcn
styles) the surface is its colour at that opacity over the glass filter.
`UnaThemeData.menuTranslucent` is three-state on top (null follows the style,
true is shadcn's 70% finish, false keeps menus solid);
`test/src/theme/glass_contrast_test.dart` walks every combination over a
black and a white page.

Toasts are popover surfaces too (`UnaToastTheme.filter`). `RenderToastStack`
clips each toast to its slot in paint with room for the shadow; a plain
`ClipRect` cuts the shadows off.

- **A backdrop filter does not survive under an opacity layer on every
  renderer** (the filter samples the layer it is in, which is empty while it
  fades; the engine folds the opacity into the filter only for some layer
  trees, and the web does not at all). So an overlay's entrance fade is not
  an `Opacity` around glass, nor any effect that composites its child into
  a layer of its own. `OverlayEntrance` (`lib/src/utils/entrance.dart`,
  internal) offers its fade through a `BackdropFadeHost`; a
  `BackdropSurface` with a filter claims it and fades its tint, content and
  shadow *inside* the filter and the filter's own result
  (`Backdrop.faded`); with no glass below, the host fades the child.
  `UnaPopover`, `UnaTooltip`, the dialog route and the text-selection toolbar
  enter through it; `UnaSurface`/`SurfacePainter`, the tooltip, `UnaCommand`,
  `UnaDialog` and `UnaSheet` paint through `BackdropSurface`. Only the
  **outermost** surface under a host is offered the fade (a
  `BackdropSurface` wraps its content in `BackdropFade.none`), or glass
  inside a solid dialog claims the dialog's fade and the dialog pops in at
  full opacity (`test/src/utils/backdrop_fade_test.dart`).
- A tooltip's bubble and arrow are **one path**, filled in one stroke and
  clipped as one, so a translucent tint is not doubled where they overlap.
- An entrance's exit is not its entrance reversed: `EntranceProgress` leaves
  in a straight line from wherever it was, its turning points kept per
  parent animation in an `Expando`, so a rebuilt transition keeps them.

### Liquid Glass

On iOS and macOS (natively and in a browser, where Flutter reports the
browser's platform) una draws its chrome, floating surfaces and lens
controls with `liquid_glass_widgets` (MIT, a hard dependency, 1.21 to
1.24: two files import from its `src/`, so the upper bound in
`pubspec.yaml` is the last minor version they were checked against; raise
it after checking that both files are still there).
`UnaThemeData.liquidGlass` is a `LiquidGlassTheme` (`mode`: `auto`/`always`/
`never`, the package's `style`, `quality`, `adaptiveQuality`,
`respectSystemAccessibility`, `light`/`dark` `GlassThemeSettings`,
`tintFromColorScheme`); each component theme that switches has a nullable
`liquidGlass` mode over it. Components ask `LiquidGlass.isActive(context,
componentTheme.liquidGlass)` at build: never a window width, never cached.

- **Only `lib/src/liquid_glass/` imports the package or Cupertino.** The
  package reads `CupertinoTheme` for its accent, so `LiquidGlassBridge`
  puts the SDK's `CupertinoTheme` (deprecated, hence the ignore: a
  `cupertino_ui` theme is a class the package would not see) and a
  `GlassTheme` derived from the una theme around every package widget,
  cached per `UnaThemeData` in an `Expando`. Components use the una wrappers
  there (`LiquidGlassSurface`, `LiquidGlassBarGroup`,
  `LiquidGlassScrollEdge`, `LiquidGlassSwitch`/`SegmentedControl`/`TabBar`,
  `LiquidGlassSliderThumb`); config types reach them through
  `liquid_glass_theme.dart`'s re-export. The package is imported `as lg`
  (its `GlassTheme` is not our `UnaGlassTheme`).
- **Surfaces swap material; lens controls delegate.** Bars, `UnaGlass`,
  `UnaSurface`/`SurfacePainter`, `UnaCommand` in a dialog, `UnaDialog`, `UnaSheet`,
  toasts, the rail and a glass FAB keep their layout and draw
  `LiquidGlassSurface` instead of tint + border + shadow + backdrop, the
  border kept as padding (`glassFreeDecoration`) so nothing moves.
  `UnaSwitch`, `UnaSegmentedControl` and the floating `UnaBottomNavigationBar`
  build the package's widget, with a frosted fallback for what it cannot
  express (a segmented control with no selection or a non-`Text` label, a
  docked bar, a popover with an arrow, a desktop top bar). Tooltips never
  switch.
- **A glass button is a button on glass, not glass with a button in it.**
  `UnaButtonVariant.glass` (`UnaButton.glass`, `UnaIconButton.glass`) is the answer
  whenever an app wraps a ghost button in `UnaGlass` or washes a photo
  itself; `UnaThemeData.glassButtonTheme` holds what lies on the glass.
  `UnaButton` draws the glass (`_GlassUnder`) *behind* the decorator in a
  `Stack`, for this variant only, so hover fill and shadow paint after
  the backdrop and the focus ring is not clipped: `LiquidGlassSurface(
  interactive: true)` where Liquid Glass is active, else frosted `UnaGlass` at
  a third of the glass colour (`_clearGlassOpacity`). A disabled one dims
  inside, since an `Opacity` around a backdrop filter loses the blur
  (`test/src/components/button_glass_test.dart`).
- **Every slider on glass is una's, with the package's thumb.**
  `LiquidGlassSliderThumb` (`lib/src/liquid_glass/controls.dart`) is
  `GlassSlider`'s thumb (1.21) ported whole, plus `clipExpansion` on the
  lens (the package's stretched lens is cut off in a fast drag). Not
  `GlassSlider` itself: ranges, bubbles and division marks need the same
  thumb, and una's gestures. Not a `LiquidGlassSurface` thumb: near
  invisible on a light page.
- **A slider's drags are horizontal drags, not pans** (a pan waits for
  twice the slop, so a pager around a slider takes the finger); of two
  horizontal drags the deeper wins (`slider_drag_arena_test.dart`). **The
  thumb is the finger's on contact** (`_ThumbDragRecognizer` accepts at
  pointer-down), or a finger held still loses the arena to a long press
  around it (a `UnaSelectionArea`); the track keeps the normal slop.
- **A Liquid Glass surface claims the entrance fade too**, like a
  `BackdropSurface`, fading the glass by `LiquidGlassSettings.visibility`
  and its content in a `FadeTransition`: the shader does not survive an
  opacity layer either.
- **Three kinds of top bar, two settings.** On `UnaAppBar` and `UnaSliverAppBar`
  alike a bar has a title, has only its buttons, or stands on a surface of
  the app's own (`surfaceBuilder`). What the first two stand on is resolved
  in one place, `appBarSurfaceSpec` (`app_bar_layout.dart`), from the
  material (`appBarMaterial`: `frosted`, which is una's own bar, `liquid`
  or `solid`) and `translucent` (the bar's, over `UnaAppBarTheme.translucent`;
  with neither, glass is translucent and una's own bar is where its colour
  is, the style's `barOpacity`). It answers a panel, the soft edge or
  custom (`AppBarSurfaceKind`):
  - una's own, translucent: the bar colour as themed over the style's glass
    filter (at 80 % over a sigma of 20 where the style has none), with the
    hairline. Not translucent: the colour at full opacity, **not**
    `barOpacity`, with the hairline. Ghost buttons either way — except a
    `UnaSliverAppBar` with no title, below.
  - Liquid Glass, translucent, **with a title**: a frosted panel with a
    straight lower edge and no hairline (sigma 20 under a tint of the bar
    colour at 22 %, 30 % in dark: the figures of the `AppBarFrost` that
    came before), there at rest. **With no title**: no panel, only the
    capsules and `LiquidGlassScrollEdge`, clear at rest.
  - Liquid Glass, not translucent: the bar colour, opaque, no hairline.
  - `solid` (see the browser below): una's own, opaque, whatever
    `translucent` says.
  A leading *button* goes on a `LiquidGlassBarGroup` capsule, a logo or
  title stands bare; all actions share one capsule. Glass is only for a
  phone or a tablet: a desktop's top bar (macOS included) is una's own
  unless `UnaAppBarTheme.liquidGlass` is `always`. There is no
  `AppBarVariant` and no `scrim` any more: a transparent bar is
  `surfaceBuilder: (_, _) => null`.
- **`surfaceBehavior` is a panel's.** A panel asks the bar, then the
  theme, and is always there otherwise (`appBarSurfaceBehavior`);
  `whenScrolled` is how a titled bar is bare over a picture, on glass too.
  The soft edge of a glass bar with no title does not ask the theme: it
  comes in with the scroll, and only the bar's own
  `UnaAppBarSurfaceBehavior.always` keeps it at rest (the page knows it put a
  picture under its buttons, the bar cannot; a `bottom` or
  `overlapsContent: true` changes nothing). A `surfaceBuilder` decides
  for itself.
- **Una's own `UnaSliverAppBar` with no title is only its buttons at rest**
  (frosted or `solid`; `appBarSurfaceBehavior(bareAtRest:)`): its panel,
  translucent or opaque, with its hairline, comes in on `_scrolledUnder`
  as the glass bar's edge does, the theme not asked, and only the bar's
  own `UnaAppBarSurfaceBehavior.always` keeps it at rest. Its buttons are
  outline discs (`appBarButtonVariant(overPage:)`, as over a large bar's
  `background`), at rest and once the panel is in: they do not change
  under the finger. **A bar's discs are solid**, there and over a large
  bar's `background`: the toolbar's `BarButtonScope.outlineStyle`
  (`_solidDiscs`, cached per theme) blends the outline button's rest,
  hover and pressed fills over the page colour, since a style's outline
  fill may be a wash (`fluid`'s is the card at 90 %) and the picture
  showed through. Only outline buttons take it
  (`app_bar_buttons_test.dart`). With `always` they are ghost, on the panel. A
  `middle` counts as a title. An untitled `UnaAppBar` keeps its panel: it
  has no scroll to hear of outside a `UnaScaffold`, and its page starts
  below it.
- **A large bar is bare until its title is in the toolbar, and its
  surface is the small title's.** Every `UnaSliverAppBar.large` shows only
  its buttons over the page or the picture, and takes its panel on
  `_inlineTitle`, the 180 ms flip of the small title: one animation, in
  and out, not a scroll range of its own (a surface that came in with the
  scroll, `_BarScroll.cover`, and a scroll edge behind a large glass bar,
  were both built and taken out). The one exception is an opaque bar of
  Liquid Glass with no `background`, which is filled from the start,
  expanded area and all, with its titles on the fill (`panelBehind`) and
  cut at the toolbar's lower edge.
- **A sliver bar's panel is a part of the bar, painted after its picture
  and its titles** (`_BarSlot.panel`, `_SliverBarPanel`): laid out at the
  bar's full size and filled down to wherever the collapse has the bar's
  lower edge (`visibleExtent`), with its own clip for the backdrop
  filter. So a frosted bar blurs the picture and the titles going under
  it, and an opaque one hides them. Around the whole bar, as it was, the
  filter saw only the page: the picture, a child of the bar, lay sharp on
  top of the tint.
- **An app's surface is built during layout** (`AppBarCustomSurface`, an
  `AbstractLayoutBuilder` whose layout info is the `UnaAppBarSurfaceState`):
  a sliver bar learns where it is in its own `performLayout`, after its
  child is laid out, so `_RenderSliverBar` writes `_BarScroll` inside
  `invokeLayoutCallback` and the builder's box, a relayout boundary, is
  laid out again in the same frame. A `ListenableBuilder` there would be
  a frame late. Only a bar with a builder is told the raw scroll offset
  (`tracksOffset`); any other is still not told that the page moved once
  it has collapsed.
- **A `UnaAppBar` of Liquid Glass is built in a `LayoutBuilder`, whatever
  it stands on.** Its toolbar is a `Hero` (below), and a page opened
  *under* another (a deep link) is built but not laid out: swiped back to,
  its hero had no box and the flight's own assertion failed. Built in
  layout, the hero is not there before its box is
  (`app_bar_surface_test.dart`).
- **A bar's panel is in the way of the page under it** (`_FadingFill`
  hit-tests while it shows), as the `Container` it replaced was; a bare
  bar and an app's surface are not.
- **The scroll edge is soft: graded from the screen's edge over its whole
  length** (`ScrollEdgeProfile.soft`,
  `lib/src/utils/scroll_edge_profile.dart`, the one shape for the Impeller
  blur and the browser's snapshot), as iOS 26's and the package's
  `GlassScrollEdgeEffect` are, with the package's figures: sigma 18 at the
  top graded on a square (`softFalloff` 2) over the box the edge is given
  (status bar, toolbar, `bottom`, a banner) and 20 points past it. **It
  is a blur and nothing else, on every path** (Impeller, the stand-in in
  tests, the browser's snapshot, the docked bottom bar's): the package's
  soft veil of the page colour (`_kFadeCurves`) was laid over it at first
  and was a white wash at the top of the screen over a picture, and
  `ScrollEdgeVeilPainter` is gone. A bar that wants a wash builds it
  (`surfaceBuilder`). So it is spent under the status bar and the page shows
  through behind the toolbar: that is the look, and the buttons stand on
  their capsules. **Do not hold it at full strength down the bar**: that
  was built first and read as a slab over the page, with a line where it
  let go. The profile has no other shape.
- **On Impeller the edge is the package's shader in a render object of
  our own** (`ScrollEdgeBlur`, `lib/src/liquid_glass/scroll_edge_blur.dart`):
  `progressive_blur.frag` takes the gradient's rectangle as uniforms, here
  the box. Not the package's `ProgressiveBlur`, for its pass order: ours
  run down first, then across (the package's order leaves vertical streaks
  above text). **Never two blurs side by side**, one flat and one graded:
  each is two passes, and the seam shows as a line across the bar, shared
  `BackdropKey` or not. Tests never have the compiled program, so there it
  is the package's own `ProgressiveBlur` (with our falloff); look at it in
  the iOS Simulator (a scratch app from `flutter create --platforms=ios`
  can read a host file, saving a rebuild per configuration).
- **iOS blurs the status bar's strip itself** over a Flutter app with a
  vertical scrollable, at rest too (seen in the iOS 27.2 Simulator: a bare
  `CustomScrollView` under `runApp`, with no una in it, has it, and a page
  with no scrollable has not). It is not una's edge, and nothing here
  takes it away.
- **A large bar's titles are iOS's, by its figures** (ported from the
  Flutter fallback of a native bar, measured against SwiftUI). The large
  title goes with the page point for point and dissolves in place as it
  passes under the toolbar: whole until 11/41 of its line is under, then
  thinner and out of focus (a blur up to sigma 6) until the line — with a
  subtitle, the block — is under (`_BarScroll.titles`, `titleBlur`:
  the scroll's). The small title is *not* the scroll's: it flips when
  33/41 of the line is under (`inlineTitle`) and comes in over 180 ms,
  ease-out, rising from .45 of its height below with a blur of 5 that
  settles (`_InlineTitle`, painted, read by assistive technology all
  along; no rise under reduced motion). The shares scale with the title's
  own line, so another `largeTitleStyle` behaves the same.
  `UnaSliverAppBar.large(largeTitleStyle:)` is merged over the theme's for the
  large title only: the small one is the same widget and keeps the bar's
  colour, which is why a white title on a picture is not styled on the
  `Text`. The subtitle is shown once and is styled where it is.
- **In a browser (no shader filters), a bar that would be glass is
  `solid` by default** — una's own bar, opaque, its hairline, no blur or
  capsules, with or without a title, whatever `translucent` says — and
  `liquid` only when the glass
  is asked for outright (`LiquidGlassMode.always`, by the bar or, for a
  bar with no mode of its own, by `UnaThemeData.liquidGlass.mode`: a bar that
  follows the app follows an app that says always) or the theme sets
  `LiquidGlassTheme.webScrollEdge`. `UnaAppBar.usesLiquidGlass(context)` is
  the public form of `appBarMaterial(...) == liquid`, for a page that is
  laid out for both. (Only the soft edge of a bar with no title needs the
  snapshot; a titled glass bar's frost is an ordinary backdrop filter.
  The fallback was kept whole all the same.) Test
  `LiquidGlass.hasShaderFilters`, not
  `kIsWeb` (`debugHasShaderFilters` in tests). Grading a blur from backdrop
  filters bands on a photograph every way it was tried (nested bands,
  strips side by side, a `ShaderMask` over a `BackdropFilter`, which the
  web ignores, a perspective `ImageFilter.matrix`, colour-filter alpha
  mixing), and each is paid every frame.
- **The web scroll edge is Skia's blur over a snapshot**
  (`lib/src/utils/snapshot_scroll_edge.dart`): `SnapshotScrollEdge`'s layer
  (`alwaysNeedsAddToScene`) takes `toImageSync` of the scaffold body's
  `ScrollEdgeSource` boundary while the scene is built (after every dirty
  boundary has painted, so not in paint), at a third of its resolution,
  and draws it at sigma 0, 3, 6 and 12 (`_levels`), each masked (`dstIn`)
  to fade in where the edge's sigma reaches it. The page colour is under
  each blurred copy (the snapshot holds the page's content, not what it is
  painted on), never over it.
  Draw every image with `FilterQuality.low` (the default, nearest, shows
  three-point blocks). **Do not go back to a blur of our own in a
  fragment shader**: it read as blocks and stripes, and enough taps to
  hide them cost hundreds of reads a pixel. A `UnaSliverAppBar` inside the
  body wraps itself in a `ScrollEdgeExclusion` (empty while `_taking`), or
  its buttons are blurred into its edge. It is opt-in for its cost
  (CanvasKit reads each snapshot back from the GPU, ~2.5 ms a frame on a
  Mac; the worst late frames of any edge in an iPhone's Safari). A frame
  that takes the snapshot does not complete under `flutter test`, so it is
  checked in a browser only — and an app built against a local una needs
  `flutter pub get` after its lock was made against git, or it builds the
  cached git copy.
- **A filled bar's toolbar has room around its buttons; a glass bar
  floats.** `appBarStyleHeight` floors a frosted or solid bar's toolbar
  at an icon button plus `gap(sm)` above and below (60 on a phone, over
  the style's 44, or una's button discs meet the bar's edges). A Liquid
  Glass bar keeps the style's height, with `gap(sm)` above it where there
  is no status bar (`appBarTopInset`) and `gap(sm)` under it
  (`appBarBottomInset`): its capsules are as tall as its toolbar and met
  the straight lower edge of the frosted panel. `UnaAppBar.heightOf` counts
  all of it; tests use `test/app_bar_metrics.dart`.
- **A scaffold tells its app bar about its banner in the bar's
  constraints** (`ScaffoldBarConstraints`, internal), so a Liquid Glass
  bar reaches its scroll edge under the banner, and an app's surface
  (`surfaceBuilder`) reaches there too; an inherited value would be a
  frame late. A panel ends with the bar.
- **A bar's surface follows the scroll** (`_ScrolledUnder`, and a plain
  `UnaSliverAppBar`'s `_onScroll`): up over the first 32 points, eased only
  for a jump of more than a quarter. `_BarScroll.under` stops at 32, or a
  collapsed pinned bar is repainted on every scroll frame.
- **A page's own bar finds an enclosing scaffold's drawer**
  (`UnaScaffold.withDrawerOf`), so a page in a nested navigator inside a
  shell gets the shell's menu button (recipe with `go_router` in the
  app-structure guide). **A page below a shell claims the start edge for
  its back swipe** (`BackEdgeClaims`, internal, asked at hit test): the
  shell's drawer strip (`UnlessEdgeClaimed`) takes no hit meanwhile.
- **A Liquid Glass toolbar is a `Hero`** (`BarMorph`,
  `app_bar_morph.dart`, internal), tagged with its navigator, carrying
  its glass's raw parts (`_BarMorphData`). Only the glass flies: the
  placeholder is the toolbar itself under `_InFlight` (capsules hidden,
  size kept, under a `GlobalKey` so it keeps its state), so title and
  logo go with the page. **A pop's shuttle gets the route's animation
  running 1 → 0 with `from` the page leaving**: the flight plays forward
  on `q` (push: the top route's value; pop: 1 − it), never the push
  rewound, which shows the page below's buttons first and snaps at the
  end. Timings follow the package's `GlassNavPinnedMetrics`
  (`_Choreography`); buttons match by slot from the capsule's anchored
  end. A flight started by a swipe (`_swiped`) follows the finger with an
  eased shape, not the bouncy one, whose overshoot would wobble with the
  finger. `_RenderCluster` reports its swell in `applyPaintTransform`. A
  nested navigator needs a `HeroController` (go_router's shells have one);
  a filled bar is no hero. On iOS and macOS at the phone and tablet form
  factors the route is the platform's whole-width slide (`_slidesIn`).
- **A large bar settles** (`_settleLarge`) when the scroll stops part
  way, by `ScrollPosition.animateTo`, so its titles are never left half
  dissolved.
- **A bar picks its buttons' look; apps do not ask which material it is
  on.** `UnaButton.variant`/`UnaIconButton.variant` are nullable, and the
  toolbar puts an internal `BarButtonScope` (`bar_button_scope.dart`)
  around its slots: ghost on a frosted or solid bar and on a glass
  capsule, outline over a `UnaSliverAppBar.background`. The capsule
  (`LiquidGlassBarGroup`) gives every button on it a full-radius
  `buttonDecoration` and **does not clip**, so a badge on the last button
  hangs over its end, as on iOS 26. `Portal` and the morph popover put
  `BarButtonScope.none` around their content (an overlay is built under
  its anchor; a menu's rows are not the bar's). The scope carries a
  themed bar `foregroundColor` to *ghost* buttons
  (`BarButtonScope.styleOf(variant:)`), because a button's ink is its
  variant's, not the `IconTheme` around it. A bare ghost icon button at
  either end puts its glyph on the margin; the toolbar sees through
  `RepaintBoundary`, `UnaIndicatorBadge`, `UnaTooltip` and `KeyedSubtree` to
  find it, not through a `builder` (`app_bar_buttons_test.dart`).
- **A docked bottom bar on glass is the page's scroll edge**, as the top
  bar is (`LiquidGlassScrollEdge(fromBottom: true)` in
  `BottomBarSurface`), not a rectangle of glass; without shader filters
  it is solid with its hairline. A floating bar stays a capsule.
- **Invisible blurs are not paid for off Impeller.** The iOS presets blur
  by 0.6 and leave the frosting to `frost`, but the package's lighter tier
  still pushes a `BackdropFilterLayer` for it under every glass surface,
  every frame. Without shader filters `withoutInvisibleBlur` sets a blur
  under 1 to 0 in the derived `GlassThemeData`.
- **Overlays have to be made legible off Impeller.** Only the premium
  tier draws `frost`, and the standard tier's rim fades to 8 % over a
  light backdrop (`lightweight_glass.frag`'s `rimFade`). So without shader
  filters an overlay (`LiquidGlassSurface(overlay: true)`, the morphing
  menu) takes `legibleOverlaySettings` (half the style's `glassBlur`, a .3
  whiten veil in light, …) and una's own hairline (`overlayEdgeColor`).
- **A phone's menu morphs out of its trigger.** A root `UnaContextMenu` (so
  `UnaDropdownMenu`) at the phone or tablet form factor, opened at its own
  anchor and taking the focus, builds `LiquidGlassMorphPopover` (the
  package's `GlassPopover`, driven by the una `UnaPopoverController` both
  ways). A desktop menu, a submenu, a menu opened with `openAt` (it
  rebuilds as a popover) and a `UnaContextMenuRegion`'s stay una popovers.
- **The package's progress logs** (printed in release builds too) are
  filtered out by a wrapper `initialize()` puts around `debugPrint` — not
  from `UnaApp`: a test binding fails any test that leaves `debugPrint`
  changed.
- **A bottom bar's labels are on the lens, in a bar no taller for
  them.** With `showLabels`, frosted or liquid, icon over label sit in
  one item of the bar's own height with the lens behind both, and in a
  floating bar each destination is as wide as the longest label needs
  (`LiquidGlassTabBar.tabWidthFor`; `labeledItemWidth` overrides it). A
  label under a lens made for the icon is cut off by the round lens.
  Under scaled text the item grows (`_itemHeight`).
- **The bottom bar's `action` floats beside the tabs** on the glass bar
  (`GlassTabBarExtraButton`, iOS 26's split bar), not between them; the
  tab capsule is as wide as its tabs (`naturalTabWidth`). A bar with
  nothing selected stays glass with the lens hidden (`showIndicator:
  false`).
- **In a phone's browser nothing full-screen is blurred**
  (`isMobileBrowser`, `lib/src/utils/platform.dart`: the web on iOS or
  Android, iPads included: an iPad's Safari names its platform "Mac",
  but the engine reads a "Mac" with touch points as iOS). A dialog's or
  sheet's barrier is the drawer's deeper tint with no blur
  (`resolveBarrier`, `lib/src/utils/barrier.dart`) unless
  `UnaDialogTheme.barrierBlurInMobileBrowser`, and a sheet is solid unless
  `LiquidGlassMode.always` (`_sheetUsesLiquidGlass`). Measured in an
  iPhone's Safari (`performance.unakit.dev`): the barrier blur, grown with
  the route, took 44 % of the frames of opening and closing overlays,
  in hitches of 200 ms and more; without it 7 %, with no glass at all 4 %.
  Menus, popovers and controls keep their glass: they cost little there
  once their programs are compiled.
- **Haptics stay una's rule**: the switch gets
  `enableHaptics: Haptics.enabledOf(context)`.
- **The phone metrics are Liquid Glass's** (`fluidMobile`: app bar 44,
  bottom item 52, switch 58 × 26, slider thumb 28, popover and dialog
  radius 24), so a phone screen is laid out the same frosted or liquid.
  `_derivedMobile` caps the app bar at 60 rather than setting it, or the
  phone style stops being a fixed point. Desktop keeps una's sizes.
- **Tests run as Android, so `auto` is frosted.** Set
  `debugDefaultTargetPlatformOverride = TargetPlatform.iOS` (and put it
  back) to test the glass; `test/src/liquid_glass/liquid_glass_test.dart`
  walks every component both ways. **Never call `LiquidGlass.initialize()`
  in a test**: under `FLUTTER_TEST` the package looks its premium shaders
  up without the `packages/liquid_glass_widgets/` prefix, which only
  resolves in the package's own tests. Headless tests have no shader
  filters, so the package draws its `standard` tier there, as on the web.

### Motion

One vocabulary, `Motion` (`lib/src/theme/motion.dart`), lives on the style
(`StyleTokens.motion`: `lively` for `fluid`, `calm` for the shadcn styles,
`none` to switch it off); `UnaThemeData(motion:)` overrides it. Components
read `Motion.of(context)` — never `theme.motion` — which returns the
reduced form under `MediaQuery.disableAnimationsOf`. **No component takes
`effects`, `duration`, `curve` or a reverse duration**, no component theme
holds an entrance, and there is no `flutter_animate`. The few motion knobs
on themes (`UnaButtonTheme.pressScale`, `transitionDuration`, …) are nullable
and resolved at build (`theme.xTheme.knob ?? motion.token`), **not baked
by the variant**.

The tokens have roles: `snappy` for touch response and selection
indicators, `smooth` for surfaces (sheets, panels, collapses), `bouncy` for
small delights (a check, a badge), `fast`/`normal` on `standard` for colour
and opacity, `exit` for leaving; `overlayScale` and `overlayTravel` shape an
overlay's entrance. Under `reduced`, movement becomes a fade and
scroll-linked effects stay.

Movement and scale ride `MotionSpring`s through `SpringController` /
`SpringBuilder`, so an interruption keeps its velocity; state fills fade
through `AnimatedFill` / `AnimatedColorBuilder`. The primitives are in
`lib/src/utils/` (`spring.dart`, `spring_size.dart`, `moving_indicator.dart`,
`entrance.dart`, `pop_in.dart`, `expand_reveal.dart`, `content_switch.dart`,
`motion_color.dart`) and are exported, except `EntranceSpec` and
`OverlayEntrance`; an app animates its own content with `Entrance`.
`AnimatedFill` reads its duration and curve from `Motion.of` — do not pass
`motion.fast` to it. `Motion` compares a `Cubic` by its four numbers, so one
written in a `build` is fine; any other curve has to be a constant.

- **A click is down and up within one frame**, so a builder never sees
  `pressed`: `PressScale` pulses on a tap count (`taps:`). `Pressable` owns
  it (`pressScale:`); wrapping `PressScale` inside a `Pressable` builder
  scales twice. A `UnaButton` used as a row or custom control passes
  `style: const UnaButtonTheme(pressScale: 1)`.
- **A selection that travels cannot be the item's own fill.** Tabs, tab
  bars, toggle groups, navigation destinations and menubar triggers mark a
  `MovingIndicatorTarget`, and their list paints one `MovingIndicator`,
  resolved at paint time: it sits inside the scroll view with no
  `RepaintBoundary` between it and its targets.
- **A menu's highlight does not travel** (a glide was tried and taken
  out): menu rows, select options and command items fill row by row, no
  fade (`transitionDuration: Duration.zero` in the row `UnaButton`'s style).
  In `fluid` the fill is a wash of the menu's foreground
  (`StyleTokens.menuHighlightOpacity`/`Dark`) under text that keeps its
  colour — an opaque accent fill is a bright slab on glass; a style
  without the token keeps shadcn's accent fill, and a bold menu accent
  fills with the primary either way.
- **Overlays grow from their anchor.** `Portal` publishes a `MotionOrigin`
  (corrected for the fallback side and the screen-edge shift) and an
  overlay plays `EntranceSpec.of(Motion.of(context))`, a value compared by
  its numbers. A menu that takes over from its neighbour (the next menubar
  menu, the next tooltip) plays `EntranceSpec.fade`: a second full
  entrance reads as a flicker. The exit is `Motion.fast`. The entrance
  starts at `Portal.onShown`, after the frame that first builds the
  overlay, not at `open()`: its duration is set by the `OverlayEntrance`
  *inside* the overlay, so an earlier start runs on the previous duration
  (`test/src/raw_components/portal_shown_test.dart`).
- A wrapper that appears only mid-animation re-parents its child and drops
  its state, so the primitives keep one tree shape (an identity `Transform`
  costs no layer; `PopIn` keeps its `Opacity` and `ClipRect` throughout). A
  widget that pops *out* keeps drawing what it showed (`UnaIndicatorBadge`
  remembers its last count).
- **A `CurvedAnimation` created in `build` leaks a listener**; use
  `controller.drive(CurveTween(...))`. **`buildTransitions` runs on every
  tick** of both animations, for the page and the one it covers, around a
  new `child`: there it leaks one per tick, and a stateful transition
  starts over sixty times a second. Keep what depends only on the route
  with the route (`UnaPageRoute._animations`,
  `_AnchoredPopoverRoute._animations`, `UnaDialogRoute._blurLayer`); the page
  moves in paint (`_PageShift`); a dialog's entrance is made once per
  direction, the content reaching it through `_RouteChild`/`_RouteChildSlot`
  (`test/src/page_route_motion_test.dart`).
- A dialog route's transition duration is its entrance's
  (`EntranceSpec.duration`, the spring's settle time);
  `MotionSpring.settleDuration` is about 1.2 × the perceptual duration on
  purpose. Do not lengthen it.
- **A fade around a whole page is a fade around glass.**
  `DestinationStack` (what the demo apps' shells switch destinations with)
  and the example's `PageSwitch` (`example/lib/common/page_switch.dart`)
  slide the incoming page and fade a cover of the page colour *out* over
  it, never from fully opaque (a blank first frame flashes).
- The navigator keeps a new `PageRoute` offstage for its first frame, so
  default finders miss it until the second pump.

## The reference checkout

`reference/ui/` is a clone of [shadcn-ui/ui](https://github.com/shadcn-ui/ui)
(`git clone https://github.com/shadcn-ui/ui reference/ui` when it is not
there). It is gitignored — it is ~150 MB and not ours to vendor — but it is
the source of truth for every visual decision in `crisp`, `pebble` and
`sharp` (shadcn's `nova`, `maia` and `lyra`) and in every component the
`fluid` style inherits unchanged.

**Look values up there. Do not guess at colours, paddings, radii or type.**
Several rounds of this project's history were spent fixing values that were
guessed rather than read.

| What | Where |
| --- | --- |
| Per-style component CSS (we keep `nova`, `maia`, `lyra`) | `apps/v4/registry/styles/style-{vega,nova,maia,lyra,mira,luma,sera,rhea}.css` |
| Base colour palettes, OKLCH, light + dark | `apps/v4/registry/themes.ts` |
| The app's own tokens | `apps/v4/app/globals.css` |
| Component sources | `apps/v4/registry/new-york-v4/ui/*.tsx` |
| The `/create` theme editor we mirror | `apps/v4/app/(app)/(create)/` |
| Its individual pickers | `apps/v4/app/(app)/(create)/components/*.tsx` |

The style CSS files are ~1670 lines each of `.cn-<component> { @apply ... }`
blocks. To compare a component across all eight styles, parse the blocks and
diff them — **243 of the 407 classes differ between styles**, so eyeballing one
file tells you very little.

Tailwind conversions used throughout:

- Spacing: 1 unit = 4px. `px-2.5` is 10, `h-9` is 36, `p-[3px]` is a literal 3.
- Type: `text-xs` 12/16, `text-sm` 14/20, `text-base` 16/24, `text-lg` 18/28.
- Leading: `none` 1, `snug` 1.375, `normal` 1.5, `relaxed` 1.625.
- Tracking is in ems: `wide` .025, `wider` .05, `widest` .1 — multiply by the
  font size to get Flutter's logical-pixel `letterSpacing`.
- `ring-N` is a box-shadow at zero offset, so a ring has **no gap** between it
  and the element.
- OKLCH → sRGB needs a real conversion (Oklab matrices + the sRGB transfer
  function), not an approximation; the values are pinned by
  `test/src/theme/color_scheme/shadcn_tokens_test.dart`.

## Theme architecture

The flow is: `UnaThemeData` factory → a `UnaThemeVariant` → per-component
themes. Understanding this order prevents most theming bugs.

- A **variant** is constructed from a colour scheme, a radius, a text theme, a
  `StyleTokens` and a `Spacing`, and **bakes all of them** into the
  component themes it returns. Change one of its inputs and the variant has to
  be rebuilt — `UnaThemeVariant.rebuild(...)` exists for exactly that, and the
  factory calls it when a caller passes both a variant and a different radius,
  scheme or text theme. Where the caller gives no explicit value, the variant's
  own wins, so the two can never disagree.
- `UnaThemeData.textTheme` comes from `variant.textTheme()`, **not** from the
  merged input. That is what applies the style's text roles to `small`, `muted`,
  `caption`, `p`, `list` and `large`; reading the raw input makes a style
  change resize components but leave every font size alone.
- `UnaTextTheme.caption` is the fine print a size under `muted` (counts,
  timestamps; 12/16 in `fluid`): the `caption` role's metrics in the muted
  colour at the *regular* weight — the role's medium weight is for
  components that label with it (badges, navigation items), and metadata
  set in it stops receding. `UnaTextTheme.custom` requires it
  (`caption_style_test.dart`).
- `UnaThemeData` records the caller's raw factory arguments (`_inputs`,
  `@ignore`d by the generator) and its hand-written `copyWith` re-runs the
  factory from them, so `copyWith(radius:/colorScheme:/style:/...)` re-derives
  every component theme. The generated mixin's `copyWith` is shadowed; its
  generated `merge` and `lerp` still go through the factory. **Adding a
  factory parameter means adding it to `_ThemeInputs` and `copyWith`
  too** — `test/src/theme/theme_data_copy_with_test.dart` catches the common
  ones.
- **Never call `UnaThemeData.copyWith` in a `build`.** It re-runs the factory
  and hands `UnaTheme` a new object, so its dependents compare some seventy
  component themes to learn nothing changed. A widget that re-themes its
  subtree derives that theme once per ambient theme, in a top-level
  `Expando<UnaThemeData>` (`expandedActionsThemeOf` in
  `lib/src/utils/expanded_actions_theme.dart`; `_contentThemeOf` in
  `tooltip.dart`; the board's `_itemThemeOf`); `UnaApp`'s fallback themes
  are static (`test/src/components/derived_theme_identity_test.dart`).
- **A theme override reaches every descendant.** The widened-buttons theme
  around a narrow dialog's actions goes around each action except a
  horizontal `Flex` (a `UnaButton` in a `Row` has no width to give), and a
  sheet's around each `UnaButton` action only (`dialog_tiny_actions_test.dart`).
- With no `brightness`, `UnaThemeData` takes it from the scheme's
  background luminance.
- There are **two variants** in one hierarchy:
  `DefaultThemeNoSecondaryBorderVariant` subclasses
  `DefaultThemeVariant` and overrides only the focus treatment (a 2px
  inner `focusedBorder` recolour plus `focusReserve` insets, instead of the
  outward ring). Fix things in the parent; only touch the subclass when the
  change is about focus geometry.
- Menu appearance is a **theme-level** feature: `UnaThemeData` takes
  `menuColorScheme` (shadcn's "Inverted" — pass the dark counterpart scheme;
  the reference toggles the `dark` class on menu surfaces, so in dark mode
  inverted is a no-op), `menuTranslucent` (`popover/70` + backdrop blur,
  `foreground/10` row highlights) and `menuAccent` (bold = a highlighted row
  filled with the menu palette's primary pair). Menu colours come from the
  **menu's own palette and surface**, never from the page's `--accent`,
  which vanishes on an inverted or translucent menu.
- **`menuAccent` is carried by the variant; never rewrite the colour
  scheme for it.** shadcn's "bold" points `--accent` at `--primary`, but
  here the accent also washes selected cards, chips and tiles, incoming
  chat bubbles, icon tiles and the bottom bar's tab, which would all turn
  into primary slabs. `DefaultThemeVariant.menuAccent` is read in one
  place, `menuItemHighlight`/`menuItemHighlightForeground`
  (`menu_accent_test.dart` walks palette × style × brightness × accent;
  the enum is in `lib/src/theme/themes/base.dart`).

### Theme equality is load-bearing

The generator compares `List` fields by identity. Every theme class with a
list field overrides `==`/`hashCode` to compare them by value and defer to the
generated `==` for the rest (see the comment in any of them, e.g.
`UnaPopoverTheme`). A new list field needs adding to that override.

A `UnaThemeData` that is `!=` the previous one is a new theme to everything
that reads it: under `UnaApp`'s `UnaCrossFadeTheme` every dependent
rebuilds and a cross-fade starts, and under a `UnaAnimatedTheme` a 200 ms
lerp across ~70 component themes starts. Anything that breaks value
equality — a method tear-off in `==`, a non-const `Widget` in a theme field
(a theme's icon, `UnaResizableTheme.handleIcon`), a `List` compared by
identity, a closure made per build (a font builder) — silently costs that
on every rebuild. `test/src/theme/theme_data_equality_test.dart` locks the
chain; add to it rather than trusting a local check.

## The token system

- `Radii` — the `none/sm/md/lg/xl/2xl/3xl/4xl/full` scale, derived from
  `UnaThemeData.radius` (the **md** step) by the style's `RadiusScale`:
  shadcn's multipliers by default (at 8: 6, 8, 10, 14, 16, 24, 32), its own
  in `fluid` (radius 10).
- `StyleTokens` — a style as measured fields (shadcn's 67, plus the fork's
  glass, layout, navigation, chip and form-factor tokens):
  radii per surface class, ring width/opacity, border opacities, control and
  field metrics, selection-control dimensions, surface padding, shadows, and
  six `TextRole`s (`title`, `label`, `body`, `caption`, `overline`, `field`).
- `Spacing` — the `--spacing` unit (4px default).
- **Metrics shadcn writes in spacing units** (`h-9`, `px-2.5`) are stored in the
  pixels they render at the default step and are passed through the variant's
  `scaled()` so they follow `spacing.step`. **Bracketed literals**
  (`h-[18.4px]`, `rounded-[4px]`, `p-[3px]`) are not scaled. Keep that
  distinction when adding a token.
- `uppercase` on a text role is **not** applied automatically: `TextStyle` has
  no text-transform, and every una component takes a caller's widget rather
  than a string. `role.applyCase(text)` is the escape hatch.
- **Icon sizes inside buttons are a token, not the caller's problem.**
  `.cn-button` carries `[&_svg:not([class*='size-'])]:size-4`, so the button
  hands 16 down through its `IconTheme` (Flutter's fallback is **24**); an
  `Icon` with its own `size` still wins. Text buttons and icon buttons are
  sized *separately* (`buttonIconSize{,Sm,Lg}` vs
  `iconButtonIconSize{,Sm,Lg}`; `.cn-button-size-icon-sm` keeps 16 where
  `.cn-button-size-sm` drops to 14), and `UnaButtonSizesTheme` carries
  `iconSm`/`iconLg` slots so an icon button never borrows a text button's
  metrics.

## Fonts

una bundles **no text fonts**: `UnaTextTheme`'s default `family` is null (the
platform font). Nothing under `lib/` may name a `packages/una/` asset (CI
greps for it). `UnaOtpField` uses tabular figures, not a mono face — the
reference's slots are not `font-mono`. The example loads every text font
through `google_fonts`.

### Icons are vendored

The Phosphor icon fonts **are** bundled, in `fonts/phosphor/` (six weights,
~3 MB, declared under `flutter: fonts:` in `pubspec.yaml`), with the Dart
constants in `lib/src/icons/phosphor_icons_*.dart` (`PhosphorIconsRegular`,
`Bold`, `Fill`, `Light`, `Thin`, `Duotone`; 1512 icons each). They are
`phosphor_flutter` 2.1.0's with their contours reoriented (see "Optical
weight"), and the constants are generated from its code points. Do not depend on that package: it declares its icons as
instances of a class that *extends `IconData`*, which Flutter made final in
3.47, so it no longer compiles — and the analyzer does not report errors
inside a dependency, so the first symptom is every `flutter test` failing to
load. Ours are plain `const IconData(code, fontFamily:, fontPackage:
'una')`, which also keeps icon tree-shaking working.

- A duotone icon is two glyphs, so `PhosphorIconsDuotone.x` is a
  `PhosphorDuotoneIconData`, drawn by `PhosphorDuotoneIcon`, not an `Icon`.
  Two of them (`cellSignalNone`, `wifiNone`) have no fill layer.
- Unlike `phosphor_flutter`, the constants do not set `matchTextDirection`:
  mirroring every icon in RTL flips checkmarks and logos. Components that
  need a directional chevron pick one themselves.
- **Licence.** Phosphor is MIT. The notice ships three ways and all three
  must stay: `fonts/phosphor/LICENSE`, a second section in the root
  `LICENSE`, and a header in each generated Dart file. The root `LICENSE`
  uses Flutter's multi-licence format (sections separated by a line of
  exactly 80 hyphens, each starting with the component name and a blank
  line): it is what an app's licence page shows, and a section *without* a
  name header has its first paragraph swallowed as the name.
- In this package's own tests icons are boxes (families registered
  without the `packages/una/` prefix, no fonts loaded). That is expected;
  the stroke tests load the regular font themselves.
- To update: see `fonts/phosphor/README.md`.

### Optical weight

The regular weight draws its line a sixteenth of the icon's size — 1.5 at
24, 1 at 16, 0.75 at 12 — so a small icon looks thin beside a large one.
`PhosphorIcon` (`lib/src/icons/phosphor_icon.dart`) is an `Icon` subclass
that, for a `PhosphorIconsRegular` glyph smaller than
`PhosphorIconTheme.referenceSize`, fills the glyph and strokes a same-colour,
round-joined outline over it: `strength × (reference − size) / 16` more
line, so 1.25 at 16 and 1.125 at 12. The style sets both (`iconOpticalSize`
24, `iconOpticalStrength` 0.5; 0 switches it off). Every other icon — another
weight, another font, at or above the reference — is a plain `Icon`.

- **Do not swap fonts by size instead** (bold below 18, light from 28 was
  built first): bold is a 1.5× step, so 16 points came out heavier than
  18; the glyph-to-twin tables keep three fonts whole in a release build
  (+1.4 MB on the web); and an `IconData` built at run time fails the
  release build's icon tree-shaker.
- The outline overlaps the fill by half its width, so in a translucent
  colour or a blend mode both are painted opaque inside one `saveLayer`
  that carries the alpha and the blend mode (or the rim darkens).
- The glyph is a leaf render object (`ThickenedGlyph`) built by
  `PhosphorIcon.build`: `find.byIcon` finds it once; `find.byType(Icon)`
  does not — use `find.bySubtype<Icon>()`.
- **The bundled fonts' contours are reoriented** (outer clockwise, holes
  counter-clockwise; `scripts/orient_phosphor_contours.py`, held by
  `phosphor_contours_test.dart`). Phosphor's own wind many glyphs both
  ways, and macOS font smoothing emboldens by pushing each contour out
  along its direction, so a contour wound against the rest came out thin
  (the arrows of `arrowsCounterClockwise` at 0.78 and 1.22 of their line,
  at any size up to some hundred pixels). It is not pixel snapping: an
  outline renderer of our own was built on that theory and taken out.
- `test/src/icons/phosphor_icon_stroke_test.dart` measures the painted line
  with the real font at 32 device pixels per logical pixel (at a screen's
  density the figures differ per machine); `phosphor_icon_stroke_web_test.dart`
  repeats it in Chrome with a five-glyph subset (`phosphor_subset_font.dart`)
  and `ui_web.TestEnvironment` letting real fonts through. Not checked on
  Impeller.

## Colour tokens (v4)

- Fields, checkboxes, radios and OTP slots outline with `--input`; cards,
  popovers, dialogs, menus and toasts with a wash of their own foreground
  (`ring-foreground/10`), not `--border`. The soft styles vary it per
  surface *and* brightness, hence the light/dark pairs of card, surface and
  dialog opacities in the tokens.
- The `/create` styles changed the button variants from classic shadcn:
  ghost/outline hover with `bg-muted` + `text-foreground` (not accent),
  destructive is a soft `/10` tint, secondary hover a 5% foreground mix,
  command items highlight with `bg-muted`. Menu items still use
  `focus:bg-accent focus:text-accent-foreground`, with **every descendant**
  (icons, shortcuts) following the foreground (`fluid` washes the row; see
  Motion).
- **Dark `--border` and `--input` are translucent whites** (10% and 15%). This
  matters: an opaque grey hairline disappears against a card of the same value.
- The dark card and popover are a step lighter than the page.
- Overlays are `bg-black/10` with `backdrop-blur-xs` in both modes — the blur is
  what lets the tint stay that light.
- **Seven colour schemes, one ladder of lightness.** `ColorSchemes`:
  `slate` (the default: Ocean's ladder at `accentChroma` .45), `ocean` (a
  blue that keeps 4.5:1 for white text), `graphite` (monochrome), `forest`,
  `iris`, `ember`, `rose`. Ocean is the template, hand-tuned against the
  contrast tests, and every other scheme keeps its OKLCH lightness token by
  token with hues of its own, so none is louder than another: a token
  changed in one scheme is changed to the same lightness in the others
  (`lib/src/theme/color_scheme/`; the script that first made them is gone).
  Other colours come from `applyAccent(Color)` and
  `UnaColorScheme.fromSeed` (no per-accent schemes: shadcn's varied wildly in
  lightness); any token is a `copyWith`.
- **Charts are green in every scheme**, not the accent: the template's
  `chart*` tokens are `UnaChartPalette.green`, in the seven schemes and
  (with the `fixed` role) in `fromSeed`. `UnaThemeData(chartPalette:)`
  writes another palette into the scheme's five chart tokens after
  resolving the brightness (so `copyWith` re-applies it); `UnaChartTheme.palette` still
  wins. The presets' shades alternate around the first (600, 400, 800, …)
  so neighbouring slices stay apart. In the editor, with a chart colour
  picked by hand the snippet states the colours instead of naming the
  palette, which would replace them.
- The optional scheme tokens — `tint`, `foregroundSubtle`, `success`,
  `successMuted`, `warning`, `borderStrong`, `accentBorder`, `bar` — each
  fall back to an existing token, so a hand-written scheme keeps working.
  `UnaColorScheme.lerp` lerps a token set on only one side against the other
  side's *fallback*, not against null, or it fades in from transparent.

## Flutter gotchas hit in this codebase

- **A per-weight font has one family name per weight, and the family has to
  change with the weight.** `google_fonts` registers `Geist_regular`,
  `Geist_500`, …; a style that keeps `Geist_800` while its weight becomes
  700 is drawn from the 800 file, silently. Anything that copies or merges
  a text style (`BuilderTextStyle.copyWith`, `UnaTextTheme.merge`, the
  `fallback()` extension) must keep it a `BuilderTextStyle`;
  `test/src/theme/text_theme/per_weight_family_test.dart` walks every style
  with a fake per-weight font. In app code: **never write
  `TextStyle(fontWeight: …)` on its own for a span or an override — copy a
  theme style** (`theme.textTheme.p.copyWith(fontWeight: …)`). A test font
  hides all of this, since it has one face.
- **`StyleTokens.copyWith` reaches the phone metrics** only for fields the
  phone shares with the desktop (lists by value); a field `mobile` sets on
  purpose keeps its value, and an explicit `mobile:` is used as given.
- **The three shadcn styles carry an app type scale** (`display`,
  `headline`, `subtitle`, `small`) like `fluid`; without one the text
  theme is shadcn's *prose* scale (a 16-point `p`) and screens come out a
  size too big. A style naming none of the four keeps the prose scale
  (`FixtureStyles.vega` in the tests).
- `UnaAppBar` and `UnaTabBar` add their hairline to their height (a 64-point bar
  is 65 tall). The toolbar height (`appBarToolbarHeight`) is a floor that
  grows to one title line under scaled text; `UnaAppBar.heightOf` reports it.
- **`Color.lerp` between colours of different alpha flashes.** It lerps
  the channels separately, so halfway from opaque white to a 4% wash it
  paints a half-opaque mid-grey, darker than either end (and so does an
  `AnimatedContainer` from `Color(0x00000000)`, or a hover between two
  translucent fills). State fills go through `AnimatedFill`
  (`lib/src/raw_components/pressable.dart`) or `AnimatedColorBuilder`,
  which cross-fade premultiplied (`lerpColorThroughAlpha` in
  `motion_color.dart`); never fade a fill with `Color.lerp`. Likewise
  `withValues(alpha: .5)` *replaces* the alpha ("half of muted" is
  `muted.a * .5`), and `Gradient.withOpacity` replaces every stop's alpha
  where `Gradient.scale` multiplies it.
  `test/src/raw_components/interaction_flash_test.dart` reads the screen
  frame by frame (`test/frame_sampler.dart`).
- **`FocusRing` is the same widget shown or hidden**: returning the child
  bare while hidden re-parents it, re-creating its state.
- **An overlay is not painted where its anchor is, and nothing says "this
  subtree is hidden" in one place.** Hide the anchor's part of the tree and
  a menu left open sits over whatever replaced it. `AnchorStage`
  (`lib/src/utils/anchor_stage.dart`) asks three things: `TickerMode`
  (a covered route), `Visibility.of` (a hidden `IndexedStack` child, which
  keeps its tickers *running*), both dependencies that act at once, and —
  a frame late — whether the anchor is painted at all, walking
  `paintsChild` up the render tree after each frame (an `Offstage`, a zero
  `Opacity` and a kept-alive page tell their descendants nothing).
  `UnaPopover` and `UnaTooltip` build nothing in the overlay while off stage and
  finish a close at once; the board asks the first two itself. An anchor
  scrolled out of view is still on stage.
  `test/src/components/overlay_off_stage_test.dart` walks every way of
  hiding against every overlay (with `popover_ticker_mode_test.dart`).
- **A cancelled `TickerFuture` never completes**: `await
  controller.reverse()` does not return if anything else takes the
  controller over, and what follows never happens. `await
  controller.reverse().orCancel` inside a `try`/`on TickerCanceled`, then
  decide again (`UnaTooltip._leave`, `tooltip_lifecycle_test.dart`).
- **CSS heights are border-box; `Container` adds its decoration's border as
  padding around the child** (`DecoratedBox` does not — the menubar strip
  relied on one and came out 2px short). A height constraint applied *inside*
  a `Decorator` (`lib/src/components/decorator.dart`; `InputDecorator` is
  beside it, `UnaDecoration` in `lib/src/theme/components/decorator.dart`)
  comes out `2 × border` too tall (4px more in the no-secondary-border
  variant, with its focus reserve). Size constraints go *outside* the
  decorator; `test/src/components/control_heights_test.dart` locks every
  control's and the calendar's geometry to the style values in both
  variants. Calendar tests use single-glyph captions and small day text:
  the test font's em-wide glyphs overflow cells that fit real fonts. The
  select trigger's `py-2` never acts in the reference (`data-[size]:h-*`
  pins it), so there is no `selectPaddingY` token. The time picker has no
  reference counterpart; its fields borrow the input's text role,
  decoration and height on purpose.
- **Alignment goes outside the decorator as well**: an `Align` inside a
  `Decorator` pulls the decoration to full width in a stretching parent.
  `UnaTabs` puts its `Align` around the decoration (`heightFactor: 1`, and
  `widthFactor: 1` with no panels). A tab's text label is one line with an
  ellipsis in a `Flexible`; a `UnaTab.child` that is itself a `Flexible` is
  left alone (`test/src/components/tabs_list_test.dart`).
- **`Border` requires colour-uniform sides to paint a radius**, and
  `BorderSide.none` carries opaque black, so `UnaBorderSide.toBorderSide()`
  keeps its colour at zero width (the OTP strip depends on it).
- **There is no z-index in a `Row`**, so the next sibling paints over a
  focused OTP slot's ring edge (shadcn uses `z-10`). Keep the ring
  *outside* the slot anyway: inside, it reads as a different control from
  every other field.
- **The portal's overlay is nudged after it is anchored, and anything drawn
  against the anchor has to follow.** `PositionDelegate` runs Flutter's
  `positionDependentBox`, which clamps the overlay into the viewport at
  layout time, so a tooltip near the edge slides inward while its arrow
  would stay put. The portal computes the same placement
  (`PositionDelegate.positionFor`, so the two cannot drift) and publishes
  the displacement as `PortalPlacement.shift`; the arrow subtracts it,
  clamped clear of the corners. Do not measure at *paint* time
  (`localToGlobal` from the arrow): the entrance's scale moves the
  measurement. `showUnaPopover`'s route also lays the popover out once unseen
  and publishes a `PortalPlacement`, so its `UnaSurfaceArrow` works the same.
- **The portal moves an overlay only when it does not fit**, and then keeps
  the theme's `gap(GapSize.sm)` clear of the screen edge
  (`PositionDelegate.clearOfEdges`, also for the unseen measuring layout):
  a menu under a trigger at the edge stays in line with its trigger.
- **`GlobalAnchor.offset` is global**; the portal converts it with the
  overlay's own `globalToLocal` (`buildGlobalPosition`), which holds in a
  nested navigator. `UnaGestureDetector` reports true global positions; do
  not "correct" them to overlay-local (shad #319 did, misplacing menus and
  sliders in a docked navigator). Feed `openAt`, `showUnaMenu` and
  `showUnaPopover(anchorRect:)` global coordinates
  (`portal_placement_test.dart`).
- **CSS clips outer box-shadows to outside the border box, and Flutter cannot
  express that with a `BoxShadow`.** `BlurStyle.normal` paints the shadow
  behind the whole box, a grey wash through any translucent fill;
  `BlurStyle.outer` cuts out the *shadow's* rectangle, not the element's,
  so with an offset or spread the shadow vanishes beside the element and
  restarts with a hard edge. Outer shadows go through `ShadowDecoration`
  (`lib/src/utils/shadow.dart`), which blurs normally and clips to outside
  the wrapped decoration's `getClipPath`. **Never put an outward shadow in
  a `BoxDecoration.boxShadow` here** — use `ShadowDecoration.box(...)`, same
  arguments (the one exception is under "Performance").
  `test/src/utils/shadow_test.dart` rasterises the profile; it flips
  `debugDisableShadows` off, which flutter_test otherwise leaves on. Tests
  that introspect a component's fill or border go through
  `test/decoration_finders.dart` to look past the wrapper.
- **On the web `Path.combine` returns its first operand unchanged**, so a
  difference clip cuts no hole in a browser (every translucent surface
  looked dirty there and in no test). Do not use `Path.combine` in paint
  code. A hole is an even-odd path (`_clipOutside` in `shadow.dart`), cut
  **one contour at a time** — even-odd counts an overlap twice, so a
  tooltip's bubble and arrow cut together leave their overlap in. A union
  is two contours wound the same way, filled non-zero. The shadow tests
  also run in a browser (`shadow_web_test.dart`, `glass_shadow_web_test.dart`);
  CI runs every `*_web_test.dart` with `--platform chrome`, and the VM suite
  skips them (`@TestOn('browser')`).
- **A decoration's own border radius shapes every state.** `Decorator`
  gives a caller's `decoration.border.borderRadius` to the focused and
  error borders (baked at the theme's radius) unless the caller shaped
  those too, or a pill field gets a rounded-rectangle ring
  (`decorator_ring_test.dart`).
- **On the web `drawRSuperellipse` moves a shader with the shape** (half a
  gradient shows). `UnaRoundedSuperellipseBorder.toBorder` fills a shader
  through a clip there; paint code uses `clipRSuperellipse` + `drawRect`
  (the example's `UnaMarkPainter`).
- **A held finger inside a board item is the board's** (`LongPressTaken`,
  internal): a `UnaContextMenuRegion` inside opens on neither a touch tap nor
  a long press by default, so such an item gets a "…" button.
- `UnaButton` centres its label (`TextAlign.center` in its DefaultTextStyle);
  anything button-based that reads as a row (menu items) merges
  `TextAlign.start` back in below it.
- `UnaBorder.merge` takes the other's `borderRadius` and `offset` only
  where the other sets them; keep both null-aware, or an override that
  sets only the radius collapses a focus ring onto the border. The
  `UnaRoundedSuperellipseBorder` branch builds a new border and must carry
  `offset` and `padding` itself (`border_merge_test.dart`).
- `OutwardBorderPainter` inflates the rect by `offset` and strokes *inside*
  it, so `offset == width` is flush: shadcn's gapless ring.
- A `Positioned` child does not contribute to a `Stack`'s size, so the
  slider reserves `max(track, thumb)` itself.
- A widget with no intrinsic height stretches under tight constraints:
  `UnaKbd` takes an explicit height in an `Align(heightFactor: 1)`.
- **A style height is a floor, not a size, once text is scaled**, or a box
  loses its label (a tab at 1.3×). `UnaButton` (so `UnaTab` and menu rows),
  `UnaToggle`, `UnaChip` and `UnaTabBar` constrain `minHeight: h, maxHeight:
  textScaledMaxHeight(context, h)` (`lib/src/utils/text_scaled_height.dart`):
  exactly `h` at a scale of 1 or less, growing above only when the content
  needs it — so nothing inside may expand to the height it is offered.
  Only a box fixed in *both* directions around a glyph (OTP slot,
  time-field part, calendar cell and caption row) multiplies its side by
  `max(1, MediaQuery.textScalerOf(context).scale(1))`.
  `control_heights_test.dart` walks scales from .85 to 3.
- **Padding derived to fill a fixed height leaves no room for anything
  else inside it**: the no-secondary-border variant takes its focus
  reserve out of a tab's padding, or the label loses its descenders.
- Vertical centring in a fixed-height field is governed by the **content
  column's `mainAxisAlignment`**, not by an inner `Align`.
- State-dependent text colour must be resolved where the state is known. A
  `DefaultTextStyle` inside a builder's captured `child` cannot see hover.
- **Anchors take a fallback chain** (`AnchorAuto.fallback`); the portal
  keeps the candidate that overflows least, then shifts (submenus flip
  this way). `GlobalAnchor.followerAnchor` picks the overlay point placed
  at the offset; context menus use `topStart`.
- `UnaTextarea` has its own theme (`UnaTextareaTheme`); reading `UnaTextFieldTheme`
  there makes every textarea-specific value dead.
- **Never lay out a fixed grid or list with a scrollable** (`GridView`,
  `ListView`): a `BoxScrollView` with no padding pads itself with the
  `MediaQuery` padding (a blank bar-high row in a popover) and restores
  the offset `PageStorage` keeps for the nearest `PageStorageKey` — in a
  popover, the page's (`date_picker_open_motion_test.dart`).
- **An `OverlayPortal` child gets the overlay's `MediaQuery` padding, not
  its trigger's** (Flutter 3.50): under a scaffold's bar, the bar's height.
  A popover's content removes it (`popover_padding_test.dart`, which
  passes on 3.47 too).
- **Flutter's `VelocityTracker` reads a slow frame as a stopped finger.**
  A gap of more than 40 ms between moves ends its sample window, and a
  browser delivers one move a frame, so in Safari on a phone every release
  had no speed (a back swipe sprang back, a flick dismissed no sheet); a
  drag below the fling distance reports none either. Every drag here that
  decides on its release speed — a new one too — uses a
  `Release*GestureRecognizer` (`lib/src/utils/release_velocity.dart`,
  internal): `ReleaseVelocityTracker` measures the last 100 ms whatever
  the gaps and calls the finger still only after 80 ms at rest. The back
  swipe decides as iOS does (towards leaving leaves, back stays, held
  still the middle decides), with `minFlingDistance`/`minFlingVelocity` 0.
- **A loop that only ever `await`s a synchronously-completed future never
  returns to the event loop**: Dart drains the whole microtask queue
  first, so the app freezes outright (no frames, input or resize).
  `DrivenScrollActivity.dispose` completes its completer
  **synchronously**, so two `animateTo` loops on one `ScrollPosition`
  cancel each other in an unbroken microtask chain and never exit. Any
  driver loop needs a re-entrancy guard *and* a real yield
  (`Future.delayed(Duration.zero)`) per iteration. On the web it looks
  like a browser bug.
- **An early or late key handler, a `HardwareKeyboard` handler, or
  anything else that reacts to a system event, asks whether its widget is
  shown and on top when the event arrives: `isShownOnTop(context)`
  (`lib/src/utils/route_on_top.dart`, exported) — `TickerMode`,
  `Visibility.of` and `isInTopRoute`, which checks every navigator up
  without a dependency.** `ModalRoute.isCurrent` answers for one navigator
  only: a page in a nested navigator stays current under a root dialog.
  Do not write a second copy.
- **Escape must not be bound unconditionally.** A `CallbackShortcuts` for
  Escape consumes the key even while its overlay is closed, so the enclosing
  dialog never closes. Use `DismissShortcut` (`lib/src/utils/`, exported),
  which leaves the key unhandled while inactive. It is a `Focus(onKeyEvent:)`,
  not `Shortcuts` + `Actions`: an action is looked up by intent type from
  the focused widget, so an inactive inner one shadows the active one
  around it. `isActive` is asked once, *before* `onDismiss` (afterwards it
  answers for the next press, and the Escape that closed the overlay is
  reported unhandled: a beep, a browser leaving full screen). Nested, one
  press closes one layer (`test/src/components/escape_propagation_test.dart`).
- **A focused text field consumes Escape**, so wrap the `DismissShortcut`
  directly around the widget that holds the focus. Where the focus is not
  in your subtree (`showUnaPopover(requestFocus: false)`), the route listens
  with `FocusManager.instance.addEarlyKeyEventHandler` and stands back
  while the focus is inside the popover.
- **Focus and popovers.** `UnaPopover.requestFocus` (also on `UnaContextMenu`,
  `UnaContextMenuRegion`, `UnaDropdownMenu`, `UnaDatePicker`, `UnaDateRangePicker`,
  `UnaTimePicker` and `showUnaPopover`; not on `UnaSelect` or the menubar) says
  whether the popover takes the focus when it opens. True traps Tab in a
  `FocusScope`; false leaves the caret where it is and makes the popover's
  controls the Tab stops after its child. Either way child and overlay are
  one `FocusTraversalGroup` (`OrderedTraversalPolicy`, child first — a
  popover above its anchor would otherwise come first), present in both
  modes so the child keeps its place when the flag changes; one
  `DismissShortcut` hears Escape from both. The focus goes back at
  `close()`, in a microtask, not when the exit has played (whatever closed
  the popover may have asked for the focus itself). A field that keeps the
  caret under a popover takes the popover's `groupId`, or a click in the
  popover unfocuses it (`test/src/components/popover_focus_test.dart`).
- **`FocusScopeNode.requestFocus(node)` adopts a node no widget owns**,
  making it a primary focus no key event can reach that outlives its own
  disposal ("FocusNode used after disposed", much later). A form field
  made of several controls (OTP, radio group, time picker) hands its node
  to none of them, so `UnaFormFieldState.focus()` asks the node only when
  `node.context != null`, else the first focusable control in *element*
  order — not the node's children, whose order a rebuild shuffles
  (`test/src/components/form_focus_test.dart`).
- **On the web the default shortcuts scroll with the arrow keys**;
  elsewhere they move the focus, so a menu or a select's options could not
  be walked in a browser. `ArrowKeyFocus` (`lib/src/utils/arrow_key_focus.dart`,
  internal) binds them to directional focus around such a list
  (`menu_arrow_keys_test.dart` with the web's map, `menu_arrow_keys_web_test.dart`
  in Chrome; the menubar and command palette are unchecked on the web).
- **Each root context menu has its own tap-region group**, shared with its
  submenus (`_ContextMenuState.tapRegionGroupId`); one global group makes
  a tap on another menu's trigger count as inside. A popover opened from
  inside another joins its group by itself; the group plumbing is on
  `UnaPopover.internal` and `UnaContextMenu.internal`, not public.
- **Escape in a submenu closes one layer**: the row remembers its
  dismissed submenu (`_submenuDismissed`) until pointer or focus leaves it,
  or the highlighted row reopens it at once (`submenu_escape_test.dart`).
- **Menu roles go only inside a menu**: Flutter asserts a
  `SemanticsRole.menuItem` has a `menu`/`menuBar` ancestor and a menu is
  not empty, so roles are applied inside a `_MenuLevel` only
  (`menu_semantics_test.dart`).
- **Dialog routes follow the app theme live** unless opened from a locally
  re-themed subtree; capturing `UnaTheme.of(context)` at push time freezes open
  dialogs and sheets in the old theme across a light/dark switch.
- **Private field promotion is per library.** Two classes in one file with a
  same-named private field, one of them non-final, disable promotion of both
  (`TimeOfDay._period` broke when the controller gained a `_period`).
- Keep NUL bytes in source escaped (`\u0000`): a literal one (there was
  one in a cache key in `calendar.dart`) makes `grep` treat the file as
  binary and silently skip it.
- **A fully transparent `ColoredBox` still hit-tests as opaque.** The
  dialog route's barrier-blur layer uses one for its `BackdropFilter`'s
  extent and needs its `IgnorePointer`, or barrier dismissal is dead for
  every dialog and sheet.

## Testing

- **Every golden is `await expectLater(...)`.** `matchesGoldenFile` is
  asynchronous; inside a plain `expect` a mismatch is never reported (52 of
  58 goldens once went stale that way). `test/goldens_are_awaited_test.dart`
  fails on an unawaited one.
- **Goldens are Linux-only.** They are generated by the `update-goldens`
  workflow (`gh workflow run update-goldens.yml --ref <branch>`, then
  `gh run download <id> -n updated-goldens` and copy `test/` over).
  `test/flutter_test_config.dart` (through `golden_config_io.dart`, behind
  a conditional import so the Chrome tests compile) skips comparison off
  Linux — macOS differs by several percent — and makes `--update-goldens`
  a no-op there, so macOS pixels are never committed.
  `UNA_COMPARE_GOLDENS=1` forces comparison; `UNA_SKIP_GOLDENS=1` skips
  it on Linux too (the minimum-Flutter CI job).
- Prefer asserting resolved *theme values* over pixels. For anything with
  modes (menu colour × finish × accent × brightness) walk the whole matrix
  in one test and assert luminance contrast; that found a collision
  (light + inverted + bold) that reasoning about cases had missed twice.
- **A `FocusableActionDetector` only learns of the highlight mode from a
  change notification**, and a merely *connected* test mouse changes
  `FocusManager.highlightMode` without one. A test that mixes mouse and
  Tab, or checks a ring after a mouse tap (see `FocusVisibility` under
  "Pressing"), calls `useTraditionalHighlights()` first.
- `pumpAndSettle` hangs on anything with `UnaSkeleton` or `UnaSpinner`, and on a
  `UnaStreamingText` still expecting text; pump fixed frames.
- **Popovers in tests.** The entrance starts a frame or two after `open()`
  (see "Motion") and takes about 290 ms; the content takes taps from its
  first visible frame but under a scale transform, so pump ~12 × 50 ms
  before tapping an option, and pick options near the top of the list
  (ones below the scroll fold are found but not tappable).
- **An overflow is reported once per render object.** A test that checks
  "nothing overflows" at several window sizes or text scales pumps a fresh
  tree for each (`pumpWidget(const SizedBox.shrink())` in between); pumped
  over the same tree, every size after the first passes whatever it does.
- **Under the fake clock, do not `await` the `close()` of a
  `StreamController` a mounted widget listens to**: the done event is only
  delivered by the next pump, the future never completes and the test hangs
  instead of failing. `unawaited(chunks.close())`, then pump. A stand-in
  stream is a `StreamController` driven by `Timer`s that `onCancel` cancels,
  not an `async*` around `Future.delayed`, whose pending delay outlives the
  listener.
- A controller started between two frames moves on the *second* pump: pump
  once before a timed pump when sampling. After a state change, pump the
  fade (200 ms) or spring (400 ms) before reading a colour or ring.
- An overlay's element hangs under its anchor (a board's lifted copy under
  the board), so with the anchor off stage a default finder calls a menu
  on screen "gone": use `skipOffstage: false`.
- Example tests set `GoogleFonts.config.allowRuntimeFetching = false`; the
  resulting log lines are noise, not failures.
- **Tests run as Android by default**, so every scrollable has the stretch
  overscroll's aligned `Transform` around it, which a `Transform` finder or
  a measurement after an overscroll finds first.
- `tester.tap` is a touch (haptics, press-as-hover) unless given
  `kind: PointerDeviceKind.mouse`. `UnaApp` picks the phone form factor
  from the narrow default test window unless `formFactor:` is passed. One
  `pump(Duration(seconds: 5))` advances one frame, not five seconds of
  frames. `find.text` also matches what is typed in a text field.
- A widget test that opens a `UnaCalendar` under a non-default locale first
  runs `await tester.runAsync(() => initializeDateFormatting('en_GB'))`;
  `DateFormat.localeExists` throws while no symbols are loaded.
- **A render harness restores `FlutterError.onError` in a `finally`**, or
  a step that throws leaves it replaced and the test hangs instead of
  failing.
- An example test scrolls before it taps (`Scrollable.ensureVisible(element,
  alignment: .5)`, `openPage` in `example/test/app_shell_test.dart`): pages
  and the sidebar are long, and a page added above pushes others below the
  fold.
- A modal sheet is the whole route, so `find.byType(UnaSheet)` is the page;
  with one detent its handle has no "Resize" semantics (find it by
  `'${w.runtimeType}' == '_SheetHandle'`).
- **`Transform.scale` in a test:** `getMaxScaleOnAxis` reads 1; read
  `storage[0]`.

## Build and CI

- Component themes are generated: `dart run build_runner build
  --delete-conflicting-outputs` after touching anything under
  `lib/src/theme/**`. The generated `*.g.theme.dart` files are committed.
- i18n uses slang's **legacy** builder — regenerate with `dart run slang`, not
  `build_runner`. Only `lib/src/i18n/en.i18n.yaml` needs editing; other locales
  inherit from English.
- **Nothing under `lib/` may import `material.dart`, `cupertino.dart` or the
  package's own barrel** — `lib/material.dart` (the opt-in interop library)
  is the only exemption, and both `.github/workflows/check-imports.yaml` and
  `test/src/material_interop_test.dart` enforce it. The one other exception
  is `lib/src/liquid_glass/`, which alone imports `liquid_glass_widgets`
  and the SDK's `cupertino.dart` (see "Liquid Glass"); Flutter is moving
  both out of the SDK (`material_ui`/`cupertino_ui`). So `UnaApp` has its
  own `UnaThemeMode`, `UnaPageRoute` and scroll behaviour, `DefaultStyles`
  sets the root icon theme and selection colours, and `UnaSpinner` is a
  `CustomPainter`. Material widgets in an app need a `UnaMaterial` (theme
  + transparent `Material` + localizations); the example wraps its whole
  app in one.
- **The public surface is pinned.** `test/public_api_test.dart` compares
  every name `lib/una.dart` exports with `test/public_api.txt`; a change
  means rerunning with `UNA_UPDATE_PUBLIC_API=1 flutter test
  test/public_api_test.dart` and reading the diff before committing. A
  type used only in its own file is private; one used across `lib/` but
  not meant for apps is hidden in the barrel or `@internal`
  (`EntranceSpec`, `OverlayEntrance`, `SurfacePainter`, `PickerHost`, …),
  hidden rather than private when tests reach it through `src/`
  (`SelectState`, `PanelInfo`, `ResizeResult`). Every `*FormFieldState` is
  private; tests use `UnaFormFieldState<F, T>`.
- `test/readme_snippet_test.dart` and `example/test/example_md_test.dart` hold
  verbatim copies of the README and `example/example.md` snippets and check
  they still match.
- **The README's images are composed by a script, from scenes and from
  captures.** `flutter test scripts/readme_images/readme_images_test.dart`
  (`--name hero` for one) builds each scene in
  `scripts/readme_images/scenes/` (the package only, Geist vendored there,
  real Phosphor fonts) and encodes `doc/images/<name>.webp` with `cwebp`
  (`brew install webp`); `hero` is also copied to `assets/screenshot.webp`
  for pub.dev. The component wall and the themes grid are widgets
  (`components.dart`, `themes.dart`). Everything showing a demo app or the
  component library (`captures.dart`) is a frame drawn around a capture of
  the running app, kept in `scripts/readme_images/captures/` (WebP): the
  phones are `xcrun simctl io booted screenshot` of the iPhone simulator
  (real Liquid Glass, status bar overridden to 9:41), the desktop windows
  a `RepaintBoundary.toImage` at 2× of a 1440 × 900 macOS debug build, and
  the component library a headless Chrome screenshot of a local web build
  (`--virtual-time-budget`, or the frame is blank). The demo apps have no
  `ios/` or `macos/` runners: capture from a scratch copy with
  `flutter create --platforms=ios,macos .` run in it, never in the app.
  Una Banking counts its dates back from today, so pin `DateTime.now()` in
  the copy to late in a month or its charts are empty. Regenerate the
  images when the look changes and look at every one before committing.
  The README links them by absolute `raw.githubusercontent.com` URL on
  `main` (pub.dev does not resolve relative images); `.pubignore` keeps
  `doc/` out of the package.
- **The repositories are in the `serverpod` organisation** (`una` and the
  five demo apps, see "The demo apps"). Each has its own custom domain
  (set in its Pages settings; `unakit.dev` and `serverpod.dev` are
  verified for the organisation): the docs are <https://una.serverpod.dev/>
  (DNS in Serverpod's Google Cloud DNS), an app
  `https://<name>.unakit.dev/` (`social`, `cowork`, …; DNS at name.com),
  never `docs.serverpod.dev` or `serverpod.github.io`, which redirect. The
  bare `unakit.dev` (and `www.`), the docs' old address, is
  `serverpod/unakit-redirect`, a Pages site whose every page sends the
  browser on to the same path on `una.serverpod.dev`. With a
  custom domain `configure-pages` reports an empty base path, so every
  Pages build is `--base-href /`. After a domain or base-href change,
  Pages' edge can keep serving the old `index.html` for some minutes, per
  encoding (check with `curl -H 'Accept-Encoding: gzip' --compressed`);
  a stale one asks for the old paths and 404s.
- Releases are manual: bump `pubspec.yaml` + `CHANGELOG.md` on main.
  Nothing tags or publishes on its own (shad's release and publish
  workflows went with the fork).
- Verify with: `flutter analyze` and `flutter test` at the root, then the same
  in `example/` (`--timeout 120s`: the example suite has slow tests) and in
  `packages/una_markdown/`, then
  `find test -name '*_web_test.dart' | xargs flutter test --platform
  chrome`, `dart format --set-exit-if-changed lib test example/lib
  example/test packages/una_markdown`, `flutter pub publish --dry-run` and
  `scripts/publish_una_markdown.sh --dry-run`, and the root analyze and
  tests again on Flutter 3.47.3. The example consumes
  the package through the public barrel, so it catches export breakage that
  the root analyzer does not.
- **The Flutter floor is 3.47.3 (Dart 3.13.3)**; only `una_markdown`
  needs 3.50 (see "Markdown"). Before depending on a recent widgets-layer
  API (`SemanticsRole`, `flagsCollection`, `Matrix4.translateByDouble`,
  `RawMenuAnchor`, `Expansible`) check that it exists there; the
  minimum-Flutter CI job, on exactly 3.47.3, fails otherwise. A local
  3.47.3 is a clone of the Flutter checkout at the tag (`git clone
  --branch 3.47.3 <flutter checkout> <dir>`, then `<dir>/bin/flutter`). What
  3.47 lacks, and what una does instead:
  - `MediaQueryData.reduceMotion` (3.50): `motionReducedOf`
    (`lib/src/utils/reduce_motion.dart`) reads the platform's flag, and
    `ReduceMotionListener` in `UnaApp` rebuilds its readers when it
    changes. An app's `MediaQuery(reduceMotion:)` is not seen; tests set
    `tester.platformDispatcher.accessibilityFeaturesTestValue`.
  - `FocusScope.maybeOf`, and `ScrollCacheExtent` from `widgets.dart` (it
    is in `rendering.dart`).
  - Directional focus keeps its history across a focus request until 3.50
    (flutter/flutter#187957), so the arrows reversed go back to a row
    they remember: a menu forgets it (`invalidateScopeData`) when a
    submenu hands the focus back to its row.
  - flutter_test checks the painting debug flags *before* the tear-downs:
    a test with real shadows is a `testWidgetsWithShadows`
    (`test/real_shadows.dart`), never `debugDisableShadows` reset in an
    `addTearDown`.
  - Its analyzer reports infos the latest does not
    (`avoid_redundant_argument_values`, `unnecessary_ignore` for
    deprecations that came later), so that job runs `--no-fatal-infos`.
- `example/macos/` is gitignored, so changes there (e.g. the
  `com.apple.security.network.client` entitlement that `google_fonts` needs)
  will not commit.

## Performance

The rules below were found by measuring a whole app on the default look
(backdrop filters, save layers, shape clips, builds and paints per scroll
frame, at rest and across a theme switch, and frame times in a browser).
That harness (`test/perf_structure_test.dart`, `test/perf_support.dart`,
`test_driver/perf.dart` with its `finessePerf` console object) exists only
in the legacy Demo app (`/Users/viktor/Projects/finesse_demo`), which still
depends on the pre-rename package; none of the five demo apps has one. Until
one does, measure a change that could move these numbers by hand in a demo
app built against a local checkout. The browser must be *showing* (a hidden
pane runs animation at 1 Hz), and `FrameTiming.raster` on the web ends when
commands reach the GPU, so GPU-bound work does not show in it.

- **iOS 27 Safari runs a page served over plain http without the JIT**
  (WebKit bug 324968, intended): JavaScript and WebAssembly are
  interpreted, and a Flutter build on the LAN measures five to twenty
  times too slow on an iPhone. Measure a phone only over https, or with
  Safari's Enhanced Security Heuristics feature flag off.
- **A clip the size of a shadow is the most expensive thing here**: for
  "everything outside this rounded box" Skia on the web rasterises a mask
  on the CPU and re-uploads it every frame the surface moves.
  `paintOuterShadows` (`lib/src/utils/shadow.dart`) clips by the bounding
  rectangle (`ClipOp.difference`) plus four corner slivers, and not at all
  under an opaque fill (a colour or all-opaque gradient); other shapes keep
  the per-contour even-odd clip. Do not replace it with one `clipPath`
  (`shadow_test.dart` counts the clips). A shadow only ever shown over an
  opaque surface may be a plain `boxShadow` (the Liquid Glass slider
  thumb's).
- **Counting clips**: walk the painted render tree for
  `RenderClipPath`/`RRect`/`Oval` and name each by its creator's ancestors.
  Measured so (November 2026) the remaining ones are justified (card
  content clips, shadow slivers, avatars, the bars' backdrop clip); a
  `UnaAvatarGroup` tells its first `UnaAvatar` not to clip again
  (`AvatarGroupClip`).
- **Images develop in through `UnaRevealImage`**: one `ColorFiltered` over the
  placeholder while it plays, the bare `RawImage` after; a cached picture
  (`wasSynchronouslyLoaded`) gets no reveal, so an app precaches what comes
  next.
- **Cards do not blur.** `cardBlur` is false in every style: a backdrop
  filter per card is paid every frame. Bars, popovers, menus, tooltips,
  toasts and floating `UnaGlass` are the glass; glass in scrolling content or
  on a flat fill is `UnaGlass(frosted: false)`, and a label on a photograph a
  plain scrim. Opt in with `StyleTokens.fluid.copyWith(cardBlur: true)` or
  `UnaCardTheme(blur: …)`. The navigation rail likewise is translucent but not
  frosted unless `UnaNavigationRailTheme(blur:)`.
- **A scrolling page is a layer, and so is a card.** `UnaPageContainer` and
  `UnaCard` each add a `RepaintBoundary`: a scroll paints nothing, and an
  animation on the page repaints the page's own few boxes. A hand-rolled
  `SingleChildScrollView` page needs the boundary itself. A real feed is a
  lazy list.
- **A theme is switched, not interpolated.** `UnaApp` uses
  `UnaCrossFadeTheme` (`lib/src/theme/cross_fade_theme.dart`): one build under
  the new theme, the previous frame faded out over it as a picture, timed
  from the frame after the rebuild (`UnaAnimatedTheme` rebuilds the app on
  every frame of the lerp). Because of that, an implicit animation must not
  chase a theme change: `AnimatedColorBuilder` and `AnimatedFill` jump when
  the theme did (`UnaThemeChange`), and `UnaMaterial` does not animate its
  text style. See "Theme equality is load-bearing".
- **Something that never stops is painted, not built**, in a layer of its own
  (`UnaTypingIndicator`). Nothing may be built or scheduled on a screen at rest.
- **Never `GoogleFonts.getFont(name)` or `asMap()`**: either keeps all 1,700
  families in the app (8.5 MB of JavaScript). Name the method
  (`GoogleFonts.inter`); `EditorFont.builder` is a tear-off per font.
- **An icon font with no glyph in use is bundled whole**, not shrunk to
  nothing. `PhosphorFontAnchor` (`lib/src/icons/phosphor_font_anchor.dart`),
  under every `UnaTheme`, names one glyph of each family, each in an
  expression at the call site (the tree-shaker cannot see a constant list
  or a parameter default). A seventh family needs adding there
  (`phosphor_font_anchor_test.dart`). Verified on the web only.
- `--wasm` was measured and not adopted: without cross-origin isolation
  (GitHub Pages cannot provide it) skwasm rasterises on the main thread.
- **A pinned bar is its own layer.** `UnaSliverAppBar`'s box is a
  `RepaintBoundary`; without it a collapsed bar repaints its toolbar on
  every scroll frame (a phone profile page went from fewer than 4 paints
  per frame to 16). No test in this repo holds it.

## Pressing: `Pressable`, buttons, gestures

- **One primitive.** Everything pressed — `UnaButton`, `UnaIconButton`,
  `UnaToggle`, `UnaFloatingActionButton`, `UnaChip`, `UnaListTile`, `UnaCard(onTap:)`,
  the bars' destinations — is a `Pressable`: press scale, hover from a
  `MouseRegion`, a focus ring that shows only when it should, state fills
  through `AnimatedFill`, Enter/Space activation. A button's look is its
  variant's `UnaButtonTheme` with the caller's `style:` merged over it (a
  `UnaToggleTheme` for a toggle, a `UnaContextMenuTheme` for a `UnaMenuItem`); the
  widgets have no colour, size or decoration parameters. `UnaCard`, `UnaDialog`
  and `UnaSheet` are styled the same way (`style: UnaCardTheme(...)`, even for a
  card's `padding`); what they show and do stay parameters.
- **A `UnaButton` or `UnaIconButton` with no `onPressed`, no `onLongPress` and
  not `loading` is disabled** (dimmed by `UnaThemeData.disabledOpacity`, no
  Tab stop, hover or click cursor), as is a `UnaToggle`, `UnaChip`, `UnaListTile` or
  FAB with no callback. A control that must stay a Tab stop with nothing
  to do (a `UnaPagination`'s current page) passes a no-op callback.
- **Rarer gestures are a `UnaGestureDetector` around the control**
  (double tap, secondary tap, long-press phases, pan). The control keeps
  its own tap, so a second `onTap`/`onTapDown` there loses the arena (its
  `onTapDown` fires ~100 ms late); use a `Listener` to hear every
  pointer-down — a menu row does, since its tap comes on pointer-up, after
  a tap outside has closed the menu. `UnaGestureDetector` also stands a
  press in for hover on a device with none; select options, command
  items, the accordion and the sidebar rely on it.
- **`Pressable(semanticContainer: true)`** makes the region one node
  (`UnaButton`, `UnaIconButton`, `UnaToggle`, the FAB), so text beside a button is
  not merged into its name; the default stays false so a `MergeSemantics`
  or custom actions around a tile still reach it. A loading button is
  announced as "Loading" and disabled (Flutter has no busy flag). A
  `semanticLabel` excludes the *content's* semantics only: excluding at the
  outer `Semantics` also drops the tap and focus actions.
- **A click does not make focus show.** `FocusVisibility`
  (`lib/src/utils/focus_visibility.dart`, internal, installed by
  `Pressable`) sets the highlight strategy to touch on a pointer down and
  back to automatic on a key that is not a modifier, as CSS's
  `:focus-visible` does, and leaves a strategy an app set alone. A control
  built on `Focusable` rather than `Pressable` (a select's trigger,
  checkbox, radio, switch, slider, sidebar row) passes `visibleOnly: true`
  for the same rule; only text fields show focus after a click.
- **Hover comes from a `MouseRegion`**, not from
  `FocusableActionDetector`'s highlight callback, which only fires in the
  traditional highlight mode.
- **`Pressable(enabled: true)` with no callbacks** keeps the region
  focusable and hoverable and announces it as not pressable: that is how
  a loading button keeps the focus. `disabled` and `selected` reach an
  external `statesController` a frame late, after the build, because its
  listeners may be anywhere in the tree.
- **On the web, Enter and numpad Enter are `ButtonActivateIntent` and
  Space is `ActivateIntent`**; a control that answers only the second
  does not activate on Enter in Chrome. `Pressable` answers both, and
  `lib/src/utils/activation_keys.dart` is shared by everything else that
  activates (checkbox, radio, switch, accordion trigger);
  `test/src/raw_components/keyboard_activation_test.dart` and its web twin.
- `Disabled` excludes the focus as well as pointers, and keeps both of its
  wrappers in the tree either way.

## Accessibility

The library was reviewed against the WAI-ARIA patterns and WCAG 2.2 AA;
these are the rules that came out of it.

- **A control is one node with its name.** A `Semantics(label:)` *around*
  a control is a separate parent node and names nothing; the label goes
  on the control's own node (`semanticLabel` parameters) or a
  `MergeSemantics` joins label and control (checkbox, switch, radio,
  their tiles, the data table's checkboxes).
- **A field takes its form label** from the `InputDecoratorScope` its
  `InputDecorator` provides (`UnaTextField`, `UnaOtpField`, `UnaTimeField`); the
  painted copies leave the semantics tree only once something has read
  them. An overlay starts an `InputDecoratorScope.none`.
- **A composite is one Tab stop walked with the arrows**: tab lists,
  radio groups, toggle groups, chip groups and the calendar's day grid
  (roving: `skipTraversal` set on each node, not `ExcludeFocusTraversal`,
  whose inherited skip sticks to a plain `Focus`).
- **Something that changes out of focus is announced**
  (`SemanticsService.sendAnnouncement`): an autocomplete, tag field or
  command palette highlight ("label, n of m"), a result count, a month
  turned by a button, a form error, a chat message (`announcementOf`).
- **Hidden is hidden from focus too.** `ExcludeSemantics` alone leaves
  Tab stops behind (a closed collapsible or offcanvas sidebar, a leaving
  chat message, a collapsed panel); exclude focus with it.
- **Targets are 24 × 24 at least** (44 on a phone for close buttons):
  `HitArea`/`HitSlop` grow the hit area without moving layout.

## Haptics

Every tick goes through `Haptics` (`lib/src/utils/haptics.dart`):
`Haptics.selection(context)` for a selection changing under the finger (a
wheel row, a slider stop, a segment, a detent) and
`Haptics.impact(context, HapticImpact.medium)` for something that
happened once (picked up, dropped, armed). Nothing else under `lib/` calls
`HapticFeedback`. It fires on Android and iOS only, `UnaThemeData(haptics:
false)` switches it off for a subtree, and it is silent under `flutter
test` unless `Haptics.debugEnabledInTests` is set (and put back). It does
not look at the pointer: a control also driven by a mouse or a keyboard
ticks only for a finger's changes, as the board and the wheel do.

## Screen structure

- **`UnaScaffold` lays its bars over the body** and gives the body a
  `MediaQuery` whose padding includes them, so a translucent bar shows the
  page and a `ListView`, `SafeArea` or `UnaPageContainer` insets itself.
  Every slot is measured in one `CustomMultiChildLayout`, the insets
  riding to the body on `_BodyConstraints` — nothing may replace that
  constraints object between delegate and body — so a bar of any height
  is exact from the first frame. With `resizeToAvoidBottomInset` the body
  ends at the keyboard and sees no `viewInsets`; footer, bottom sheet and
  FAB ride up.
- **`OverlayInsets`** is how floating things clear the bars: a scaffold on
  stage reports how much of each screen edge it reaches its bars cover,
  from the screen edge (the reader subtracts safe area or keyboard). The
  `UnaToaster` is an `OverlayInsetsScope`, following the bottom inset only.
- **A drawer's place is linear in the route's animation value.**
  `animateWith` ends *completed* even heading to 0, so closing uses
  `animateBack`. The edge-drag preview is drawn in the navigator's
  overlay, not as a route: pushing a route cancels every pointer that is
  down, the dragging finger included, so the route is pushed when the
  finger lets go, starting where the preview was (`scaffold_drawer.dart`).
- **An open drawer is swiped shut from anywhere, with any pointer**
  (`_DrawerGestures`): a `Listener` around the whole route's slide (built
  in `buildTransitions`, outside the `_DrawerSlide`, so the scrim drags too
  and anything in the drawer that drags sideways is asked first) feeds one
  `SwipeAwayRecognizer` (`lib/src/utils/swipe_away.dart`, shared with the
  page route's back swipe), towards the drawer's edge only. **A mouse's
  drag slop is one pixel**, which a click on a row rarely stays within, so
  it takes a `mouseSlop` (the touch slop), on a side `UnaSheet` too. A
  browser's trackpad swipe is scroll signals with no down or up:
  `ScrollSwipe` (same file) starts on a clearly sideways scroll, registers
  every event with the `PointerSignalResolver` so the browser does not go
  back through its history, and lets go 120 ms after the scrolling stops.
  Opening from the edge stays a finger's. A side sheet with one size uses
  the same recognizer and `ScrollSwipe`; its scrim does not drag.
- The FAB travels when its corner moves (a footer appears, the bar goes)
  and follows rigidly when the window or the keyboard is moving it, or
  when it grows from its corner.
- **A large bar's `background` is the app's, whole.** Any widget, laid
  behind the toolbar and the titles and painted as it is: the bar adds no
  ground under the titles and no gradient under the buttons (a
  `_TitleScrim` of the page colour and a top gradient were built and taken
  out), so a title on a photograph gets its ground from a gradient in the
  background itself. It scrolls away with the page, point for point, in
  every material: under the toolbar and on once the bar has collapsed
  (`_BarScroll.past`, which a pinned bar is told until the picture has
  gone), with no parallax, no fade and no picture kept behind the
  collapsed toolbar. Pulled down, it grows from the top to cover
  (`app_bar_surface_test.dart` holds it on both materials). Over a
  picture a bar that is not glass puts its buttons on outline discs, and
  keeps them once it has collapsed. The
  titles have `gapMd` over them and `gapXl` under.
- **`UnaSliverAppBar(overlapsContent:)` is a sliver with no extent**: the
  next sliver starts under the bar, which still pins, floats or scrolls
  away by the viewport's offset. Only the plain bar: a large one
  collapses by its extent.
- **A sliver bar's scroll edge is a part of the bar, as tall as the
  collapsed bar** (`_BarSlot.edge`; an app's `surfaceBuilder` widget is
  in the same slot), with the bar's clip reaching the overhang for the
  edge; a
  `Positioned.fill` over the expanded box is cut on a line once
  collapsed. Never keep a picture behind a collapsed toolbar (a
  `pinBackground` option was removed: grey slab or nothing to stand on).
- **A scroll-driven bar is written at layout and read at paint**
  (`UnaAppBarSurfaceBehavior.whenScrolled`, `UnaSliverAppBar`): its listeners are
  render objects, never builders (an app's `surfaceBuilder` is built in
  layout; see "Liquid Glass"). A header's semantics merge into the
  bar's container unless the heading is a container itself.
- A `UnaAppBar` with no `leading` shows the back, close or menu button that
  applies (`automaticallyImplyLeading`), and with no `actions` over a
  scaffold that has an `endDrawer` the button that opens it
  (`automaticallyImplyActions`, `impliedActions()` in `app_bar_layout.dart`).
- **A `ListView` with no padding strips the vertical `MediaQuery` padding**
  for its children, so a widget inside that needs the bars' insets reads
  them at `Scrollable.maybeOf(context, axis:)`'s context (as `UnaTextField`'s
  default `scrollPadding` does).

### Routes, tabs, navigation

- **`UnaPageRoute`'s back gesture drives the route's own controller.**
  The swipe is iOS 26's: from anywhere on the page, through a `Listener`
  around the whole page, so anything that drags sideways is deeper and
  asked first; a 20-point start-edge strip on top registers first and
  beats a scroller under it. Both are `SwipeAwayRecognizer`s (see the
  drawer above), which accept only towards leaving and only past the slop
  (alone in the arena a drag recognizer otherwise wins at pointer-down and
  starts a Hero flight on every tap). A Mac's mouse drags from the strip
  only; trackpads as for the drawer. The page below moves on the linear
  secondary animation. **In Safari on an iPhone the screen edge is the
  browser's history swipe**, which nothing stops and which Safari animates
  before telling the page (`popstate` with `hasUAVisualTransition`).
  `BrowserBack` (`lib/src/utils/browser_back/`, internal) hears it in the
  capture phase: a page the history pops within a second leaves at once
  (`UnaPageRoute.didPop` zeroes the controller *before* the pop), the
  page's own swipe under way gives way (`_browserWentBack`), and when the
  page's swipe has already popped, the engine's `popRoute` for the same
  back is swallowed by `BrowserBack.observer` — which is why `UnaApp`
  registers it before `WidgetsApp`'s (observers are asked in order).
  Android's predictive back does not go through
  `TransitionRoute.handle*BackGesture`: the route has its own
  `_pullController` and makes its first overlay entry non-opaque while
  the page below shows. The swipe owns the edge whenever the route can
  pop; a drawer's edge drag only when it cannot, and `UnaSwipeActions` leaves
  the first 20 points to it then. `backGesture: false` turns it off.
- **`UnaScrollBehavior` stretches on Android** (see "Testing" for what
  that does to finders).
- **One tab list.** `UnaTabBar<T>`, `UnaTabs<T>` (a tab bar over content) and
  `UnaSegmentedControl<T>` all build the internal `TabList` (`tab_list.dart`);
  `UnaTab` is a data class. The list is one Tab stop (the others
  `skipTraversal`), and the arrows move the selection.
  `SemanticsRole.tabBar` throws on a direct child that is not a tab, so a
  tooltip goes inside the tab's `MergeSemantics`. A controlled `UnaTabs`/
  `UnaTabBar` selects a tab only once the parent's value names it, and **with
  a `value` and no `onChanged` (nor a `controller`) it is inert**.
- **`TabPages` is not a `PageView`**: one render object with the hidden
  pages off stage; a page's builder context sits under the
  `TickerMode`/`Visibility`. `UnaTabsController<T>` is shared by a `UnaTabBar`
  and a `UnaTabBarView`.
- **`UnaNavigationScaffold` is a `UnaScaffold` whose navigation follows the
  form factor**: `layout:` (`UnaNavigationLayout.auto`, `bottomBar`, `topBar`,
  `rail`). It passes `UnaScaffold`'s own slots through (`drawer`,
  `endDrawer`, `floatingActionButton`, `banner`, `footer`, `bottomSheet`,
  …), so it is never wrapped in a second scaffold. `showBottomBar: false`
  hides the bottom bar for a screen that needs the whole height;
  `bottomBarBuilder` must return the bar inside the same wrappers on every
  page, or it loses its state. The rail is part of the body and is not
  exported (it would be a second `UnaSidebar`); `UnaNavigationRailTheme` styles
  it. `BottomBarSurface` is the one surface of the bottom bar and
  `UnaToolbar`.
- `UnaListDetailLayout` on a phone is a nested `Navigator` under a
  `NavigatorPopHandler(enabled: detail != null)`.

## The keyboard

Two jobs, each done once: **room** (the screen ends at the keyboard) and
**reveal** (the field being typed in is scrolled into what is left). The
skill's `guides/keyboard.md` is the app-side story.

- **Room is the frame's, and whoever makes it removes the inset.**
  `UnaScaffold` (body and bottom slots), `_SheetInsets`, `UnaDialog`,
  `UnaSidebarScaffold` and `KeyboardAvoider` each end what they hold at the
  keyboard and hand it a `MediaQuery` with `viewInsets.bottom` 0, or the
  next one in makes room again (a dialog did not, until it was found).
- **Follow the keyboard rigidly.** The platform animates the inset frame
  by frame. A sheet eased after it (`AnimatedPadding`, 200 ms) was still
  shrinking when the keyboard had stopped, which is the last a focused
  field hears of it: the field showed itself, then the sheet closed over
  it. Nothing that makes room animates.
- **Reveal is the editable text's, widened.** `EditableText` asks
  `showOnScreen` for its caret with `scrollPadding` around it (ours takes
  in the bars: `_defaultScrollPadding`). `RevealField`
  (`lib/src/utils/field_reveal.dart`, internal) rewrites the request to
  the largest `FieldBounds` around it that fits in the nearest viewport
  with the same padding: `UnaTextField` marks its own box and
  `InputDecorator` the label, control, description and error. Taller than
  the view (a long text area), the caret's request is kept, since a view
  asked for more than it can show shows one end, not the caret's. It
  stands **outside the field's own `SingleChildScrollView`**: that
  viewport answers first, and the walk up stops at the first viewport.
- **An overlay's screen ends at the keyboard**
  (`PositionDelegate.bottomInset`: the fallback chain, the shift and the
  constraints; `_PointPositionDelegate`; `_AnchorRectLayout`'s padding).
  The inset is the **overlay's** (`OverlayPortal` gives its child the
  overlay's `viewInsets` since Flutter 3.50; `_keyboardOver` reads the
  same without a dependency), not the anchor's, which under a scaffold is
  0. A showing `Portal` observes the window's metrics, only while showing:
  the overlay's `MediaQuery` is not its own dependency.
- **A drag lets the keyboard go on Android, iOS and Fuchsia**
  (`UnaScrollBehavior.getKeyboardDismissBehavior`), through Flutter's own
  listener in every `ScrollView`, which answers to **any** scroll
  notification from below, whatever its depth. So what must keep the
  keyboard keeps its scroll notifications to itself: a text field (its
  inner scroll view is `manual` too) and a `Portal`'s overlay (a
  `ScrollConfiguration` copy that says `manual`, an absorbing
  `NotificationListener`, and a `ScrollNotificationObserver` of its own so
  that a popover opened from inside one still follows its anchor).
- **The debug check** (`KeyboardCoverCheck`, internal, in debug builds
  around every `UnaTextField`) reads the *view's* insets, since a scaffold
  body's `MediaQuery` says 0, looks 500 ms after the keyboard last moved,
  and starts no timer without a keyboard, so no test is left with one. It
  is a `debugPrint`, not a reported error: it is a heuristic.
- **Tests give the view its insets**
  (`tester.view.viewInsets = FakeViewPadding(bottom: …)`, physical
  pixels), not a `MediaQuery`: `EditableText` and `Portal` hear
  `didChangeMetrics`. `test/src/components/keyboard_test.dart`;
  `test/skill_keyboard_recipe_test.dart` holds the guide's helper verbatim
  and fails when the two differ.
- Checked in the iOS 27.2 Simulator, natively and in Safari (which reports
  its keyboard, the bar over it included, as `viewInsets`). Android Chrome
  is unchecked. `TextInputAction` and `TextInputType` are not exported by
  `widgets.dart`: app code imports `services.dart`.
- **A scroll view of our own takes the `MediaQuery` padding itself.** A
  `CustomScrollView` does not, unlike a `BoxScrollView`: `UnaChatList`
  hid its newest message behind a scaffold's `footer` and its oldest
  behind the bar until it added the vertical padding to its own (and took
  it off for its messages). An explicit `padding` replaces that, as a
  `ListView`'s does. The audit of the demo apps found it.
- **A demo app is only "tested against the local una" after `flutter pub
  get` in it.** With a lock made against git its package config still
  points at the pub cache, whatever `pubspec_overrides.yaml` says; a
  green suite then says nothing about this checkout (and the lock that
  `pub get` rewrites must not be committed there).
- **A sheet's and a dialog's scroll view does not clip; a `MarginClip`
  around it does** (`lib/src/utils/margin_clip.dart`, internal). Their
  padding is around the scroll view, so its box is as wide as the content,
  and once the content overflows (over a keyboard, mostly) a scroll view's
  own clip cut a field's focus ring off at both sides, over the first field
  and under the last. The clip is the box grown to the surface's edges at
  the sides and by `style.ringWidth` over and under
  (`scroll_ring_clip_test.dart` reads the pixels).
- **Safari on an iPhone zooms the page for an input under 16 pixels, and
  Flutter's hidden input has the field's font size**. Since
  Flutter 3.47 the engine's viewport allows zoom (`maximum-scale=5.0`), so
  it happens (flutter/flutter#196959) — but only sometimes: the engine
  focuses with `preventScroll`, for which WebKit neither scrolls nor zooms
  (`-[WKContentView _zoomToRevealFocusedElement]`). A focus that was not
  the user's (an `autofocus`, a focus after a route opened or a message was
  sent) gets no keyboard, and the next tap on the field lands on the input
  itself: WebKit refocuses it its own way, and zooms to 16 / font size.
  **So a phone's field text is 16 in every style** (`fluidMobile`, and
  `_derivedMobile`'s floor). **Do not force the input's size instead**: it
  was, with `.flt-text-editing { font-size: 16px !important }` for every
  field, and Safari lays out its *own* selection, handles and lens in that
  input, over Flutter's — at 16 over a 15-point field they drifted a few
  pixels apart per word, two selections showed and the lens lost the
  caret. The rule is left only as a fallback, while a `UnaTextField`
  under 16 has the focus (`preventTextInputZoom(this, fontSize)`, set in
  the field's focus listener, which runs before `EditableText`'s opens
  the connection). Not `maximum-scale=1` in an app's `index.html`: the
  engine replaces the viewport tag at start-up. To reproduce: focus a
  field from a `Timer`, then tap it (`text_input_zoom_web_test.dart`
  holds the rule; the zoom and the selection were checked in the
  Simulator's Safari).
- **Safari offers Paste only for a long press on the hidden input**, which
  the engine sizes to the `RenderEditable`, the line of text: on the
  field's padding the press reached the page, the input lost the focus
  and no callout came. A focused `UnaTextField` on an iOS browser grows it
  over its `Decorator` (`setTextInputHitArea`,
  `lib/src/utils/text_input_hit_area/`, internal; re-measured after each
  frame while focused, so nothing is scheduled at rest) with one
  `!important` rule: a transparent **border**, a negative margin and the
  transform origin moved to the text's corner, so the text stays put.
  Not padding: the engine places a pointer on the input from `offsetX`,
  which counts from the padding edge, and every touch moved by the inset.
  The whole field is also a `TextFieldTapRegion`, as Material's is: in a
  browser a touch outside the region unfocuses, padding included
  (`text_field_tap_region_test.dart`, `text_input_hit_area_web_test.dart`).
  The *first* long press on an unfocused field still gets no callout, in
  Material too: that one is Flutter's.
- **A field's default tap-region group is `EditableText`**, as
  Material's is: Flutter puts the selection handles and toolbar in that
  group, so with a group of the field's own a touch on a handle was a tap
  outside, and in a phone's browser the selection could not be dragged.
  A field that names its own `groupId` (autocomplete, tag field, a field
  under a popover) has Material's same limit.

## Overlays, sheets and pickers

- **One controller.** `UnaPopoverController` drives popovers, context menus,
  tooltips and hover cards: `isOpen`, `open()`, `close()`, `toggle()`,
  `setOpen`, and `openAt(Offset)` for a global point (`position` is it,
  null at the widget's own anchor). There is no separate tooltip or
  context-menu controller.
- **A sheet's presence is its route's animation.** `_SheetRoute` has a
  pass-through transition and the `UnaSheet` places itself; a dismissing drag
  drives the route's controller, created with `AnimationBehavior.preserve`
  (the default runs twenty times faster under reduced motion, and the
  durations given are already reduced). Size between detents is a
  separate `SpringController`, which `_goTo` must unsettle before changing
  the index. A drag that starts in the content is handed between sheet
  and scroll in `_SheetScrollPosition` (`applyUserOffset`/`goBallistic`).
  `UnaSheetDetent.content` lays the child out twice. `UnaSheet` is const, so its
  asserts may not read `detents.length`. `showUnaSheet`'s `builder` returns
  the `UnaSheet` (it may wrap it); `start`/`end` resolve against the opener's
  `Directionality`; the page gets loose constraints.
- **No x on a panel that can be dismissed otherwise** (a tap outside, a
  drag, a swipe or Escape): `UnaDialog.showCloseButton` and
  `UnaSheet.showCloseButton` default to false and are for a panel shown with
  `barrierDismissible: false` / `dismissible: false`. The apps follow it.
- **Pickers change presentation by form factor in one place**, the
  internal `PickerHost` (`picker.dart`): a popover on a desktop, a
  `PickerSheet` on a phone (Cancel/Clear/Done as one row in
  `UnaSheet.actions`; `PickerPresentation` overrides the choice). The builder
  runs again while the sheet leaves, so a "showing" flag guards it.
  `autofocus` inside a `UnaPopover(requestFocus: true)` never fires (the
  scope already has focus), hence `PickerFocusOnOpen`.
- **Picker triggers are fields.** `UnaDatePicker`, `UnaDateRangePicker` and
  `UnaTimePicker` look like a text field by default, as one button semantics
  node that opens from the keyboard; `variant:` (or the theme's
  `buttonVariant`) makes the trigger a button, and `size` applies to the
  button look only. A `UnaSelect`'s value takes the text field's style.
- **The wheel paints and does not lay out.** `RenderWheel` listens to the
  `ViewportOffset` and paints rows with a quantised alpha edge fade.
  `Scrollable` keeps the physics object it was first given, so the row
  extent goes through a holder. Anything laid out around the current value
  slides under the finger: `UnaDateWheelPicker` anchors its rows to the date
  it started from.
- A notifier changed in `didUpdateWidget` must not have listeners in
  another route (`_Selection.replaceDuringBuild` in `select.dart`).
- `Align(widthFactor:)` without `heightFactor: 1` grows to its parent's
  height; a `FittedBox(fit: BoxFit.scaleDown)` around a fixed-width
  `SizedBox` is how the calendar's month and the wheel group shrink.
- A key handler has to be **above** the node with the focus: a
  `Focus(onKeyEvent:, canRequestFocus: false, skipTraversal: true)` around
  the `FocusableActionDetector` or field.
- A `Semantics` with increase/decrease actions needs both `value` and
  `increasedValue`/`decreasedValue`.
- **A labelled part of a composite field is one node.** `UnaDateField` and
  `UnaTimeField` wrap each part in `MergeSemantics`; a `Semantics(label:)`
  above a `UnaTextField` merges into the parent instead and leaves the text
  field unnamed. `UnaDateField` borrows `UnaTimeFieldTheme`; its parts size to
  their placeholder letters ("MM", "TT", "JJJJ") as well as their digits,
  and the digits stay left-to-right in RTL while `leading`/`trailing` swap
  ends.
- `SemanticsRole.alert` and `status` may not be combined with
  `liveRegion: true`.

## Text input

- A list under a field keeps the focus in the field:
  `UnaPopover(requestFocus: false)` sharing the field's `groupId`, rows under
  `ExcludeFocus`, a highlighted index driven by the arrows, the highlight
  following the pointer on `onHover`, not `onEnter` (`UnaAutocomplete`).
- **In an `AutofillGroup` on the web, a field changed without the focus
  can be changed back.** The engine keeps an input per field, hears of no
  change to one that has no connection, and when the next field in the
  group takes the focus reads the old text there as the browser's
  autofill. `UnaOtpField` refuses such an echo in an input formatter
  (`isEcho`): the controller's listener reports an edit before `onChanged`
  runs, so there is too late.
- A text field's semantics node does not merge into an enclosing
  `Semantics`.
- `TextSelectionControls.getHandleSize` is told neither the handle type nor
  a context. A magnifier samples everything painted before it, so its
  shadow is a foreground `ShadowDecoration` painted after the lens. The
  selection toolbar's height is asked for outside its surface.
  `SelectedContent` is not exported by `widgets.dart`; `selection_area.dart`
  re-exports it.
- `UnaAutocomplete.debounce` applies only to a builder that returns a future.
  `UnaSearchField` clears on Escape and never unfocuses; pass
  `clearOnEscape: false` where Escape belongs to a panel.
- `UnaTagField`'s `Wrap` sits in `Align(heightFactor: 1)` so it fills a
  bounded width: a form field's column hands down loose constraints.
- **The card fields are one text field behind one formatter**
  (`card_fields.dart`: `UnaCardNumberField`, `UnaCardExpiryField`,
  `UnaCardCvcField`, the brand and the lengths from `UnaCardBrand.of`).
  `_DigitGroupFormatter` keeps the caret by counting the digits before
  it, and a deletion that took only a space or the slash takes the digit
  beside it too: the separator is written straight back otherwise, and
  `04/` can never be emptied. An expiry is null while it is half typed,
  and a null `value` leaves the text to the field, so its form field
  re-keys on a reset, as the date field's does. **No number runs past
  `maxLength`, 16 by default**, whatever its brand (a brand with fewer
  keeps its own; `UnaCardNumberField.lengthFor`): at ISO's 19 a number of
  no known brand ran on for most first digits, the placeholder's own
  `1234…` among them, and read as a field with no limit. A form that
  takes UnionPay's or Maestro's long numbers says `maxLength: 19`.
  Checked in the
  Simulator's Safari with taps on the on-screen keys: key events the
  tooling injects (`text`, `press_key`) are dropped for a moment after
  the focus moves, which looks like a lost digit after `onCompleted`
  moved it and is not one.

## Lists and rows

- **A section's hairline is painted by the row**, from layout offsets
  (`UnaListDividerAnchor`, parent-data offsets, not `getTransformTo`).
- A `UnaListTile` inside a `UnaListSectionScope` takes section padding and
  height, a square highlight, a darkening press and an inset focus ring;
  disabled dims its colours, never an `Opacity`. `UnaExpansionTile` re-scopes
  its rows so press fills meet the card's corners. `UnaSliverListSection` is
  the lazy one (`UnaLicensePage`).
- **The control tiles draw the real control** under `ExcludeSemantics`,
  `ExcludeFocus` and `IgnorePointer`; the tile is the one control (tests
  tap the title). A `UnaRadioListTile` takes only its `value` and asserts a
  `UnaRadioGroup` around it; the group takes a `child` (a `UnaListSection` of
  tiles) as well as `items`, whose vertical `Wrap` gives unbounded width.
- A swipe recognizer must refuse the directions it has no use for
  (`UnaSwipeActions` overrides `hasSufficientGlobalDistanceToAccept` with the
  signed distance, as `SwipeAwayRecognizer` does), or it takes every
  vertical scroll. A trackpad pan is not a pointer-down
  (`onPointerPanZoomStart`, `UnaRefreshIndicator`).
- `PageView.onPageChanged` fires for every page passed. An internal key
  is a private enum value, never a plain `ValueKey('row')`, which an app's
  own key can equal.
- **`UnaReorderableListView` is a `UnaBoard` over one bare column**, a `part` of
  the board library (`reorderable_list_view.dart`). Fix shared behaviour
  in `board_state.dart`; the list overrides it through hooks
  (`_ringsFocus`, `_moreItemActions`, its announcements). `.builder` needs
  `itemId`; `onReorder(from, to)` counts `to` after removal, like
  `UnaBoardMove.toIndex`.

## Toasts, button groups, the stepper

- **One `UnaToaster` around the navigator** (inside `UnaApp`'s `builder`, so
  toasts inherit what the builder does). `UnaToaster.of(context).show(UnaToast(...))`
  returns an id for `update`, `dismiss`, `dismissAll`. The stack is laid out
  once and every movement is a paint-time transform from springs
  (`RenderToastStack`); a toast past `maxVisible` is not painted,
  hit-tested or in the semantics tree. Removal happens from the fade
  controller's status listener; an exit uses `animateBack`. Each box is 8
  larger for its focus ring. No close button: every pointer kind swipes.
- Toasts are outside every route's focus scope: F6 (`UnaToaster.shortcut`)
  moves the focus to them (a toast with no control takes it itself, with
  `DismissShortcut` around its node so Escape reaches it), and leaving
  gives it back with `UnfocusDisposition.previouslyFocusedChild`. The
  48-point swipe threshold is measured after the pan slop. A status icon
  is moved towards the ink until 3:1 (`_toastIconColor`).
  `UnaToasterTheme.width` must stay finite (a `lerpDouble` of infinities is
  NaN). Never `await toaster.dismiss()` in a widget test.
- **Button groups.** `UnaButtonGroupScope.join` squares the inner corners, and
  a non-first child's leading side is width 0 with that width added to its
  padding (overlapping neighbours double a translucent hairline). The
  first control built under a child claims its place; the focused child
  is painted last. A replaced control is still mounted while its successor
  builds, so a claim is freed in the scope element's `removeDependent`
  (called by `Element.deactivate`), not by checking `mounted`.
- `UnaButton(loading:)` wraps the label only once it has been loading
  (`_hasLoaded`), so the label is not re-parented each time loading ends.
- `UnaStepper` draws two half-lines per connector on one spring, and builds
  only the current step's content, plus the closing one as an inert
  picture.

## The data table

`UnaTable` is the grid; `UnaDataTable` adds sorting, filtering, paging and
selection over a `UnaDataTableController<T>`. `UnaDataTableController.remote(
pageSize:, onPageRequested:, ...)` serves rows it does not hold: the
callback gets a `UnaDataTablePageRequest` and returns a `UnaDataTablePage`
(`rows`, optional `rowCount`). The count arrives with the page, never
through a setter, so an overtaken answer is dropped with its count. The
first page is asked for when the first listener attaches; a synchronous
answer during a build is applied after the frame. Skeleton rows stand in
while loading; a failure shows "Try again" (`errorBuilder`). `rows=` and
`filter=` assert on a remote controller (`data_table_remote_test.dart`).

## The board

`UnaBoard` (`lib/src/components/board*.dart`) is controlled: it reports a
`UnaBoardMove` and flies the card to wherever the next build puts it, so a
parent that refuses, sorts or applies late is still animated correctly.
`UnaBoardMove.toIndex` is counted after removal (apply is remove-then-insert).

- One `Ticker` in `_BoardState` drives everything — neighbour shifts, lifted
  copies, auto-scroll, the slot fading in — and stops when all of it is at
  rest, also mid-drag. Springs are stepped with the closed-form oscillator,
  so a critically damped one never overshoots however long the frame.
- Neighbours make way by a paint-only translation in `_RenderBoardSlot`;
  nothing is laid out while a slot opens. The drop index compares the card's
  centre with the middle of the span each neighbour covers, so it depends
  on the pointer alone and never flickers.
- A list change is animated by FLIP resolved **in paint**: `didUpdateWidget`
  records where each item is drawn and marks it for repaint, and the
  slot's `paint` works out the offset that keeps it there (a post-frame
  callback is a frame late; paint may not call `markNeedsPaint`, so it
  writes the field directly).
- After a drop that moved something, the shift targets are **not** reset
  until the frame after `onMove` (first sends every neighbour the wrong way
  for a frame), and a flying card does not land before the parent has
  rebuilt (`holdFrames`).
- Recognizers are owned by the board, not the item, so a drag survives its
  item scrolling out of a lazy list; the dragged or focused slot is kept
  alive. A kept-alive sliver child has a **zero** paint transform, so
  `_box` walks up to the `SliverMultiBoxAdaptorParentData` to check
  `keptAlive` — reading its position otherwise yields NaN and a semantics
  assertion.
- `MultiDragGestureRecognizer` accepts on pointer-down when alone in the
  arena; `_SlopPointerState` waits for the slop anyway, or a click lifts
  the card. The mouse slop equals the pan slop on purpose, so the deepest
  listener (the board's) beats a `UnaSelectionArea` around it.
- **Lifted copies are overlay children of the board**, built by one
  `OverlayPortal` (`_ProxyLayer`), not overlay entries: painted right above
  the board's own route (so under a dialog opened over it) and inheriting
  what the board inherits. The layer excludes focus, selection and
  semantics: a copy is a picture. The portal may not change while the tree
  builds or lays out, so `_syncPortal` defers to post-frame, and a card the
  parent moved by itself is hidden at once (`_pendingFlights`) and takes
  off after the frame.
- **Nothing is set in motion off stage.** `_onStage` is `TickerMode` enabled
  *and* `Visibility.of`. Going off stage or to the background calls
  `_settle()`: the held item is put back, flights end, shifts are zeroed
  and the drag's end is reported, or a copy hangs over whatever is shown.
- **Slot and item are separate widgets.** `_BoardSlot` is the list's child
  (keep-alive, shift, FLIP); `_BoardItem` is built in it under a
  board-owned `GlobalKey` per id (`_itemKey(id)`), so an item that changes
  column keeps its state and keyboard focus. There is no refocusing step,
  and none should come back.
- `_RenderProxy` is a repaint boundary whose layer *is* the transform. Do
  not wrap the copy in anything that changes with its state, or it
  repaints every frame of a drag.
- Until the frame after a slot is created, `_wishPending` keeps
  `updateKeepAlive()` from withdrawing its keep-alive wish
  (`AutomaticKeepAlive` asserts on that).
- An item whose copy is in the air is not a Tab stop. A traversal key in a
  kept-alive item off screen first scrolls it into view (`_showItem`): it
  has no position, and the traversal's own scroll-to-reveal throws.
- `canMove`, `canAccept` and `limit` are asked when the target changes,
  after a rebuild and at the drop, not on every pointer event. A drop the
  rules no longer allow is not reported.
- The landing pop is one spring given a push found by bisection so the scale
  reaches `landScale` and comes back once (`_Spring.kickThrough`).
- It needs bounded width and height (it throws saying so); `shrinkWrap:
  true` makes columns as tall as their items and auto-scrolls the
  enclosing vertical scrollable instead.
- Tests: find a column with
  `'${w.runtimeType}'.startsWith('_BoardColumnView')`; never
  `await controller.showColumn()` in a widget test (it completes only as
  frames are pumped); layout tests need a real font.
  `board_regression_test.dart` holds what review found, and
  `board_fuzz_test.dart` runs seeded random sessions that fail on any
  exception, a copy left over at rest or a board that never rests — keep
  every seed that finds something.

## The chat list and streaming text

`UnaChatList<T>` (`lib/src/components/chat_list.dart`) is controlled: the
parent owns `messages`, oldest first, and `idOf` gives each a stable
identity. `UnaStreamingText` (`streaming_text.dart`) reveals text that is still
arriving. `SpringSize` (`lib/src/utils/spring_size.dart`) is the
spring-driven `AnimatedSize` both lean on; `UnaChatBubble` follows its content
through one (`animateSize`, `UnaChatBubbleTheme.sizeSpring`).

- **The scroll engine is `turns`' `TurnScrollView`** (MIT, pinned below
  0.2: it is pre-1.0), and only `chat_list.dart` imports it, with `motor`
  for the springs handed to it, both with a prefix (`turns.`, `motor.`;
  motor's `Motion` is not ours). **No type of either is public**: the
  list's API is una's (`UnaChatListController.scrollTo`/`scrollToEnd`,
  `pinnedId`, `initialId`), so the engine can be changed or forked
  without a breaking change. The list is laid out oldest first, offset
  `maxScrollExtent` is the newest; turns follows the end
  (`followBottom`, `shiftWithBottomEdge` so a keyboard lifts it), holds
  what is read still (its reading anchor), keeps history added at the
  start in place (its centre sliver) and flies to an item without
  building what it passes. The header and footer are items of their own
  (`_Slot`), so the footer arrives and leaves like a message.
- **Following is rigid, flights are springs**: `autoScrollMotion` is
  `motor.Motion.instant()` (a growing reply is followed in the same
  layout, never chased), except while a newly pinned question glides
  into place (`_gliding`, the theme's `smooth` spring, until
  `isAutoScrolling` falls). `scrollTo`/`scrollToEnd` always ride
  `smooth`.
- **turns lets the end drift by up to half a pixel** before it corrects
  (`applyContentDimensions` skips a change of 0.5 or less, to save a
  layout). `_onMetrics` puts the end back exactly once the list is at
  rest; while something moves the tests allow .5.
- **una keeps its own reach of the end**: turns lets go of the end on
  any scroll by the reader; `_settleToEnd` comes back to it when a drag
  ends within `followDistance` of where the end was when the finger came
  down (`_endAtDragStart`: what arrived under the finger does not count),
  and a message appended while the view is within reach but not on the
  end brings it back. `atEnd` is `!isAwayFromBottom` with
  `jumpThreshold: followDistance`.
- **The gap between messages is inside each item** (`itemSpacing: 0`),
  so it opens and closes with the message: turns' own spacing stays
  behind when an item collapses and the rest jump by it. So a message
  scrolled or pinned to the top keeps its gap above it.
- **`UnaChatListAlignment.bottom` is una's** (`_RestOnBottom`): turns lays a
  short list out from the top; the proxy measures the viewport's slivers
  *when it paints* and paints, hit-tests and reports the whole view that
  much lower. Measured in layout it read a child's size it may not read;
  the viewport is a relayout boundary, so a `_LayoutProbe` sliver at the
  end of the list marks the proxy for paint whenever the list lays out.
- **A message arrives and leaves as an animated extent.**
  `_ChatListTransition` opens its height (`Align(heightFactor:)` on a
  `SpringController`) while it fades and grows from the corner its tail is
  in, so the messages above glide instead of jumping; a removed message
  stays built, with `UnaChatListItem.isLeaving`, until its height is gone. The
  wrappers are the same moving or at rest, so a message keeps its state.
- `onStartReached` hears turns' `TurnScrollNotification` (not a
  programmatic scroll, `leadingExtent` under half a viewport), once per
  `messages.length`.
- `SpringSize` never animates the first layout, a change of the
  *constraints* (a resize is followed rigidly) or a change within
  `rigidDistance` on an axis (so text widening a few pixels a frame is not
  smoothed twice).
- `UnaStreamingText` **lays out all the text that has arrived, sizes itself to
  the revealed part and paints through clips**, so a showing line never
  rebreaks and a frame of the reveal costs no layout. The reveal counts
  grapheme clusters. A chunk boundary can leave half a surrogate pair,
  which the engine refuses: a trailing high surrogate is held back and any
  other orphan replaced (`_wellFormed`). Complete and fully revealed, it
  becomes a plain `Text` in the same style. It has no `maxLines` or
  `softWrap`.
- Tests: an entering message has no height in its first frames, so finders
  need `skipOffstage: false`; the distance from the end is
  `maxScrollExtent - pixels` (`_fromEnd` in the test); the extent of a
  lazy list is a guess until its far end is built, so reaching the start
  takes `jumpTo(minScrollExtent)` more than once; see "Testing" for
  streams under the fake clock.
- Known limits: an entering message fades through an `Opacity` layer, which
  glass inside it does not survive on every renderer (see "Floating
  surfaces are glass too"); a word being revealed at the end of a line can
  hop to the next when more text arrives; a message inserted above a typing
  bubble shows a flat bottom edge for a frame or two; a scroll offset far
  back in a lazy list is an estimate.

## Markdown

`UnaMarkdown` (`packages/una_markdown/lib/src/markdown.dart`) is
`markdown_kit`'s `MarkdownView` (MIT, widgets only) behind una's API, and
that file is the only one that imports it (`as md`). No type of it is public: the
callbacks are una's typedefs (`UnaMarkdownCodeHighlighter`,
`UnaMarkdownImageBuilder`, `onLinkTap(String)`), and the selection scope
is `UnaMarkdownSelectionArea`. It was chosen over `flutter_markdown_plus`
(three to four times the frame time while streaming, raw markers on
screen) and `llm_markdown` for its streaming hold-back and its own
cross-block selection.

- **The look is derived, never `markdown_kit`'s defaults** (which ignore
  the ambient style: white body text in light mode, white slabs in dark).
  `_deriveTheme` builds a `MarkdownThemeData` from the theme, the
  `UnaMarkdownTheme` and the ambient `DefaultTextStyle`: everything is a
  wash of the ink (`ambient.color`), so a reply in an outgoing bubble
  reads; links are the primary colour only where the ink is the page's
  foreground. **It is cached per theme** (`Expando`, keyed by ink, style
  and selection colour): a new `MarkdownThemeData` rebuilds every block of
  every reply.
- **The builders are kept in the State** and made again only when a
  callback the widget was given changes: `MarkdownBuilders` compares its
  closures, and a change rebuilds every block. What a code block shows
  beyond its code reaches it by inheritance (`_CodeBlockOptions`), since
  `markdown_kit` keeps built blocks and a builder's closure would not.
- **Bold and italic take the theme font's own face** (`_weighted`,
  `_styled`): `markdown_kit` merges `strongStyle` over the run, and a
  weight alone draws a per-weight font's regular file heavier (see
  "Flutter gotchas").
- **Selection is `markdown_kit`'s**, not Flutter's `SelectableRegion`:
  una's toolbar or desktop menu through `contextMenuBuilder`, una's pin
  handle through `handleBuilder` (`_HandlePainter`, drawn into the 44-point
  box `markdown_kit` places with offsets of its own per platform: check
  them when raising the version), in the handle colour, not the
  translucent selection colour `markdown_kit` would use.
- Code is in the platform's `monospace` unless
  `UnaMarkdownTheme.codeTextStyle` names a face: una bundles no fonts.
- Tests read `md.SelectableParagraph.text` (its spans); `find.text` does
  not see it.
- **It is a package of its own, `una_markdown`**, because `markdown_kit`
  asks for Flutter 3.50 and una supports 3.47 (its code builds on 3.47;
  only its pubspec asks). Its theme (`UnaMarkdownTheme`,
  `UnaThemeData.markdownTheme`, derived by the variants) and its strings
  (`UnaLocalizations.markdown`) stay in una. It imports una's internal
  `desktopSelectionMenu` from `src/`, so a change there changes both; CI
  builds it against the una beside it (its committed
  `pubspec_overrides.yaml`). The two are released together, with the same
  version, and it asks for that una up to the next minor version, from
  pub.dev, so the example overrides una to `..` as well. Root
  analysis excludes `packages/**`: analyze and test it in its own
  directory. una's `.pubignore` hides `packages/`, and pub reads the ignore
  files of the whole repository, so it is published from a copy:
  `scripts/publish_una_markdown.sh` (`--dry-run` builds against the una
  here; a real publish needs una released first).

## Charts

`UnaLineChart` and `UnaBarChart` are thin shells over the internal
`CartesianChart` (`cartesian_chart.dart`); `UnaDonutChart`, `UnaSparkline` and
`UnaChartLegend` stand alone. What they share — the round ticks
(`niceScale`, d3's `tickIncrement`), number formats, the monotone line
(d3's `curveMonotoneX`), the tooltip and the hover/touch/keyboard/semantics
layer (`ChartInteraction`) — is in `chart_support.dart`, not exported.

- **Painted, not built.** The entrance and a change of data run one
  `SpringController` from 0 to 1, the painter lerping from the values (and
  range) on screen when the change began; a frame repaints the chart's
  `RepaintBoundary` and builds nothing (`chart_test.dart` counts). A new
  change snapshots the values where they are. `UnaChartSeries` and
  `UnaChartSegment` compare by value, so an equal new list starts nothing.
- **The tooltip glides by layout.** `ChartTooltipLayer` is a
  `CustomSingleChildLayout` relaid out on two springs, a sibling *over* the
  painter in the chart's own `Stack`, not a portal, so the popover
  `UnaSurface` blurs the chart under it — and a clipping parent clips it too.
- **Logical coordinates, mirrored once.** Geometry is computed left to
  right; the painter mirrors the canvas for RTL and places text afterwards,
  unmirrored, alignment flipped. Hit-testing mirrors the pointer the same
  way; Left/Right step visually.
- **Size.** A chart fills a bounded width (it asserts on an unbounded one)
  and takes `UnaChartTheme.height` unless its height is *tight* (a loose
  height would make it screen-tall). A donut is square by the same rule; a
  sparkline keeps `sparklineSize`.
- **Keys.** Tab in shows the first point; arrows, Home and End step;
  Escape is handled only while a point is shown. Semantics are one
  adjustable node with `value` and `increasedValue`/`decreasedValue`.
- **A donut's gaps are gaps**, cut out of each segment (`donutSegmentPath`),
  not strokes in the background colour, which would show on a translucent
  card.

## The sidebar component

- `UnaSidebarScaffold` owns the responsive behaviour and takes the page as
  `body:`; `UnaSidebar` carries the configuration (`side`/`variant`/
  `collapsible`) and renders the panel. Descendants read
  `UnaSidebarScope.of(context)` for the collapsed state — that is how menu
  buttons shrink to squares and sub-menus vanish in the icon rail.
- **Both collapse modes keep content laid out at the expanded width** inside
  an `OverflowBox` and let the animated container clip it (CSS's
  `overflow-hidden`), so a plain `Row` header truncates instead of
  overflowing. Offcanvas anchors the box to the inner edge; the icon rail
  to the start.
- The icon rail's square is the menu button's own doing: it animates an
  explicit width to `collapsedWidth − group padding` (48−16 = 32) inside an
  `Align(start, heightFactor: 1)`, and every fixed-width part of its row
  (icon-label gap, trailing badge) animates to zero on the *same* timeline,
  or the row's minimum width overflows mid-animation.
- The mobile sheet is imperative: the scaffold listens to the controller and
  pushes/pops a `UnaSheet(draggable: true, scrollable: false)` — the sheet's
  scroll view would hand the sidebar's `Expanded` column unbounded height,
  surfacing as a misleading `mouse_tracker` assertion. `isMobileOpen`
  (`openMobile()`/`closeMobile()`) and `isOpen` (`open()`/`close()`) are
  independent, as in the reference. Growing past the breakpoint pops the
  sheet (post-frame, from `didChangeDependencies`).
- A `UnaSidebar` with no `UnaSidebarScaffold` above it hosts its own
  `UnaSidebarScope`, so it can be a `UnaScaffold.drawer`.
- **The drawer route outlives the scaffold's State**, and its builder
  re-runs on every MediaQuery change, so `_showMobileSheet` captures what
  the builder needs instead of reading `this.widget`/`this.context`. The
  route, captured via `ModalRoute.of`, is closed with `pop` when current
  and `removeRoute` when covered — never a blind `Navigator.pop` — and
  `dispose` removes an orphaned drawer post-frame.
- `UnaSidebarScaffold.borderRadius` clips the whole scaffold, for embedding in
  rounded containers (the docs demos).
- Sidebar metrics vary per style through `sidebarItemHeight`/`Sm`/`Lg` and
  `sidebarItemPaddingX`/`sidebarSubItemPaddingX`; radius reuses
  `itemRadius`, the group label the `overline` role, button text `body`.
  The floating/inset surface radius is the popover radius capped at 2xl
  (`_sidebarSurfaceRadius`), within 2px of every style.

## The example app

`example/` is the **component library** (docs browser) under one
`AppShell` (`common/app_shell.dart`), with the **theme editor**, a panel
docked beside it. It is what the Pages site
(<https://una.serverpod.dev/>) shows. App-wide state — theme mode,
text direction, the editor's configuration and whether its panel is open —
is solidart signals behind disco providers in `common/app_state.dart`,
provided above `UnaApp`. The shell hosts a nested `Navigator` for the
page, so a full-screen route a docs example pushes covers the page (and
on a phone the page's bars) but not the docked editor, nor on a desktop
the window's top bar.

**The demo apps.** Five whole apps built on the package, each its own
repository in the `serverpod` organisation, checked out beside this one
(this checkout's directory is `una`; theirs
`/Users/viktor/Projects/una_<name>`) and live at
`https://<name>.unakit.dev/`: `una_social`, `una_cowork`
(boards), `una_banking`, `una_dating` and `una_scaffolding` (every way a
`UnaScaffold` frames a screen, with live toggles; nothing links to it). The
showcase links the first four (`example/lib/showcase/showcase_demos.dart`).
Each has its own CI and a `CLAUDE.md` with the rules its screens follow.
They take `una` from git (`main`, pinned by their locks), with a gitignored
`pubspec_overrides.yaml` for a local checkout, so a breaking change here
breaks them on their next `flutter pub upgrade una`: run their suites
against a local checkout before changing public API they use. The legacy
Demo app (`vlidholt/una_demo`, local `/Users/viktor/Projects/finesse_demo`)
still depends on the pre-rename package; `fluid` and the docs' example
images (`example/assets/images/`) come from its designs.

### The component library

`screens/components_screen.dart` (a `UnaSidebarScaffold` listing
`docs/registry.dart`) → `docs/docs.dart` (the reusable page widgets).

- **The code shown is the code that runs.** Each example is one standalone
  widget file under `lib/docs/examples/<slug>/<id>.dart`, bundled as an
  *asset* (one pubspec entry per directory — asset dirs are non-recursive)
  and loaded by `CodeBlock.asset`. Adding one means: widget file +
  `ComponentExample` in `docs/pages/<slug>.dart` + the pubspec entry if the
  directory is new; guide pages use `DocExample` in their prose.
  `example/test/docs_new_pages_test.dart` builds every page at both widths
  and checks every example is registered, bundled and on disk.
- **A component page is registered twice**: in `componentDocs` (flat,
  alphabetical; the skills generator reads it) and in one category of
  `componentCategories` (the sidebar's folds and the overview's sections);
  `example/test/docs_categories_test.dart` fails on a page in no category
  or two. On a phone the sidebar is a sheet whose route keeps the
  `UnaSidebar` it opened with, so its content listens to the screen's state
  (`_sidebarRevision`) rather than being rebuilt from above.
- **A preview is not under the page's bars**: `ExamplePreview` removes
  the `MediaQuery` padding around an example, or a scroll view in it keeps
  room for bars it does not touch (a chat list on a phone stopped a bottom
  bar's height short of its end; `docs_preview_insets_test.dart`).
- Slugs, example ids and directory names use the widget's current name
  (`text_field`, not `input`); a half-renamed page shows "Missing source
  asset" in its Code tab.
- Code blocks are always dark, in JetBrains Mono (vendored in
  `example/fonts/` and named in one place, `CodeStyle` in
  `common/code_style.dart`, which the docs and the editor's exported
  snippet share), highlighted by `syntax_highlight`, whose grammar loads
  in `main()` via `CodeHighlighter.ensureInitialized()` **before** `runApp`.
- `skills/una-overview/components/*.md` are generated from the docs
  pages by `dart run scripts/generate_skills.dart`, from `componentDocs` in
  `docs/registry.dart` (each page found by its `final xDoc = ComponentDoc(`
  declaration). Every guide page needs an entry in the script's
  `guidePages` map naming the hand-written guide that covers it; a dead
  `.md` link or a component page `SKILL.md` does not link fails it.
  `test/scripts/generate_skills_test.dart` runs it with `--check`, so
  **changing a docs page's text without regenerating fails the root
  suite**.
- `example/test_driver/app.dart` wraps `main()` in
  `enableFlutterDriverExtension()`; run with
  `flutter run -t test_driver/app.dart` to drive the app from tooling
  (screenshots, taps). Driver commands hang until
  `set_frame_sync: false` because doc previews contain forever-animating
  spinners.

### The theme editor (`example/lib/common/theme_editor/`)

- **The editor themes the whole app, not a preview pane.** The configuration
  lives in `themeConfigProvider` and `UnaApp`'s `theme`, `darkTheme`,
  form factor and text scale are all built from it.
- **The form factor follows the page's width, not the window's**
  (`AppShell.formFactorFor`), so docking the editor beside a narrow window
  gives the docs the phone layout. The editor can also pin it; pinned
  Mobile on a wide page is shown in a centred 390×844 frame.
- **No presets: a look and a colour, picked apart.** The panel opens on
  the four looks (a `StylePreset` each) with Liquid Glass under them, then
  Color (a palette's swatch, or any colour as a seed) and Neutral (the
  greys' colour, `NeutralPreset` or any). `const ThemeEditorConfig()` must
  build to exactly the package default `UnaThemeData` with Geist — a test
  holds that. Rich configurations for the export and contrast tests are
  test fixtures (`example/test/theme_fixtures.dart`).
- Style overrides are applied as `baseStyle.copyWith(...)`; page margin and
  card padding differ per form factor, so the editor scales each and
  passes `mobile:` explicitly (see `StyleTokens.copyWith` under "Flutter
  gotchas"). Derived styles are cached per configuration: the same
  configuration must build `==` themes (see "Theme equality is
  load-bearing").
- **The app opens on the showcase** (`example/lib/showcase/`); the
  destinations are `AppSection`'s (Showcase, Introduction, Components —
  the last two one docs browser whose section follows the page shown,
  `ComponentsScreen.onSectionChanged`/`.section`), kept in an
  `IndexedStack`. The editor opens by itself in a window at least 1100
  wide. Tests start on the introduction with the editor closed (`pumpApp`
  sets `initialAppSection` and `openEditorOnDesktop`, and puts them back).
- **Where the bar is follows the page's layout**: a desktop layout at its
  own size has the destinations in the *shell's* full-width top bar; a
  phone layout (or a pinned one too wide for the page) keeps its bars in
  the page's `UnaNavigationScaffold`, told by the `ShellBar` inherited widget
  to show none while the shell shows its own.
- **Palettes** (`ColorPalette`): eighteen in Tailwind's order — the seven
  built-in schemes and eleven seeds (Tailwind's 600 shades) for
  `UnaColorScheme.fromSeed`; `seed` stands in for `colors` when set, and
  `neutral` makes the scheme seeded too. A colour or style field set back
  to its unedited value is no edit (`withColor`/`withStyleValue` drop it).
  The panel's chrome has Liquid Glass off (glass capsules among the rows
  in a browser on a Mac).
- **Colours: a scheme, then any token by hand.** `colors` is one of
  `ColorSchemes`; `lightColors`/`darkColors` (`ColorEdits`) pin tokens in
  one brightness, and a token pinned in one only is carried to the other
  by `applyColorEdits` (`color_tokens.dart`), in OKLCH. The panel edits the
  brightness the app shows. Exported as
  `const XColorScheme.light().copyWith(...)` with every colour that
  differs, derived ones included.
- **"All settings" is every `StyleTokens` field**, from
  `style_fields.g.dart`, generated from `style.dart` by
  `dart run scripts/generate_style_fields.dart` (a root test fails when it
  is stale — regenerate after adding a token); `style_field.dart` is the
  hand-written half (ranges, labels, `toSource`). `styleEdits` apply to
  the desktop metrics (and the phone's where they share the value, as
  `copyWith` does), `mobileStyleEdits` to the phone's alone; the panel
  edits the form factor the app shows.
- **Liquid Glass (Auto / On / Off) is a preview setting** like form factor
  and text scale (outside the `look`), but exported in the snippet when
  not Auto. On (`LiquidGlassMode.always`) previews the glass anywhere, at
  the `standard` tier off Apple platforms and in browsers.
- The panel's controls are the package's own (`ThemeSegments` over a
  `UnaSegmentedControl`, `UnaSlider`), so `picker.dart` imports no Material.
- `customizer_panel.dart` is the panel; `app_shell.dart` docks it beside the
  page and lets it cover the viewport below 700px. Docked it is a rounded
  box under the top bar; `AppShell.dockedPanelWidth` (width plus
  `dockMargin` either side) is what `pageWidth` takes out of the window.
  Both come from the panel's own pinned chrome theme, not the edited one,
  whose form factor is chosen from that width.
- The page is **always** the same child of the shell's `Stack`, under the
  same ancestors (the shell's `UnaScaffold` with or without its bar, the
  `ShellBar`), and the panel is added after it. Building the page
  conditionally throws `ComponentsScreen`'s `State` away, so opening the
  editor bounces you back to the first component.
- The customizer panel is **fixed dark chrome** (pinned to
  `StyleTokens.crisp`) at an unscaled text size, not the edited theme,
  which can make it unreadable.
- Anything the app adds on top of the generated theme is passed *into*
  `ThemeEditorConfig.build()` (`customTextStyles` keeps `main.dart`'s
  `myCustomStyle`), since the editor owns the whole `UnaTextTheme`.
- The shell reads its signals in the `SignalBuilder` body, **not** inside the
  `LayoutBuilder` below it: that callback runs during layout, outside
  solidart's tracking, so the panel never opens.
- Fonts all come from `google_fonts` (an example-only dependency) at
  runtime. `EditorFont.load()` fetches the weights the text roles use;
  `main()` awaits the default font before `runApp`, and a font is applied
  only once loaded, so text reflows once. Picker rows resolve their
  preview font in their own `build`, so it is fetched when the row scrolls
  into view. Each `EditorFont` names its `GoogleFonts` method as a tear-off
  (`builder`), and text themes are cached per family (closure identity is
  part of theme equality). In `testWidgets` a font load only ends at its
  timeout, so font tests pump past it.
