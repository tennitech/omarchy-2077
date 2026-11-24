# shell/kit

The drawing primitives every Omarchy 2077 surface is assembled from
(`docs/DESIGN.md` section 4). Controls arrive with T04 slice b.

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
- **No motion here.** The primitives do not animate. Controls animate their
  own properties through `Style.duration()`.
- **Text is plain.** `NcLabel` renders `Text.PlainText`.

Each one is shown in every state by the gallery:
`omarchy-shell shell summon nc77.gallery '{"page":3}'`.

## Nc (singleton)

Scale and pixel snapping, derived from the focused monitor.

| Member | Meaning |
|---|---|
| `dpr` | Device pixels per logical pixel (the monitor scale). |
| `s` | Logical pixels per canvas pixel (output height over 1080). |
| `px(n)` | Canvas px to logical px, snapped to device pixels. |
| `line(n)` | Canvas line width to logical px, at least one device pixel. |
| `snap(v)` | Snaps a logical length to device pixels. |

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

| Property | Default | Meaning |
|---|---|---|
| `color` | `Tokens.color.red` | Line colour. |
| `thickness` | `Nc.line(Tokens.shape.stroke)` | Line width. |
| `sag` | `0` | Sagitta of the bow: positive sags at the centre, negative rises. |
| `fade` | `0` | Length at each end over which the line fades in from nothing; `Nc.px(Tokens.shape.rule.fadeLength)` for a section rule. |
| `notches` | `false` | Short thicker blocks under both ends. |
| `notchLength` | `Nc.px(Tokens.shape.rule.notch)` | Length of each notch. |
| `glow` | `false` | Glow behind the line. |

```qml
NcRule { width: parent.width; thickness: Nc.line(Tokens.shape.barRule.thickness); sag: Nc.px(Tokens.shape.barRule.sagitta); glow: true }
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
after editing the source.

## NcGlow

Coloured blur of another item's silhouette. Declare it before `target`, as a
sibling with the same bounds, so the light sits behind it.

| Property | Default | Meaning |
|---|---|---|
| `target` | `null` | The item to glow. |
| `color` | `Tokens.color.cyan` | Glow colour. |
| `active` | `true` | Draws nothing while `false`. |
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
| `glow` | `false` | Glow behind the text. |
| `glowColor` | `color` | Glow colour. |
| `horizontalAlignment` | `Text.AlignLeft` | As `Text`. |
| `elide` | `Text.ElideNone` | As `Text`; set a `width` with it. |
| `wrapMode` | `Text.NoWrap` | As `Text`; set a `width` with it. |
| `lineHeight` | `1` | Line height multiplier. |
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
