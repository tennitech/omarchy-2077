# T17 Icon set

**Priority** P1 · **Wave** 3 · **Depends on** T03 · **Owns** `icons/omarchy-2077/`, `shell/kit/icons/`

## Outcome
App icons and UI glyphs in one consistent line style that takes the theme's colours (SURFACES.md S25).

## Read first
Upstream `docs/theming.md` "App icons" (file naming by desktop-entry `Icon=`, `.svg.tpl` templates, icon palette roles, preview), `icons/papercraft/` and `icons/arcade/` as structural examples. Screenshots `inventory`, `backpack`, `crafting`, `journal` (tab icons, slot icons), `map` (pins).

## Build
- Style: 64x64 viewBox; a chamfered tile outline (cut bottom-right) in `icon_edge`; glyph drawn with 3px strokes, square caps, 45-degree joins, no curves tighter than needed, in `icon_main` with a single `icon_mark` accent; logos of known apps keep their silhouette, drawn as outline in `icon_main`.
- Cover every icon name upstream's `papercraft` set covers (list them from that directory) as `<name>.svg.tpl`; plus `preview.png` generated with `omarchy-icons-preview`.
- UI glyph set for our own surfaces in `shell/kit/icons/` (same stroke rules, 24x24): workspace app classes (terminal, browser, editor, files, chat, media, generic), network states, volume states, battery states, bluetooth, power actions, chevrons, close, check, warning, the hub tab icons, mouse-button hints (left, right, scroll) as in the game's footer.
- Write the first 8 icons, get them reviewed in a contact sheet, then do the rest in the same hand. A script `tools/icon-sheet` renders the whole set on `bg` at 32, 48 and 96px.

## Done when
- [ ] `omarchy icons set omarchy-2077` works; launcher and dock show our icons; an app without an icon in the set falls back to its own.
- [ ] Contact sheet: consistent stroke weight and optical size across the set at 32px; all templates render under a second light theme without unreadable results (roles, not hard-coded colours).
- [ ] No embedded raster, no fonts in SVGs, each file under 4 KB.
