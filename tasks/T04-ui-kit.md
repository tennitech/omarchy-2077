# T04 UI kit and gallery

**Priority** P0 · **Wave** 1 · **Depends on** T02, T03 · **Owns** `shell/kit/`, `shell/plugins/nc77.gallery/`

This is the highest-leverage task in the project. Every surface is assembled from this kit, so its fidelity caps the fidelity of everything. Take the time to calibrate; do not move on with "close enough". It ends at **Gate A**.

## Outcome
The primitives listed in `docs/DESIGN.md` §4 exist as QML components driven only by `Tokens.qml`, and a gallery overlay shows each one in every state next to nothing else, so it can be compared with crops of the game.

## Read first
`docs/DESIGN.md` (all), `reference/measurements.md`, ADR-001. Screenshots at full size: `graphics`, `sound`, `gameplay`, `key-bindings`, `main-menu`, `pause`, `inventory`, `journal`, `vehicles-database`, `confirm-save`, `level-up`, `incoming-call`, `militech-datashard`, `select-difficulty-level`. Upstream `shell/Ui/` for conventions (not to copy the look), `agents/skills/shell-dev.md`, `agents/skills/motion.md`, the make-plugin skill (safety, motion and translation rules).

## Build (three slices; each may be its own session and PR)
**a. Drawing primitives:** `NcCutRect` (QtQuick.Shapes path; per-corner chamfer; fill solid or two-stop gradient; 1px outline that stays crisp at fractional scale), `NcFrame`, `NcBrackets`, `NcRule` (with sag and glow), `NcScan` (fragment shader: scanlines period 3 plus faint noise, clipped to parent), `NcGlow`, `NcLabel` (style by name), `NcMicro` (seeded pseudo-text and bar blocks), `NcIcon` (SVG tinted to a token colour).
**b. Controls:** `NcKeyChip`, `NcHintBar`, `NcSelector`, `NcToggle`, `NcSlider`, `NcButton`, `NcSideButton`, `NcTabStrip`, `NcMenuItem`, `NcListRow`, `NcCard`, `NcProgress`, `NcScrollbar`, `NcTextField` (field look with cyan caret), `NcTile` (bracketed square tile with icon and caption). Each has states: rest, hover, focus (keyboard), pressed, selected, disabled. Keyboard and mouse both work; focus is always visible (cyan).
**c. Gallery and calibration:** `nc77.gallery` overlay with pages (Type, Colour, Primitives, Controls, Cards). Each page lays components out at the exact positions and sizes of a reference screen so a crop can be overlaid: page "Settings" reproduces the `graphics` screen (tab strip, two section bands, eight rows mixing selector, toggle and slider, DEFAULTS, side buttons, hint bar, microtext); page "Menu" reproduces the left column of `main-menu`; page "Hub" reproduces the top bar and a list from `journal`; page "Dialog" reproduces `confirm-save`. `tools/shots gallery` captures all pages and writes side-by-sides and a 50% blend overlay against the reference crops.

Calibrate type sizes, weights, tracking, row pitch and chamfers until the blend overlays line up; then update `design/tokens.json` once (PR `tokens:`) and regenerate.

## Done when
- [ ] Every primitive and control in DESIGN.md §4 exists with all states and appears in the gallery.
- [ ] Gallery pages Settings, Menu, Hub, Dialog: in the 50% blend with the reference, text baselines and control edges coincide within 2px across the page; colours sampled at 12 named points per page equal tokens.
- [ ] No component contains a literal colour, size, duration or font name (`tools/check` token lint).
- [ ] Zero QML warnings; works at scale 1 and 2 and at 2560x1440; animations-off and FX-off paths verified.
- [ ] `shell/kit/README.md` documents each component's properties with a one-line usage example.
- [ ] `tools/gate A` produces the evidence zip.

## Evidence in PR
All gallery pages, the four blends, the sample tables, the gate zip path.

## Gate A
Stop after this task. The coordinator posts the gate evidence under "Needs you" and does not start Wave 2 until `tasks/README.md` records Gate A as passed. If the gate fails, fix exactly the listed differences and resubmit.

## Not in this task
Real data, system integration, surfaces.
