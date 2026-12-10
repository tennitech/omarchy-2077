# shell/kit

The drawing primitives and controls every Omarchy 2077 surface is assembled
from (`docs/DESIGN.md` section 4).

## Using it

The installer copies this directory into each plugin as `kit/` (ADR-001), so a
plugin imports it by relative path:

```qml
import "kit"
```

Rules that hold for every component:

- **Tokens only.** Colours, sizes, type and effect strengths come from the
  generated `Tokens.qml`. Pass token values in; never a literal.
- **Canvas px in, logical px out.** Tokens and `reference/measurements.md` are
  in 1920x1080 canvas pixels. Wrap a length in `Nc.px()` and a line width in
  `Nc.line()`; both land on whole device pixels at any monitor scale.
- **FX off.** `NcScan` and `NcGlow` take `active`; `NcCutRect.scan`,
  `NcRule.glow` and `NcLabel.glow` are plain booleans. Bind them to the
  surface's effects switch. With effects off nothing else changes.
- **Bloom.** Bright text, lines, outlines, key chips and icons carry a soft
  halo of their own colour while effects are on (`Tokens.shape.bloom`). A
  colour blooms when `Nc.lit()` says so; the effects switch is the `fx` of
  the nearest ancestor that has one (`Nc.fxOf()`), so a surface declares
  `property bool fx` once and everything below follows. Set `bloom: false`
  on a label, rule or cut rectangle to opt one out.
- **No motion here.** The primitives do not animate. Controls animate their
  own properties through `Style.duration()`; so does `NcHoloIcon`, the one
  drawing with motion of its own. The shared transitions measured from the
  reference video are the motion components (section Motion below).
- **Text is plain.** `NcLabel` renders `Text.PlainText`.

Each one is shown in every state by the gallery: primitives on page 3,
controls on pages 4 and 5
(`omarchy-shell shell summon nc77.gallery '{"page":4}'`). Pages 6 to 9
(Settings, Menu, Hub, Dialog) lay the kit out where a reference screen has it;
`tools/shots gallery` blends each with its reference. Page 10 (Curvature)
shows the curved parts of those four at full size: the bowed rules, the
tilted columns and corner widgets, and the text that leans near the edges.
Page 11 (Holo) shows the holo icons. Page 12 (Motion) replays
every motion component on a loop, for a 60 fps recording
(`MOTION_SECS=6 tools/shots motion gallery-motion`). Page 13 (Glyphs), the
last, shows the line glyphs in `icons/` and the pip row.

## Nc (singleton)

Scale and pixel snapping, derived from the focused monitor.

| Member | Meaning |
|---|---|
| `dpr` | Device pixels per logical pixel (the monitor scale). |
| `s` | Logical pixels per canvas pixel (output height over 1080). |
| `px(n)` | Canvas px to logical px, snapped to device pixels. |
| `line(n)` | Canvas line width to logical px, at least one device pixel. |
| `snap(v)` | Snaps a logical length to device pixels. |
| `fxOf(item)` | The `fx` of the item's nearest ancestor that has one; `true` when none does. |
| `shearOf(item)` | Whether any ancestor is drawn sheared (an `NcTilt` on a lens). |
| `lit(color)` | Whether a colour is bright enough to bloom. |
| `fromCentre(item, x, y)` | Where a point of an item sits from the centre of the screen. An ancestor with a `lensOrigin` point (canvas px from the centre) is taken as placed there instead, for a part of a screen drawn elsewhere. |
| `lensSlope(lens, at)` | Slope of a horizontal stroke at that place on the curved screen. |
| `lensLift(lens, at)` | How far the curve moves that place up or down from a flat layout. |
| `lensBow(lens, at, width)` | Sagitta of a level line of that width at that height. |

```qml
width: Nc.px(Tokens.shape.controlWidth)
```

## NcCutRect

Rectangle with 45-degree corner cuts, a fill and an outline that lies inside
the item.

| Property | Default | Meaning |
|---|---|---|
| `chamfer` | `Nc.px(Tokens.shape.chamfer.md)` | Size of the default cut. |
| `topLeft`, `topRight`, `bottomLeft` | `0` | Cut of that corner. |
| `bottomRight` | `chamfer` | Cut of the bottom-right corner. |
| `fill` | transparent | Fill colour. |
| `fillEnd` | `fill` | Second gradient stop. |
| `fillVertical` | `false` | Gradient runs top to bottom instead of left to right. |
| `outline` | `Tokens.color.red` | Outline colour. |
| `outlineWidth` | `Nc.line(Tokens.shape.stroke)` | Outline width; `0` draws none. |
| `tabWidth`, `tabDepth` | `0` | Raised tab at the left of the top edge. |
| `notchLength`, `notchDepth` | `0` | Shallow notch in the middle of the left edge. |
| `scan` | `false` | Scanline overlay clipped to the shape. |
| `bloom` | bright outline and effects on | Soft halo around the outline. |

```qml
NcCutRect { width: Nc.px(Tokens.shape.controlWidth); height: Nc.px(Tokens.shape.controlHeight); fill: Tokens.color.bg; fillEnd: Tokens.color.bgAlt; outline: Tokens.color.redDark }
```

## NcFrame

`NcCutRect` without a fill by default, for cards and dialogs, with an optional
second line parallel to one edge. It has every `NcCutRect` property, plus:

| Property | Default | Meaning |
|---|---|---|
| `doubleGap` | `0` | Distance of the second line from the edge; `0` draws none. |
| `doubleEdge` | `"left"` | `"left"`, `"right"`, `"top"` or `"bottom"`. |
| `doubleWidth` | `outlineWidth` | Width of the second line. |
| `doubleCount` | `1` | Lines drawn at the gap, one `doubleWidth` apart. |
| `lipFill` | transparent | Fill of the strip between the left edge and its second line. |

```qml
NcFrame { width: Nc.px(Tokens.shape.controlWidth); height: Nc.px(Tokens.shape.rowPitch); doubleGap: Nc.px(Tokens.shape.chamfer.md) }
```

## NcBrackets

Four L-shaped corner marks around the item's bounds.

| Property | Default | Meaning |
|---|---|---|
| `color` | `Tokens.color.red` | Colour of the marks. |
| `arm` | `Nc.px(Tokens.shape.bracket.arm)` | Length of each arm. |
| `thickness` | `Nc.line(Tokens.shape.bracket.thickness)` | Line width. |

```qml
NcBrackets { anchors.fill: tile; color: Tokens.color.cyan }
```

## NcRule

Horizontal rule. Its height is the thickness plus the sag.

With a `lens`, two limits:

- **Centred rules only.** The bow is right for any rule, but a rule whose
  middle is off the screen's vertical centre line should also slope (by
  `Nc.lensSlope` at its middle), and it does not. Every lens rule in use is
  centred; wrap an off-centre one in an `NcTilt` if one is ever needed.
- **Place it by `y` or `anchors.top`.** The sag depends on where the rule
  sits and its height includes the sag, so a lens rule anchored by its
  bottom or vertical centre binds its height to itself (a binding loop).

| Property | Default | Meaning |
|---|---|---|
| `color` | `Tokens.color.red` | Line colour. |
| `thickness` | `Nc.line(Tokens.shape.stroke)` | Line width. |
| `sag` | `0`, or the lens's bow | Sagitta of the bow: positive sags at the centre, negative rises. |
| `lens` | none | One of `Tokens.shape.lens`: the rule bows as the curved screen bows a level line of its width at its height. |
| `fade` | `0` | Length at each end over which the line fades in from nothing; `Nc.px(Tokens.shape.rule.fadeLength)` for a section rule. |
| `notches` | `false` | Short thicker blocks under both ends. |
| `notchLength` | `Nc.px(Tokens.shape.rule.notch)` | Length of each notch. |
| `glow` | `false` | The wide light of a lit control behind the line. |
| `bloom` | bright colour and effects on | Soft halo behind the line. |

```qml
NcRule { width: parent.width; thickness: Nc.line(Tokens.shape.barRule.thickness); sag: Nc.px(Tokens.shape.barRule.sagitta); glow: true }
NcRule { width: parent.width; lens: Tokens.shape.lens.menu }
```

## NcTilt

A block on the curved screen. The game draws each layer of its interface
through a lens that keeps every point's x and stretches its height from the
screen centre with the square of its distance left or right of it
(`Tokens.shape.lens`: `hub`, `menu`, `dialog`). A level stroke therefore
slopes, more towards the corners, which reads as side columns and corner
widgets turned about the Y axis towards the centre. `NcTilt` draws its content
with the slope the lens has at the block's own place, so one wrapper holds one
block (a label, a rule, a key hint, a corner widget), not a whole screen.
Pointer input is mapped through. With effects on, bright edges part into red
and blue by the lens's `fringe`; with effects off no shader is loaded. Kit
text inside draws its glyphs as outlines (`NcLabel.sheared`), so sloped text
is soft-edged as on the curved screen rather than stair-stepped; it is not
hinted to the pixel grid. With the fringe, the block is drawn into a texture
already sheared and the texture is placed on the device pixel grid, so it is
rasterised once and not resampled.

| Property | Default | Meaning |
|---|---|---|
| `lens` | none | One of `Tokens.shape.lens`; none draws the content flat. |
| `group` | none | The flat layout the block is one part of (a tab strip, a hint bar): the block also moves up or down by as much as the curve differs between its place and the middle of that layout. Leave it out for a block placed by a position read off the curved screen. |
| `fx` | `Nc.fxOf()` | The red and blue fringe. |
| `slope` | read only | Rise per unit of width at the block. |
| `sheared` | read only | On for any block on a lens; kit text inside reads it (`Nc.shearOf`). |

```qml
NcTilt { x: column.x; y: foot.y; lens: Tokens.shape.lens.menu; NcLabel { text: version; style: "body" } }
```

## NcScan

Scanlines (period `Tokens.shape.scanline.period` device rows) and faint noise.
Fills its parent; inside an `NcCutRect` it takes the corner cuts and outline
inset from it.

| Property | Default | Meaning |
|---|---|---|
| `active` | `true` | Draws nothing while `false`. |
| `strength` | `1` | Scales the line alpha. |
| `rows` | `1` | Dark rows per period: `1` gives thin dark lines, `period - 1` thin lit lines. |
| `grain` | `1` | Scales the noise alpha. |
| `phase` | `0` | Vertical offset in device px; animate it for drift. |
| `lineColor` | `Tokens.color.bgDeep` | What the lines darken towards. |
| `topLeft`, `topRight`, `bottomRight`, `bottomLeft` | the parent's | Corner cuts to clip to. |
| `inset` | the parent's `outlineWidth` | Margin kept clear on every side. |

```qml
NcCutRect { fill: Tokens.color.redFaint; NcScan { active: root.fx } }
```

The shader source is `shaders/scan.frag`; the shipped `scan.frag.qsb` is baked
from it with `qsb --qt6 -o shaders/scan.frag.qsb shaders/scan.frag`. Rebake
after editing the source. Without a local `qsb`, push the source: the `qsb`
workflow bakes every shader here with the Qt that Omarchy ships at
`compat/pin`, uploads them as the artifact `qsb`, and fails while a committed
`.qsb` differs from its source's bake (the bake is repeatable byte for byte).

## NcGlass

The glass pane of a menu column (`main-menu`): a tint over whatever is behind
it, thinner across and towards the top and bottom, with scanlines whose rows
run in uneven streaks and block a little of the scene, a brighter line down
each side and some light spilled outside (`Tokens.shape.glass`). The pattern
is a hash of the pixel position, so it is the same on every run. With effects
off it is an `NcCutRect` with `fill` and `outline` on the same bounds.

| Property | Default | Meaning |
|---|---|---|
| `fx` | `Nc.fxOf()` | Effects switch. |
| `tint` | `Tokens.color.red` | The light the glass adds. |
| `fill`, `outline` | `glassRed`, `panelRed2` | The effects-off pane. |
| `strength` | `1` | Scales the tint. |
| `phase` | `0` | Vertical offset of the scanlines in device px; animate it for drift. |

```qml
NcGlass { x: Nc.px(137); width: Nc.px(463); height: parent.height }
```

The shader source is `shaders/glass.frag`, baked like `scan.frag`.

## NcGlow

Coloured blur of another item's silhouette. Declare it before `target`, as a
sibling with the same bounds, so the light sits behind it.

| Property | Default | Meaning |
|---|---|---|
| `target` | `null` | The item to glow. |
| `color` | `Tokens.color.cyan` | Glow colour. |
| `active` | `true` | Draws nothing while `false`. |
| `soft` | `false` | The bloom of a bright stroke (`Tokens.shape.bloom`) instead of the light of a lit control (`Tokens.shape.glow`). |
| `reach` | `Nc.px(Tokens.shape.glow.reach)` | Distance from the silhouette at which the light is still visible. |
| `strength` | `Tokens.shape.glow.alpha` | Glow alpha. |

```qml
NcGlow { anchors.fill: tab; target: tab; color: Tokens.color.cyan }
```

## NcLabel

All kit text. The item is sized to the text, on whole device pixels.

| Property | Default | Meaning |
|---|---|---|
| `text` | `""` | The text, rendered as plain text. |
| `style` | `"body"` | A key of `Tokens.type`: sets family, size, weight, capitals, tracking. |
| `color` | `Tokens.color.red` | Text colour. |
| `glow` | `false` | The wide light of a lit control behind the text. |
| `glowColor` | `color` | Glow colour. |
| `bloom` | bright colour and effects on | Soft halo behind the text, in its own colour. |
| `horizontalAlignment` | `Text.AlignLeft` | As `Text`. |
| `elide` | `Text.ElideNone` | As `Text`; set a `width` with it. |
| `wrapMode` | `Text.NoWrap` | As `Text`; set a `width` with it. |
| `lineHeight` | `1` | Line height multiplier; of the style's own line distance where it has one (`message`). |
| `sheared` | `Nc.shearOf()` | Draws the glyphs as outlines (`Text.QtRendering`), which stay smooth under a shear, instead of hinted native glyphs, which stair-step. On inside an `NcTilt` on a lens; level text stays native. |
| `paintedWidth` | read-only | Width of the drawn text. |

```qml
NcLabel { text: strings.t("title"); style: "tab"; color: Tokens.color.cyan; glow: true }
```

## NcMicro

Decorative microtext and barcode bars, generated from a seed so a block looks
the same on every run. Never use it for real information.

| Property | Default | Meaning |
|---|---|---|
| `seed` | `"nc77"` | Seed of the block. |
| `lines` | `3` | Lines of pseudo-text. |
| `chars` | `28` | Characters per line. |
| `bars` | `0` | Bars in the block above the text; `0` draws none. |
| `color` | `Tokens.color.redDark` | Colour. |
| `salt` | `0` | Change it to redraw with other digits (idle motion). |

```qml
NcMicro { seed: "settings-footer"; lines: 2; bars: 24 }
```

## NcEdges

The frame ornaments of a full-screen surface: microtext running down both
screen edges, a code turned to run beside the left one with a small mark, a
boxed mark with microtext at the bottom left, and a code with an arrow at the
bottom (`graphics`, `sound`). Fill the screen with it, under the content. All
of it is generated from `seed`; places are `Tokens.shape.settings` `edge*`,
`foot*` and `code*`.

| Property | Default | Meaning |
|---|---|---|
| `seed` | `"nc77"` | Seed of every block. |
| `sides` | `true` | The edge columns, the turned code and its mark. |
| `foot` | `true` | The boxed mark and its microtext, bottom left. |
| `code` | `true` | The code and arrow at the bottom. |
| `color`, `accent` | `redDark`, between `redDark` and `redMid` | The text; the marks, box and arrow. |
| `lens` | none | One of `Tokens.shape.lens`: the bottom blocks slope as the screen has them. |

```qml
NcEdges { anchors.fill: parent; seed: "settings"; lens: Tokens.shape.lens.menu }
```

## NcIcon

An SVG drawn in one token colour, whatever colours the file uses. Icons live in
`icons/` and are drawn on a 24-unit grid with a 1.5-unit stroke.

| Property | Default | Meaning |
|---|---|---|
| `source` | none | URL of the SVG. |
| `color` | `Tokens.color.red` | Tint. |
| `size` | `Nc.px(Tokens.shape.iconSize)` | Width and height. |

```qml
NcIcon { source: Qt.resolvedUrl("kit/icons/arrow.svg"); color: Tokens.color.cyan }
```

The set:

| Files | Use |
|---|---|
| `ws-<kind>.svg`, `ws-<kind>-on.svg` | Hub tab glyphs for what a tab holds (`terminal`, `browser`, `files`, `editor`, `media`, `chat`, `app`, `empty`): a cut square frame at rest, a diamond frame on the current tab (inventory: INVENTORY's diamond against JOURNAL's square). |
| `signal`, `signal-off`, `ethernet` | Network: wireless, none, wired. |
| `volume`, `volume-mute` | Output volume. |
| `battery`, `battery-charge` | Battery, solid like the reference's currency glyph; with a bolt while charging. |
| `memory` | Memory, solid like the reference's weight glyph. |
| `media`, `update` | Now playing; an update is waiting. |
| `arrow`, `grid`, `enter`, `mouse` | Pointer, list, the Enter key chip, the mouse key hint. |
| `chevron`, `attention`, `plus` | Toasts: the success banner's mark, the ATTENTION strip's mark, the info category's boxed mark. |

## NcPips

A row of cells for a count of things and the one that is current: the meter
under a hub stat (inventory LEVEL). Filled cells are dim blocks that run into
one bar, the current one is bright and lit, empty ones are ticks.

| Property | Default | Meaning |
|---|---|---|
| `model` | `[]` | One entry per cell: `0` empty, `1` filled, `2` current. |
| `color` | `Tokens.color.cyan` | The current cell and its light. |
| `dimColor` | `Tokens.color.cyanDim` | Filled cells and ticks. |
| `pitch` | `Nc.px(Tokens.shape.hubBar.pip.pitch)` | Width of a cell. |
| `cellHeight`, `tickHeight` | `Tokens.shape.hubBar.pip.h`, `.tick` | Height of a block and of a tick. |
| `fx` | `Nc.fxOf()` | The light on the current cell. |

```qml
NcPips { model: [1, 2, 0, 0, 0] }
```

## NcHoloIcon

A small isometric object drawn as a hologram, for the large icon slot of a
dialog or an info toast. Not tinted: the drawing carries its own token colours
(`art/holo/README.md`).

| Property | Default | Meaning |
|---|---|---|
| `name` | `"storage-card"` | `"storage-card"`, `"power-cell"`, `"network-node"`, `"package"`, `"warning-beacon"` or `"display-panel"`; anything else draws nothing. |
| `size` | `Nc.px(Tokens.shape.holo.size)` | Width and height of the square box; the drawing keeps 9 of its 120 units clear on every side. |
| `glowColor` | `Tokens.color.red` | Colour of the light around the edges. |
| `fx` | `Nc.fxOf()` | Edge light, moving scanlines and the colour split. |
| `appear()` | function | Plays the colour split again; it runs by itself when the icon is created, shown or given another `name`. |

With effects on the whole silhouette casts a wide red halo (`NcGlow` on the
mask layer, `Tokens.shape.holo.haloReach` and `haloAlpha`), the edges carry
the light of a lit control and the bloom over it (`NcGlow` on the edge
layer), scanlines drift over the faces (`NcScan`, one
period every `Tokens.motion.holo.driftMs`), and on appear a red and a cyan copy
of the edges sit `Tokens.shape.holo.split` px to either side and close on the
drawing over `Tokens.motion.holo.settleMs`. With animations off the light
stays and nothing moves; with effects off it is the drawing as drawn, with its
static scanlines, and no shader runs.

The drawings are `art/holo/*.svg`. Qt draws an SVG as one image, so
`tools/gen-holo` splits each into `icons/holo/<name>.svg` (whole),
`-body.svg` (without its scanlines), `-edges.svg` and `-mask.svg` (the faces
as a solid silhouette). Those files are generated: change the art and run
`tools/gen-holo`; `tools/check` fails when they are out of date.

```qml
NcHoloIcon { name: "storage-card" }
```

## Controls

Every control below is an `NcControl`, so it shares these members and they are
not repeated in the tables:

| Member | Default | Meaning |
|---|---|---|
| `enabled` | `true` | Item's own flag. `false` draws the disabled look and ignores input. |
| `selected` | `false` | The control is the chosen one of its group. |
| `fx` | `Nc.fxOf()` | Glow and scanlines. Bind to the surface's effects switch. |
| `hasCursor` | `false` | Draw the focus look without holding keyboard focus (a list's current row). |
| `tappable` | `true` | A click or Enter/Space fires `activated()`. |
| `showAs` | `""` | Force a look: `"hover"`, `"focus"` or `"pressed"`. For the gallery and scenes only. |
| `look` | read-only | `"rest"`, `"hover"`, `"focus"`, `"pressed"`, `"selected"` or `"disabled"`. |
| `activated()` | signal | Clicked, or Enter, Return or Space while focused. |

States: keyboard focus is always drawn in cyan. Controls take focus on Tab and
on click. State changes ease over `Tokens.motion.fast` through
`Style.duration()`, so animations off makes them instant. A control sets its own
value property and then emits its signal; user input therefore replaces a
binding on that property, so write the value back from the signal handler
rather than binding it one way.

`Nc.mix(a, b)` gives the colour halfway between two token colours, for the
ghost fills that sit between two tokens.

## NcKeyChip

Key hint: a small rounded square with the key's glyph. Not an `NcControl`.

| Property | Default | Meaning |
|---|---|---|
| `label` | `""` | Key name, drawn in caps (`"F1"`, `"ESC"`). `"ENTER"` is a low chip with a return arrow in it. |
| `icon` | none | URL of an icon drawn instead of the box (`icons/mouse.svg`); narrower than the box and a little taller. |
| `color` | `Tokens.color.cyan` | Outline and glyph colour. |
| `pressed` | `false` | Filled, with a dark glyph. |
| `size` | `Nc.px(Tokens.shape.keyChip.size)` | Height; the chip widens for long labels. |

```qml
NcKeyChip { label: "ESC" }
```

## NcHintBar

Footer hints: a row of chip and label pairs. Anchor its right edge. Not an
`NcControl`; each hint is one.

| Property | Default | Meaning |
|---|---|---|
| `model` | `[]` | Entries `{ key, label }` or `{ icon, label }`; `enabled: false` dims one. |
| `fx` | `Nc.fxOf()` | Label glow on hover. |
| `lens` | none | One of `Tokens.shape.lens`: each hint slopes and steps up or down as the curved screen has it there (an `NcTilt` per hint). |
| `triggered(index)` | signal | A hint was clicked. |

```qml
NcHintBar { model: [{ key: "ESC", label: strings.close }]; onTriggered: root.close() }
```

## NcSelector

Settings selector: a field with `< value >` and a row of pips for the position.
Left/Right, the wheel and the arrows change it.

| Property | Default | Meaning |
|---|---|---|
| `model` | `[]` | The values, as strings. |
| `currentIndex` | `0` | Index of the shown value. |
| `wrap` | `true` | Step past the last value to the first. |
| `moved(index)` | signal | The user picked another value. |

```qml
NcSelector { model: ["Low", "High"]; currentIndex: q; onMoved: index => q = index }
```

## NcToggle

Settings toggle: OFF and ON halves; the chosen half is solid, the other a
ghost. Click, Enter or Space flips it; Left and Right pick a side.

| Property | Default | Meaning |
|---|---|---|
| `checked` | `false` | On. |
| `offText`, `onText` | `"OFF"`, `"ON"` | Labels of the halves; pass translated strings. |
| `toggled(checked)` | signal | The user asked for this value. |

```qml
NcToggle { checked: muted; onToggled: checked => muted = checked }
```

## NcSlider

Settings slider: a field with the value centred and a red thumb block. Drag,
click, the wheel, Left/Right, Home and End change it.

| Property | Default | Meaning |
|---|---|---|
| `from`, `to` | `0`, `100` | Range. |
| `value` | `0` | Position. |
| `stepSize` | `1` | Step of a key press or wheel notch. |
| `valueText` | rounded `value` | Text shown in the field. |
| `moved(value)` | signal | The user asked for this value. |

```qml
NcSlider { value: volume; onMoved: value => volume = value }
```

## NcTextField

The settings field with cyan text, a cyan block caret and a dim placeholder.

| Property | Default | Meaning |
|---|---|---|
| `text` | `""` | Content. |
| `placeholder` | `""` | Shown while empty. |
| `echoMode` | `TextInput.Normal` | As `TextInput`. |
| `maximumLength` | `32767` | As `TextInput`. |
| `readOnly` | `false` | As `TextInput`. |
| `inputFocus` | read-only | Whether the text has the keys. |
| `focusInput()` | function | Gives the keys to the text (a surface that moves its own cursor, such as the hub). |
| `edited(text)` | signal | The user changed the text. |
| `accepted()` | signal | Enter. |

```qml
NcTextField { placeholder: strings.search; onAccepted: root.search(text) }
```

## NcButton

| Property | Default | Meaning |
|---|---|---|
| `text` | `""` | Label, drawn in caps. |
| `variant` | `"outline"` | `"outline"` (DEFAULTS), `"primary"` (filled cyan) or `"dialog"` (tinted, with a key chip). |
| `keyLabel` | `""` | Key chip before the label. |

```qml
NcButton { variant: "dialog"; keyLabel: "F"; text: strings.confirm; onActivated: root.confirm() }
```

## NcSideButton

The wide outline button of a settings side column: lip on the left, a raised
tab on the top edge, a key chip at the right. With a chip the label is centred
between the lip and the chip; without one it starts at the lip.

| Property | Default | Meaning |
|---|---|---|
| `text` | `""` | Label, drawn in caps. |
| `keyLabel` | `""` | Key chip at the right end. |
| `icon` | none | Icon before the label. |

```qml
NcSideButton { text: strings.scheme; keyLabel: "Z"; onActivated: root.openScheme() }
```

## NcTabStrip

Caps tabs with a key chip at each end. Left/Right and the chips move the tab.

| Property | Default | Meaning |
|---|---|---|
| `model` | `[]` | Strings, or `{ label, icon }` for hub tabs; `enabled: false` dims one and the keys skip it. |
| `currentIndex` | `0` | The active tab. |
| `prevKey`, `nextKey` | `"1"`, `"3"` | Glyphs of the end chips. |
| `labelStyle` | `"tab"` | Type style of the labels; `"hubTab"` for the hub bar. |
| `currentStyle` | `"tabOn"` with `"tab"`, else `""` | Type style of the current tab's label; `"hubTabOn"` for the hub bar. Empty uses `labelStyle`. |
| `pitch` | `0` | Distance from one tab's left edge to the next, as in the hub bar; `0` packs the tabs with a fixed gap. |
| `span` | `0` | Width from the outside of one end chip to the outside of the other, as in the hub bar; `0` lets the tabs decide it. |
| `drop` | `Tokens.shape.tabDrop`; with a `lens`, `Tokens.shape.tabDropLens` of `labelStyle` | How far the labels' centre line is under the chips'. |
| `lens` | none | One of `Tokens.shape.lens`: tabs and end chips slope and follow the curve (an `NcTilt` each). |
| `slide` | `true` with `labelStyle` `"hubTab"` | The focus underline slides to the new tab (`NcUnderlineSlide`); settings tabs swap on one frame. |
| `moved(index)` | signal | The user picked another tab. |

```qml
NcTabStrip { model: [strings.sound, strings.display]; currentIndex: tab; onMoved: index => tab = index }
```

## NcMenuItem

Menu row: text only. Selected, focused or pressed it gets the cyan frame with
the hatched chip and a glyph block. When the list's selection lands on it
(`selected` or `hasCursor`) it plays the menu fill flash (`NcFillFlash`).

| Property | Default | Meaning |
|---|---|---|
| `text` | `""` | Label, drawn in caps; cut with an ellipsis when the row is narrower. |
| `tag` | `""` | Short status at the right end (`"ON"` for a checked choice): a solid cyan block with dark caps, in place of the glyph block. |

```qml
NcMenuItem { text: strings.capture; hasCursor: ListView.isCurrentItem; onActivated: root.run(index) }
```

## NcMenuColumn

The left glass column of the main menu and the pause menu (`main-menu`,
`pause`): the screen behind dimmed (`menuColumn.scrimAlpha`), the `NcGlass`
pane down the full height, the brush wordmark with its `NcGlow` and its
`NcSliceGlitch`, and the version line at the foot, all at
`Tokens.shape.menuColumn`. `nc77.menu` and `nc77.power` both draw their column
with it; the list and the hints are the host's. Fill the window with it.

| Property | Default | Meaning |
|---|---|---|
| `wordmark` | `""` | URL of the brush wordmark art the host ships; empty draws none. |
| `version` | `""` | The version line; empty draws none. |
| `versionBaseline` | `menuColumn.versionY` | Its baseline, canvas px. |
| `glassWidth` | `menuColumn.glassWidth` | Width of the glass; a host with wider rows widens it. |
| `dim` | `menuColumn.scrimAlpha` | The dim over the screen behind; 0 draws none and lets clicks outside the glass through. |
| `glass` | | The pane (read-only), for placing things against it. |

`dismissed()` is a click on the dimmed screen outside the glass; `play()`
glitches the wordmark in.

```qml
NcMenuColumn { anchors.fill: parent; wordmark: Qt.resolvedUrl("wordmark-brush.svg"); version: "4.5.0"; onDismissed: root.close() }
```

## NcListRow

Framed list row with an edge bar, a title, a subtitle and a tag. Selected it
fills red and the title turns cyan. When the list's selection lands on it
(`selected` or `hasCursor`) it plays the settings-row fill flash
(`NcFillFlash`).

| Property | Default | Meaning |
|---|---|---|
| `text` | `""` | Title, drawn in caps. |
| `subtitle` | `""` | Second line, in smaller caps (`rowSub`), at the bottom edge; gold while the row is selected. The row is taller with one. |
| `tag` | `""` | Boxed gold tag at the right. |
| `icon` | none | Icon before the text; larger in a row with a subtitle. |

```qml
NcListRow { text: name; subtitle: status; selected: ListView.isCurrentItem; onActivated: root.pick(index) }
```

## NcCard

The tinted, outlined panel dialogs and tooltips sit on. Children go in the
body, right of the lip and under the title. Not an `NcControl`.

| Property | Default | Meaning |
|---|---|---|
| `title` | `""` | Title line with a rule under it; empty draws none. |
| `accent` | `"red"` | `"red"` or `"cyan"` (tooltips and live panels). |
| `lip` | `Nc.px(Tokens.shape.rowPitch)` | Width of the lighter band down the left edge; `0` draws none. |
| `padding` | `Nc.px(Tokens.shape.chamfer.lg)` | Space around the body. |
| `fx` | `Nc.fxOf()` | Outline bloom, title glow and scanlines. |
| `unfold` | none | An `NcUnfold` that opens and closes it: the lip grows down, the box widens, title and body fade. None, or one at rest, draws the card as it is. |

```qml
NcCard { title: strings.replace; NcLabel { text: strings.replaceBody; style: "body" } }
```

## NcConfirm

The confirm dialog of `confirm-save` (DESIGN.md section 5), whole: a dimmed
backdrop, the red card (`NcCard`) with a holo icon in a faint well and the
message, and under it, right-aligned and running past the card's edge by
`Tokens.shape.dialog.button.overhang`, CONFIRM and CANCEL as dialog buttons
with their key chips. It fills its host's window and lays itself out from
`Tokens.shape.dialog`. A `FocusScope`; the gallery's Dialog page (9) shows it
at rest, and `{"confirm": {...}}` summons it live over the desktop (see the
gallery's `LiveConfirm.qml`).

| Property | Default | Meaning |
|---|---|---|
| `text`, `detail` | `""` | The question and, on a second line, what follows from it. Plain text. |
| `kind` | `"destructive"` | `"destructive"`: the keyboard starts on CANCEL. `"confirm"`: on CONFIRM. |
| `icon` | `""` | An `NcHoloIcon` name; empty takes the kind's (`warning-beacon`, `storage-card`). |
| `confirmText`, `cancelText` | `"Confirm"`, `"Cancel"` | Button labels (drawn in caps). |
| `dim` | `Tokens.shape.dialog.dim` | Backdrop opacity; `0` draws none and leaves clicks outside the dialog to the host. |
| `cardY` | `-1` | Top of the card; negative centres card and buttons on the screen. |
| `shown` | `false` | On screen. `open()`/`close()` drive it; a sheet showing the dialog at rest sets it. |
| `current` | by kind | The button the keyboard is on: 0 CONFIRM, 1 CANCEL. |
| `result` | `""` | `"confirmed"` or `"canceled"` once answered. |
| `cardRect`, `confirmAt`, `cancelAt` | read-only | Where the card and the buttons' centres are, for a host's tests. |
| `open()`, `close()` | functions | Open plays `NcUnfold` (backdrop, lip, box, content, buttons) and takes the keyboard on the first frame; close plays the unfold's close. |
| `confirmed()`, `canceled()`, `closed()` | signals | The answer, at once; `closed()` when nothing of the dialog is left. |

Keys: Enter answers with the current button, Esc cancels, Left and Right pick
a button, Tab and Shift+Tab swap. Mouse: a click on a button answers with it,
a click on the backdrop cancels. The host's layer blurs what the backdrop
leaves see-through (theme `hyprland.lua` blurs every `nc77-*` namespace).

```qml
NcConfirm {
  anchors.fill: parent
  icon: "power-cell"
  text: strings.shutDownAsk
  detail: strings.shutDownDetail
  onConfirmed: run(["systemctl", "poweroff"])
  onClosed: host.dismiss()
}
```

## NcProgress

A thin track with a brighter fill. Not an `NcControl`.

| Property | Default | Meaning |
|---|---|---|
| `from`, `to` | `0`, `1` | Range. |
| `value` | `0` | Position. |
| `showLabel` | `false` | Percent at the right end. |
| `caution` | `false` | Gold fill with hazard stripes. |
| `color` | red, or gold with `caution` | Fill colour; pass `Tokens.color.green` for a positive value. |
| `thickness` | `Nc.line(Tokens.shape.strokeStrong * 2)` | Track height. |
| `fx` | `Nc.fxOf()` | Glow on the fill. |

```qml
NcProgress { value: battery; showLabel: true; caution: battery < 0.2 }
```

## NcScrollbar

A thin dim track with a brighter thumb. Drag, click, the wheel and Up/Down
move it.

| Property | Default | Meaning |
|---|---|---|
| `flickable` | `null` | The view to follow and scroll. |
| `position`, `size` | from `flickable` | Thumb start and length, 0..1, when there is no `flickable`. |
| `stepSize` | `size / 4` | Step of a key press or wheel notch. |
| `moved(position)` | signal | The user asked for this position (no `flickable`). |

```qml
NcScrollbar { flickable: list; anchors.right: parent.right; height: list.height }
```

## NcTile

An inventory-style slot: outlined, cut bottom-right, bracketed, with an icon
and a caption. Selected it turns cyan.

| Property | Default | Meaning |
|---|---|---|
| `icon` | none | Icon in the middle, tinted. |
| `image` | none | Full-colour picture in the middle instead (an app's own icon), drawn untinted; used when there is no `icon`; a disabled tile draws none. |
| `text` | `""` | Caption inside the bottom edge. |
| `badge` | `""` | Small count at the top right. |

```qml
NcTile { icon: Qt.resolvedUrl("kit/icons/grid.svg"); text: strings.apps; onActivated: root.open("apps") }
```

## NcThumb

A picture in a frame (the wallpaper on the hub's Graphics tab): it fills the
frame, cut to it, and the bracket corners turn cyan with the focus look.
`Tokens.shape.thumb` big: two settings rows tall, at 16:9.

| Property | Default | Meaning |
|---|---|---|
| `source` | none | URL of the picture; empty, or the thumb disabled, shows the frame alone. |

```qml
NcThumb { source: "file://" + wallpaper; onActivated: root.openPicker() }
```

## NcReadout

The settings field showing something it takes no input for, centred where a
selector shows its value: a reading (cyan text, with a level bar where the
selector has its pips) or a key binding (`key-bindings`: the key's chip in
the middle of the field). Not a control: it takes no focus. Gallery page 5.

| Property | Default | Meaning |
|---|---|---|
| `text` | `""` | The reading. |
| `level` | `-1` | 0..1 draws the level bar under it; below 0 none. |
| `chords` | `[]` | A binding: chords, each a list of keys `{ label }` or `{ icon }`. Chips of a chord stand `Tokens.shape.keyChip.gap` apart; chords are parted by a slash. A binding too wide for the field is drawn smaller. |

```qml
NcReadout { text: "87%"; level: 0.87 }
NcReadout { chords: [[{ label: "SUPER" }, { label: "RETURN" }]] }
```

## NcControl and NcField

`NcControl` is the base described above; derive from it for a new control.
`NcField` is the 450x40 field under the selector, slider and text field: give
it the control's `look` and `fx`.

```qml
NcControl { id: c; NcField { anchors.fill: parent; look: c.look; fx: c.fx } }
```

## NcHazard

Hazard stripes: a field of one colour crossed by slanted stripes of another,
clipped to its bounds (the lip of the attention card). Not an `NcControl`.
Gallery page 13 shows it, with the three parts below.

| Property | Default | Meaning |
|---|---|---|
| `fill` | `Tokens.color.red` | The field. |
| `stripe` | `Tokens.color.bg` | The stripes. |
| `pitch` | `Nc.px(Tokens.shape.toast.hazard)` | Distance between stripes. |
| `duty` | `0.5` | Share of the pitch a stripe covers. |
| `angle` | `45` | Slant from the vertical, degrees. |

## NcBanner

The solid achievement banner (level-up, street-cred): a block of colour cut
at the bottom right, a bright line along its top, a dark mark at the left and
dark caps text, with an optional smaller second text. Not an `NcControl`.

| Property | Default | Meaning |
|---|---|---|
| `text`, `detail` | `""` | The caps text and the smaller text after it. Plain text. |
| `icon` | none | URL of the mark at the left (`icons/chevron.svg`). |
| `fill`, `edge`, `ink`, `iconColor` | `cyanSoft`, `cyan`, `cyanDim`, `bgDeep` | Block, top line, text, mark. |
| `style` | `"toastTitle"` | Type style of `text`. |

## NcPortrait

A small picture in a frame (incoming-call: the caller), or an app's icon in
a bracketed box (entering-a-new-area). Without a picture it shows a glyph,
else a letter. Not an `NcControl`.

| Property | Default | Meaning |
|---|---|---|
| `source` | none | Picture URL; `status` is its `Image.status`. |
| `photo` | `false` | Fill and crop (a photo) rather than fit (an icon). |
| `mono` | `false` | Tint a one-colour icon in `color`. |
| `glyph`, `glyphFamily` | `""`, `Tokens.font.family.mono` | Glyph shown without a picture. |
| `letter` | `""` | First letter shown without picture or glyph. |
| `frame` | `"frame"` | `"frame"` (cut outline) or `"brackets"` (corner marks). |
| `color`, `fill`, `size` | `red`, `field`, `Tokens.shape.toast.portrait` | Outline and glyph, the frame's fill, the side. |

## NcCountChip

The "+N" chip under a stack that shows only its first items. Not an
`NcControl`.

| Property | Default | Meaning |
|---|---|---|
| `count` | `0` | Items not shown. |
| `text` | `"+" + count` | Text in the box (pass a localised number). |
| `color`, `fill` | `cyan`, `bg` | Outline and text; fill. |

## Motion

Shared transitions, measured frame by frame from the reference video
(`reference/motion/index.md`, `docs/DESIGN.md` section 6), with their values
in `Tokens.motion`. Rules every one of them keeps:

- Every duration is a token through `Style.duration()`. With animations off
  each jumps to its end state; nothing is left half-way.
- Linear, or the kit's ease-out curve (`Tokens.motion.ease`). No ease-in, no
  bounce. Nothing over `Tokens.motion.maxMs` except the toast build.
- No timers: the steps are animations.
- Value changes (toggle, selector, slider step, settings tab) have no
  component: they commit on the press frame with no tween.
- With effects off they still play (they are motion, not effects), drawn
  without glow; `NcSliceGlitch` alone is an effect and does not play.
- The drivers (`NcUnfold`, `NcPreviewFlash`, `NcBlink`) draw nothing: the
  surface binds its items to their read-only values and calls `play()`,
  `open()` or `close()`. They never touch `visible` or `enabled`.

| Component | Use | API |
|---|---|---|
| `NcBracketMove` | Selection in a list (2a, 2c) | `target` (current row), `persistent` (`false`: drawn only while moving), `color`, `arm`, `thickness`; read-only `settled` (the target one frame after arrival: bind the rows' selected look to it), `moving`; `place()`. The first target is taken without a move. |
| `NcFillFlash` | Row flash after a selection (2a, 2d) | `play()`, `stop()`, `variant` (`"menu"` or `"settings"`), `color`, the row's cuts (`chamfer`, `topLeft` … `bottomLeft`, `tabWidth`, `tabDepth`); `running`, `finished()`. Over the plate, under the text. |
| `NcUnderlineSlide` | Hub tab underline (9a, 9b) | `moveTo(rect)` (first one jumps), `persistent`, `color`; `moving`, `durationFor(px)`. 4-frame hold, then ease-out; hold and slide within `maxMs`. |
| `NcUnfold` | Dialog open and close (8a) | `open()`, `close()`; read-only `dim`, `bar`, `widen`, `content`, `buttons`, `fade` (0..1, all 1 at rest), `running`; `opened()`, `closed()`. Scaled to `maxMs`. |
| `NcPreviewFlash` | Finished state for one frame before a build (8a, 10a) | `play()`, `stop()`, `frames`; read-only `on`, `running`; `finished()` (start the build there). |
| `NcBlockReveal` | Toast label revealed by a block cursor (10a) | `text`, `style`, `color`, `blockColor`, `fx`, `duration`; `play()`, `stop()`, `running`, `finished()`. One line. |
| `NcBlink` | Toast label off for 2 frames (10a) | `play()`, `stop()`, `frames`; read-only `off`, `running`; `finished()`. Toasts only. |
| `NcSliceGlitch` | **Logo or wordmark only** (1b) | `source` (sibling it covers), `fx`, `bands`, `steps`, `maxOffset`, `split`, `seed` (another fixed pattern); `play()`, `stop()`, `running`, `finished()`. Drawn in one pass by `shaders/glitch.frag`. Colour split appears nowhere else in the reference: never use it for rows, tabs, dialogs or toasts. |

```qml
NcBracketMove { anchors.fill: parent; target: rows.itemAt(current) }
NcUnfold { id: unfold }
NcCard { unfold: unfold; title: strings.replace }
NcLabel { id: mark; text: strings.name; style: "screenTitle" }
NcSliceGlitch { anchors.fill: mark; source: mark }
```
