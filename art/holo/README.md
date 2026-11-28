# Holographic object icons

Small isometric objects for the large icon slot in dialogs and `info` toasts (issue #50, working name `NcHoloIcon`). Original drawings; nothing here is traced from a reference screenshot.

| File | Object | Use |
|---|---|---|
| `storage-card.svg` | one thin flat card (thickness about 1/8 of the long side) with a chamfered near corner, a dark recessed label stripe with microbars along the far long edge, contact pads on the near short end, an index mark in the far corner | save, overwrite, disk |
| `power-cell.svg` | chamfered cell with terminal cap, charge bars, bolt | shut down, battery |
| `network-node.svg` | hub block linked to four satellite blocks | Wi-Fi, VPN, network |
| `package.svg` | lidded box with tape band and up arrow | updates |
| `warning-beacon.svg` | low plinth, lit chamfered lamp prism with exclamation mark on its front face, cap, light rays | critical |
| `display-panel.svg` | screen slab on neck and base plate | display, monitor |

## Generated layers

`tools/gen-holo` splits each file into the images `NcHoloIcon` draws (`shell/kit/icons/holo/`: the whole drawing, the body without `scan`, `edges` alone, and the faces as a solid mask). Run it after changing a file here; `tools/check` fails while they differ.

## Layers

Every file has the same groups, in paint order, so a component can colour, fade or animate each one on its own:

| id | Contents |
|---|---|
| `edges-back` | every edge of each main volume, hidden rear edges included, at 0.12 opacity and 0.8 wide; painted first, so behind the near-solid faces it only hints at the far side. Empty on the storage card, where the slab is too thin for a rear edge to show without crossing the top face |
| `faces-side` | visible side faces, one path per shade (left, chamfer, right; `lit-*` shades on the beacon lamp) |
| `faces-top` | upward faces, filled with the `top-sheen` gradient |
| `scan` | dark gaps across the top faces only, 3 units apart, already cut to the visible faces (no clip path) |
| `edges` | visible edges at full strength: a 0.8 path for inner edges, a 1.2 path for the outline, and a short highlight on the middle of each main volume's top-front edges |
| `detail` | surface marks: label window, contacts, bars, ports, arrow, bolt, exclamation, rays |

Hidden surfaces are removed geometrically: a face partly behind a nearer block carries an even-odd hole, and hidden edges are cut, so no group depends on another being painted over it.

## Grid and light

- viewBox `0 0 120 120`, object centred, at least 9 units clear on every side for the consumer's glow.
- 2:1 isometric: one world unit along u is (+1.4, +0.7), along v is (-1.4, +0.7), up is (0, -1.4). All six share this scale, so the objects are drawn at one size.
- Light from the upper left: top faces brightest, left-facing sides middle, right-facing sides darkest, 45-degree chamfers between them.
- Faces are lit solids that let a little of the ground through, separated by value: top 0.92 to 0.78 (`top-sheen`), left 0.55, chamfer 0.45, right 0.32, all of `color.red`. The emitting beacon lamp is brighter still (0.95, 0.86, 0.70). Thin bright edges outline the planes.
- Marks on a top face are dark (`color.redDark` or `color.bg`), so they read on the bright top: the card's label stripe, the package tape. Lit marks (`redHot`) sit on the darker side faces.
- Hard corners only: straight paths, `stroke-linejoin="miter"`, `stroke-linecap="square"`, no arcs.
- Stroke widths: outline 1.2, inner edges 0.8, rear edges 0.8, top-front highlight 1.2, detail lines 0.7 to 1.6, scan gaps 0.6.
- The pale marks (index mark, bolt, hub light, arrow, exclamation, cursor bar) are the only near-white fill in each icon. No cyan.

## Renderer limits

Only what Qt SVG (SVG Tiny 1.2) draws: plain paths, `fill-opacity`, `stroke-opacity`, `fill-rule="evenodd"`, one `linearGradient`. No `filter`, `mask`, `clipPath`, `opacity` on groups, CSS or text. The glow belongs to the consumer (`NcGlow` on the `edges` layer), not to these files.

## Colours

The app icon templates (`icons/omarchy-2077/*.svg.tpl`) have only the four single-tone `icon_*` slots, which is not enough for shaded art, so these files carry the exact token values from `design/tokens.json`. To template them, replace each value with its token:

| Value | Token | Where |
|---|---|---|
| `#FF6159` | `color.red` | all face fills (by opacity), `top-sheen`, `edges-back` |
| `#FF7167` | `color.redHot` | edges, contacts, bars, ribs, rays and other lit marks |
| `#431618` | `color.redDark` | card label stripe walls and grip ribs, package tape, display screen |
| `#D6EEEA` | `color.paper` | the pale marks, and the top-front highlight at 0.5 opacity |
| `#0E0E17` | `color.bg` | `scan` gaps on the top faces, at 0.18 opacity; the floor of the card's label stripe |

A cyan variant, if one is ever wanted, is the same files with `red`, `redHot`, `redDark` swapped for `cyan`, `cyanHot`, `cyanFaint`.
