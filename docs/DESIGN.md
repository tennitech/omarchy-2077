# Design language

This is the visual contract. It describes the game's interface as rules an implementer can check, so that the result does not depend on the implementer's taste. Numbers are px on a 1920x1080 canvas unless stated; values live in [`design/tokens.json`](../design/tokens.json) and nowhere else. Image names refer to `reference/screenshots/<name>.png`.

**The bar for "done" on any surface:** put our screenshot next to the reference at the same scale. Someone who knows the game should take ours for a screen from the game they have not seen yet. Colour, type, line weight, corner cuts, spacing rhythm and small decorations must all hold up at 200% zoom.

## 1. The five things that make it look like the game

If a surface gets these five right it reads as the game; if it misses one it reads as "a red theme".

1. **Two-colour logic.** Coral red `#FF6159` is the resting state of everything: labels, outlines, rules, inactive tabs. Cyan `#5EF6FF` means "this is live": the selected item, the active tab, the key you can press, the value you can change, ON. Gold `#FFD741` is for objectives, currency and NEW tags. Green `#1DED83` is for positive numbers. Nothing else carries meaning. There is no white UI text except section headers and long body text on computer screens (`#D6EEEA`). App icons (S25) are the one place where cyan is the resting colour: they are static files that cannot change on hover, so each is a slot framed in red (`icon_red`) holding a cyan glyph (`icon_main`) with one yellow mark (`icon_mark`), like the game's item slots (owner decision, issue #28).
2. **Dark, red-tinted depth.** Backgrounds are near-black navy (`#0E0E17`) with a red wash that is strongest at the top of the screen (`#37131C`) and gone by mid-height. Surfaces are translucent over a blurred scene, never opaque grey boxes.
3. **Hard geometry.** No rounded corners. Rectangles have 1px outlines and one or two 45-degree cut corners (usually bottom-right, 6 to 16px). Long thin rules, small notches, bracket corners on tiles. The only rounded thing in the whole UI is the key-hint chip (3px radius).
4. **Rajdhani, set tight.** Squarish condensed sans. Menu items, tabs and headings in capitals; setting labels and body in mixed case. Medium weight for most text, SemiBold for headings and values.
5. **Signal noise.** Faint horizontal scanlines over fills, a soft glow around cyan and red light sources, 1px chromatic fringe on bright edges, tiny unreadable technical text in corners and along edges, and a slight outward bow to long horizontal lines. Subtle: at 100% you feel it, at 200% you see it.

## 2. Colour

Roles, not swatches. Use the token named in the middle column.

| What | Token | Notes |
|---|---|---|
| Resting text, outlines, rules | `red` | |
| Hovered resting text | `redHot` | brightens, never changes hue |
| Resting menu item text on the glass column | `redMenu` | deeper than `red`; sampled from `main-menu` |
| Disabled or far-background text, inactive outline | `redDark`, `redMid` | |
| Solid red control fill (OFF half, selected hub row) | `redDim`, `redRow` | text on it is `red` brightened to `#FF8A80` or dark `bg` for small caps |
| Selected/focused/active, key chips, values | `cyan` | |
| Glowing active tab or title text | `cyanHot` with `cyan` glow | |
| Solid cyan fill (ON half, primary button hover, banner) | `cyan`, `cyanSoft` | text on it is `bg` (dark), never white |
| Objectives, currency, NEW, caution | `gold` | |
| Positive, success | `green` | |
| Destructive confirm | `red` fill at 24% + `red` outline | see dialog |
| Screen background | `bg` + top gradient `bgRedTop` | |
| Control field | horizontal blend `field` to `fieldAlt` | 1px `redDark` outline |
| Section band | `band` + 1px `cyanDim` hairline on top | |

Rules:

- Never place cyan text on a red fill or red text on a cyan fill.
- Glow is additive light of the element's own colour (blur 12, alpha 0.55), applied to cyan actives, the red bar rule and the wordmark only.
- Bloom is the soft halo every bright stroke has: text, lines, outlines, key chips and icons in red, cyan, paper or gold (`shape.bloom`; Gate A review 1, item 2). It is on at FX subtle and above and absent with FX off. Dim colours (`redMid`, `redDark`, `cyanDim`) do not bloom.
- The lime/teal pair (`lime`, `teal`) belongs to the breach-protocol look and is used only by the terminal-ui variant (terminal headers, the dev gallery, optional lock variant). Do not mix it into menus.
- Marketing yellow `#FCEE0A` appears only on the wordmark.

## 3. Type

| Style | Size / weight | Case | Colour at rest | Reference |
|---|---|---|---|---|
| Menu item | 27 / 500 | CAPS | redMenu; selected cyan | `main-menu`, `pause` |
| Settings tab | 24 / 500 | CAPS | red; active cyanHot + glow | `graphics`, `sound` |
| Hub tab | 18 / 500 | CAPS | red; active cyanHot + icon | `inventory`, `journal` |
| Panel heading | 26 / 600 | CAPS | red | `inventory` (WEAPONS) |
| Section band | 22 / 600 | Mixed | paper | `graphics` (Basic, Advanced) |
| Setting label | 22 / 500 | Mixed | red | `graphics` |
| Control value | 20 / 600 | Mixed, ON/OFF caps | cyan | `graphics` |
| Body | 22 / 500, line 1.3 | Mixed | red (menus) or paper (computer screens) | `journal`, `messages` |
| Big numeral | 30 / 500 | | cyan | `inventory` (LEVEL) |
| Key-hint label | 20 / 500 | Mixed | red | footer of every menu |
| Microtext | 9 / 500 Orbitron | CAPS, tracked | redDark or redMid | corners of every menu |

- Rajdhani has no italic; never fake one. Numerals are not tabular, so right-align numeric columns and give changing numbers a fixed-width box.
- Sizes are estimates from the screenshots. T04 calibrates each style by overlaying our render on the reference crop, then freezes the tokens. After that nobody changes a size locally.
- Minimum body size on a real display is 13px at scale 1; if scaling would go below it, clamp and let layout grow.

## 4. Shape vocabulary

Every surface is built from these primitives (the kit, `shell/kit/`). Build them once; do not hand-draw variants in surfaces.

| Primitive | Geometry | Used for |
|---|---|---|
| `NcCutRect` | Rectangle with per-corner chamfer sizes, optional 1px outline, optional fill gradient, optional scanline overlay | everything |
| `NcFrame` | `NcCutRect` outline only, with optional tab notch on an edge and optional double line | cards, dialogs |
| `NcBrackets` | Four L-shaped corner marks, 1px, arm 10 to 14 | tiles, selected thumbnails, minimap |
| `NcRule` | 1 or 2px line, optional end notches, optional sag (circular arc with given sagitta), optional glow | bar rule, separators |
| `NcKeyChip` | 26px square, 1.5px cyan outline, radius 3, key glyph centred; mouse variants are drawn icons | hints |
| `NcHintBar` | Row of `[chip] Label` pairs, right-aligned, 28px gap | footer of every fullscreen surface |
| `NcLabel` | Text with a style name from section 3; handles caps, tracking, glow | all text |
| `NcMicro` | Block of generated microtext (hex pairs, serials, tiny barcode bars) seeded by a string so it is stable | decoration |
| `NcScan` | Scanline + noise overlay (shader), clipped to its parent shape | fills |
| `NcGlass` | Glass pane of a menu column: tint, streaked scanlines, side lines, spill (shader) | flat fill + outline |
| `NcGlow` | Coloured blur behind an item | actives |
| `NcSelector` | Field 450x40 with `◁ value ▷`, small pip row under the value showing position | settings |
| `NcToggle` | Two halves 222x38 with 6px gap: `OFF | ON`; the chosen half is solid (red for OFF, cyan for ON) with dark text, the other is a ghost outline with dim text; chamfer on the outer bottom corners | settings |
| `NcSlider` | Field 450x40, numeric value centred, a solid red thumb block 40 wide with a chamfered top-left corner that marks the position | settings, OSD |
| `NcButton` | Outline button, label cyan caps, chamfer bottom-right; hover fills cyan with dark text; primary variant is filled | DEFAULTS, CRAFT |
| `NcSideButton` | Wider outline button with a key chip at the right end | GAMMA CORRECTION, CONTROL SCHEME |
| `NcListRow` | Row with 6px left edge bar, label, optional right tag; selected = solid `redRow` fill, cyan label | hub lists |
| `NcMenuItem` | Text-only row; selected = 1px cyan frame around the row with a small hatched chip at the right | main/pause menu |
| `NcTabStrip` | Caps tabs with 16px gaps, key chips `[1]` and `[3]` at the ends for previous/next | settings, hub |
| `NcCard` | Translucent tinted fill + frame + title strip | dialogs, toasts, tooltips |
| `NcProgress` | Thin track with solid fill, percent label, optional hazard stripes | uploads, loading |
| `NcScrollbar` | 3px red line, brighter thumb segment | all scrolling |

Measurements already taken from `graphics.png` (see `reference/measurements.md`): label column x=505; control column x=935, width 450; control height 40 (toggle halves 38); row pitch 47; toggle halves 222 with a 6 gap; section band about 40 high spanning x=490 to 1410 with a cyan hairline above; hub bar rule 2px at y=76.

## 5. Layout patterns

- **Fullscreen menu** (`graphics`): tab strip centred at y≈47; content column centred, about 920 wide; side buttons to the right of the column; a single centred button under the list; hint bar bottom-right at y≈1000; microtext block top-left and bottom-left; thin scrollbar at the right edge of the column.
- **Hub** (`inventory`, `journal`): top bar with stats left (big cyan numeral + caps label, thin progress under it), tabs centre with icons, resources right; 2px red rule with glow under it across the full width; content below in 2 or 3 columns with caps headings.
- **Left glass column** (`main-menu`, `pause`): a 310px wide red-tinted translucent column at x≈90 running the full height, wordmark at the top, menu list below, version microtext at the bottom; the rest of the screen is the blurred scene.
- **Dialog** (`confirm-save`): centred card, red glass fill, 1px red outline, cut bottom-right, icon at the left, two lines of text; buttons are a separate row below the card, right-aligned to it, each with a key chip.
- **HUD corners** (`gameplay`, `hotspot`): top-right minimap in a bracketed frame with a caption strip under it; below it the objective tracker in gold; top-left identity mark; bottom-right tickers; top-centre a one-line marquee. All HUD corner items are tilted a few degrees toward the screen centre.
- **Toast** (`level-up`, `entering-a-new-area`, `incoming-call`): a small icon box, a tiny caps category line (gold or red), then the title in larger caps; or a solid cyan banner with dark text for achievements.

## 6. Motion

The reference video (`reference` release asset, see `reference/README.md`) is the authority. T20 measured it frame by frame: frame numbers, durations and strips are in `reference/motion/index.md`; the values below are rounded from there.

- **Values swap instantly.** Toggle, selector, slider step and settings tab: one frame, no slide, no fade. Commit on the press frame.
- **Selection is bracket travel.** The four corner brackets travel to the new row in ~80ms; outline and text colour swap on the next frame. First selection: brackets open out from the row's right end in ~65ms.
- **Fill flash** follows a selection arrival by ~130ms: full-row cyan fill (1 or 2 frames to full), held ~65ms, drained to the selected tint and cleared. On a desktop it plays over the already-changed control and never delays it.
- **Hub tabs** swap label colours at once, cut the page and fade it in; the underline slides to the new tab (longer moves take longer). Settings tabs do not slide.
- **Dialogs unfold** in order: backdrop dims, left accent bar grows vertically, box widens from the left, content fades, buttons fade last. Scaled to 300ms total, focusable from the first frame.
- **Preview flash:** a dialog or toast shows its finished state for one frame, vanishes, then builds.
- **Block-cursor reveal:** toast labels are revealed by a solid block running ahead of the characters; not a plain type-on.
- **Slice glitch with colour split is for the logo/wordmark only** (~130ms, horizontal bands offset with colour fringing). Nothing else glitches in or splits colour. One exception: the holographic object icon (`NcHoloIcon`) shows a plain 2px colour split on appear, no slice bands, that settles in ~130ms.
- **Blink** only on toasts: the label goes off for 2 frames after its reveal; the title dims briefly after it appears.
- **Exits are faster than entrances:** dialogs fade out in ~100 to 170ms, toasts in ~170ms; submenus show a 3-frame ghost offset left, then cut.
- **Idle life:** a faint streak steps under bottom microtext (~12 steps/s) and edge microtext flickers for single frames. All idle motion stops when animations are off, on battery, or with a fullscreen window.
- **Upstream rules still apply:** durations through `Style.duration()`, nothing over 300ms except the login intro and the toast build (it never blocks input), no bounce, no ease-in.

## 7. Sound

Short, dry, synthetic. Hover is a 30 to 60ms tick; select is a two-part click with a low thump; open is a rising filtered sweep; back/close falls; toggle on and off are the same sound a third apart; notify is a three-note digital chirp; error is a low double buzz. Nothing longer than 400ms except boot. See the event list in `tokens.json`. The pack we ship is original (synthesised by `tools/gen-sfx`). A user who owns the game can import their own extracted sounds locally with `omarchy-2077 sfx import <dir>`; those files are never committed (see `docs/RESEARCH.md` on fan-content rules).

## 8. Branding

- The **title screen** (session splash, SDDM logo, Plymouth logo, lock background) shows the word OMARCHY in Omarchy's own blocky pixel lettering, composed like `reference/title/omarchy-title.png`. That is the only place the pixel wordmark appears.
- Everywhere else that the game would show its wordmark (top of the launcher column, About, screensaver), show **OMARCHY in the game's slashed brush-lettering style, in yellow `#FCEE0A`**, drawn by us as an SVG. The game's own wordmark, the names "Cyberpunk" and "2077" as a logo, corporation logos and character art are not used anywhere.
- In-world proper nouns from the game (corporations, districts, characters) do not appear in shipped UI text. The theme, the icon set and every other shipped directory are named `omarchy-2077` (shown as "Omarchy 2077"): the forbidden-name scan covers paths too, so no in-world place name is used even internally.

## 9. What we leave out

Weapons, combat, health, inventory of items, perks, crafting, quests as game concepts. Their **layouts** are reused for desktop things (inventory grid becomes the app grid, journal list becomes notification history, weight/currency slots become memory/battery), but no weapon imagery or combat wording ships.

## 10. Accessibility and comfort

Red body text on near-black is tiring for long reading, so long-form text surfaces we control (terminal, editor, notification bodies longer than two lines) use `paper`. FX level, SFX volume, idle motion and reduced-motion follow Omarchy's own toggles and are all switchable from the hub. A `omarchy-2077-calm` variant (same shapes, FX off, no idle motion, paper text in menus) is a P2 deliverable.
