# Holographic object icons

Small isometric objects for the large icon slot in dialogs and `info` toasts (issue #50, working name `NcHoloIcon`). Original drawings; nothing here is traced from a reference screenshot.

| File | Object | Use |
|---|---|---|
| `storage-card.svg` | storage card with chamfered corner, recessed label window, contact strip | save, overwrite, disk |
| `power-cell.svg` | chamfered cell with terminal cap, charge bars, bolt | shut down, battery |
| `network-node.svg` | hub block linked to four satellite blocks | Wi-Fi, VPN, network |
| `package.svg` | lidded box with tape band and up arrow | updates |
| `warning-beacon.svg` | base, lit lamp housing with exclamation mark, cap, light rays | critical |
| `display-panel.svg` | screen slab on neck and base plate | display, monitor |

## Layers

Every file has the same groups, in paint order, so a component can colour, fade or animate each one on its own:

| id | Contents |
|---|---|
| `faces-side` | visible side faces, one path per shade (left, chamfer, right; `lit-*` shades on the beacon lamp) |
| `faces-top` | upward faces, filled with the `top-sheen` gradient |
| `scan` | faint horizontal lines, 3 units apart, already cut to the visible faces (no clip path) |
| `edges` | visible edges: a 1.0 path for inner edges, a 1.6 path for the outline |
| `detail` | surface marks: label window, contacts, bars, ports, arrow, bolt, exclamation, rays |

Hidden surfaces are removed geometrically: a face partly behind a nearer block carries an even-odd hole, and hidden edges are cut, so no group depends on another being painted over it.

## Grid and light

- viewBox `0 0 120 120`, object centred, at least 9 units clear on every side for the consumer's glow.
- 2:1 isometric: one world unit along u is (+1.4, +0.7), along v is (-1.4, +0.7), up is (0, -1.4). All six share this scale, so the objects are drawn at one size.
- Light from the upper left: top faces brightest, left-facing sides middle, right-facing sides darkest, 45-degree chamfers between them.
- Hard corners only: straight paths, `stroke-linejoin="miter"`, `stroke-linecap="square"`, no arcs.
- Stroke widths: outline 1.6, inner edges 1.0, detail lines 0.8 to 1.6, scan lines 0.6.

## Renderer limits

Only what Qt SVG (SVG Tiny 1.2) draws: plain paths, `fill-opacity`, `stroke-opacity`, `fill-rule="evenodd"`, one `linearGradient`. No `filter`, `mask`, `clipPath`, `opacity` on groups, CSS or text. The glow belongs to the consumer (`NcGlow` on the `edges` layer), not to these files.

## Colours

The app icon templates (`icons/omarchy-2077/*.svg.tpl`) have only the four single-tone `icon_*` slots, which is not enough for shaded art, so these files carry the exact token values from `design/tokens.json`. To template them, replace each value with its token:

| Value | Token | Where |
|---|---|---|
| `#FF6159` | `color.red` | `top-sheen` bottom stop, label bars on the card and display, beacon lamp chamfer and right face |
| `#FF7167` | `color.redHot` | edges, scan lines, `top-sheen` top stop, contacts and lit marks, beacon lamp left face |
| `#AE3B36` | `color.redMid` | left-facing sides |
| `#932D2A` | `color.redDim` | chamfer sides, card label window side wall |
| `#7E2626` | `color.redRow` | right-facing sides, card label window back wall |
| `#431618` | `color.redDark` | card label window, display screen |
| `#D6EEEA` | `color.paper` | small bright marks (index mark, terminal, hub light, arrow, bolt, exclamation, cursor bar) |

A cyan variant is the same files with the red family swapped for `cyanHot`, `cyan`, `cyanDim`, `cyanFaint` in the same roles.
