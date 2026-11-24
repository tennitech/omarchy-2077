# T02 Fonts, wordmarks, title art

**Priority** P0 · **Wave** 1 · **Depends on** T01 · **Owns** `fonts/`, `art/`, `theme/unlock.png`, `reference/measurements.md`

## Outcome
The typefaces, the two OMARCHY wordmarks and the title artwork exist as clean, resolution-independent assets that every later task uses.

## Read first
`docs/DESIGN.md` §3 and §8, `docs/RESEARCH.md` (fonts, licences, fan-content rules), `reference/title/omarchy-title.png`, `reference/screenshots/press-to-continue.png`, `logo.png`, `main-menu.png`. Omarchy's brand kit at `https://omarchy.org/brand/` and `logo.svg` / `logo.txt` in the Omarchy repo.

## Build
1. `fonts/`: Rajdhani (400, 500, 600, 700), Orbitron (400, 500, 700), Chakra Petch (400, 600) from their official OFL sources, each with its licence file; `fonts/README.md` with source URLs and checksums. Do not add Blender, Refinery or any font extracted from the game.
2. `art/wordmark-pixel.svg`: OMARCHY in Omarchy's own blocky pixel lettering, redrawn on a pixel grid to match the lettering in `reference/title/omarchy-title.png` (dark letters). Start from Omarchy's official mark where it matches.
3. `art/wordmark-brush.svg`: OMARCHY in slashed, forward-leaning brush lettering in the spirit of the game's wordmark: angular strokes, speed-line overshoots on the first and last letters, yellow `#FCEE0A` fill with a 3px cyan offset shadow. Drawn from scratch as paths. It must read clearly as OMARCHY at 300px wide. It must not trace or reuse the game's lettering; compare side by side with `logo.png` and keep it distinct in letterforms while matching the energy.
4. `art/title/`: the title artwork rebuilt as layers, not as an upscale of the reference image: perspective-tilted panel of cyan and red neon bars, red dot-matrix columns, scratches and dust, thin grid of plus marks top-right, blur falloff toward the bottom. Build it as a QML scene or SVG+filters that renders to PNG at 3840x2160 and 5120x2880 through a script (`art/title/render`), with the pixel wordmark as a separate layer so the same scene yields: `title-with-wordmark.png`, `title-plain.png` (wallpaper 1), and frames for the intro video (T16). The small UI elements in the reference image (`SYSTEM INIT`, `BOOTING...`, `ARCH LINUX`, `HYPRLAND SESSION`) are real UI drawn later by T12, not part of the artwork.
5. `theme/unlock.png`: the pixel wordmark in the form `omarchy plymouth set` expects (check upstream `bin/omarchy-plymouth-set` for size and transparency).
6. Extend `reference/measurements.md` using `tools/px.py`: for `main-menu`, `inventory`, `journal`, `confirm-save`, `level-up`, `incoming-call`, `key-bindings`, `sound` record the positions and sizes of each distinct element (x, y, w, h, colours, text cap heights). T04 calibrates against this file.

## Done when
- [ ] `fc-list` in the VM shows the three families after `tools/vm sync` (installer copies them to `~/.local/share/fonts`).
- [ ] Side-by-side of `title-with-wordmark.png` and the reference title image: same composition, colours within tokens, sharp at 4K.
- [ ] Both wordmarks are single-file SVGs under 40 KB with no embedded raster.
- [ ] `tools/check` passes (no forbidden strings, licences present).

## Evidence in PR
Title side-by-side, both wordmarks rendered at 300px and 1200px, measurement tables.

## Not in this task
The splash UI, the intro video, wallpapers 2 and 3.
