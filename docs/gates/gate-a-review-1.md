# Gate A review 1: the kit

Reviewed 2026-11-24 against PR #48 (`t04c-gallery-calibration`) and the evidence posted in the Bot chat: the four calibration side-by-sides and blends (Settings, Menu, Hub, Dialog) and the eight component side-by-sides. The nine full gallery pages were not opened one by one.

## Result: PASS, with a required fix list

Shapes, colours, control geometry and type are right. The Settings calibration page overlays the reference almost exactly (toggles, selectors, slider, tab strip, side buttons, DEFAULTS, scroll rail), and the dialog card and selected menu item are equally close. Someone who knows the game would take the Settings page for a real one.

What is not there yet is material and ornament: the glass, the bloom and the decorative microtext that make the game's screens look lit rather than drawn. Those are kit problems, so they are fixed in the kit before the surfaces that depend on them start.

Merge #48 and record Gate A as passed. Items 1 to 4 below go into one `kit:` PR and must merge before T06 (menu) and T11 (session menu, OSD, dialog) start. T05 and T07 may start without waiting. Items 5 to 8 go in the same PR if they fit, otherwise one issue each.

## Differences, worst first

| # | Where | Difference | Kind |
|---|---|---|---|
| 1 | `gallery-menu`, left column | Our glass column is one flat fill. The reference is a material: horizontal scanlines with uneven streaks, a brighter vertical edge line on each side, the blurred scene showing through, darker toward the bottom. This is the single biggest gap; the menu and session menu are built on it | kit (`NcScan`/glass) |
| 2 | every page; clearest in `kit-8-key-hints` and `kit-4-tab-strip` | Bright text and lines in the reference bloom: a soft halo of the same colour, which also makes strokes read heavier. Ours are crisp and flat, so red text looks thinner and paler although the colour token is right. Give `NcLabel`, `NcRule` and control outlines the measured glow by default at FX level subtle; keep FX off exact | kit (`NcGlow` defaults) |
| 3 | `kit-8-key-hints`, `kit-4-tab-strip`, hub tabs (the 10 positions over 2px) | Our text runs wider than the reference at the same size, so hint bars and tab strips drift. Do not accept this as "the font is wider": measure the reference advance per style and add a tracking (or horizontal scale) value per type style in `design/tokens.json` until label widths match within 2px | tokens + kit |
| 4 | `gallery-menu`, below the rule | Reference has two blocks of microtext under the version line and a microtext label above the rule; ours has the rule and number only | kit (`NcMicro` in the menu column) |
| 5 | `gallery-hub`, screen edges | Reference has vertical microtext columns down both screen edges and a barcode block top-left; ours has none. Add as an optional frame ornament component used by fullscreen surfaces | kit (new ornament) |
| 6 | `kit-6-list-row`, `gallery-hub` | List header: ours has a bright red outline all round; the reference is a dark band with a faint edge. Row: reference has the tag ornament and numbered badge left of the row; ours has only the accent bar | kit (`NcListRow`, header) |
| 7 | `gallery-hub` list row | Row title is a muted grey-cyan in ours; reference is pale `paper`-like and brighter | kit/token choice |
| 8 | `gallery-settings`, bottom-left | Reference has faint microtext and a small marker along the bottom edge; ours has a small block at the far left only | kit (ornament) |

Also still open from the builder's own report: 1 of 56 colour samples off. Name it in the PR and fix it or explain it.

## Not judged here

Motion, sound and the screen-level effects (curvature, grain, fringe) are outside Gate A. Motion timing is to be measured from the reference video before the surfaces are built (see the Bot chat order of the same date).
