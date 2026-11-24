---
name: visual-qa
description: Compare a screenshot of an Omarchy 2077 surface with its game reference and produce a scorecard. Use before opening any PR that changes how something looks, and when reviewing someone else's visual PR. Triggers - visual check, compare with reference, scorecard, side-by-side, review screenshot, fidelity.
---

# Visual QA

The goal is that a person who knows the game would take our surface for a screen from it. You are checking a picture against a picture. Reading code does not count.

## Steps

1. **Get both images at the same scale.** Capture ours at 1920x1080, scale 1, FX off (`tools/shots scenes <scene>`). The reference is `reference/screenshots/<name>.png`. Make `tools/sxs <ref> <ours> out/sxs/<scene>.png` and, for layout work, a crop of the matching region from each (`--crop x,y,w,h`).
2. **Open the side-by-side and look at it.** Then open 200% crops of at least three regions: a block of text, a control, a corner or edge.
3. **Measure, do not guess.** `tools/px.py at <png> x,y …` for colours at the sample points your task names; `tools/px.py row|col` for edge positions and sizes. Compare with `design/tokens.json` and `reference/measurements.md`.
4. **Walk the checklist** below and write the scorecard.
5. **Fix and repeat** until the objective rows pass. Three rounds is normal.

## Checklist: the differences that give a copy away

- Colour: is resting text exactly `red`, live things exactly `cyan`? Any white, grey or blue that the reference does not have? Are fills translucent over a blurred scene rather than flat?
- Corners: any rounded corner at all? Are chamfers on the same corners and the same size as the reference?
- Lines: 1px where the reference is 1px (not 2, not blurry at fractional scale)? Long rules bowed and glowing where the reference's are?
- Type: Rajdhani actually loaded (check, do not assume: a fallback sans looks similar at a glance)? Caps where the reference has caps? Weight, size, tracking, baseline positions matching in the blend overlay?
- Spacing rhythm: row pitch, column positions, gaps between tabs, margins to screen edges.
- States: selected, hover, focus, disabled all present and distinct, and matching the reference's treatment (cyan frame vs solid red row vs solid cyan fill)?
- Small things: key-hint chips, hint bar bottom-right, microtext blocks, edge bars on rows, pips under selector values, scrollbar style, hatched chip on the selected menu item.
- Atmosphere: red wash at the top of fullscreen surfaces, scanlines over fills, glow on actives. Present but subtle?
- Wrongness: clipped text, overlap, misaligned baselines, stale state, something from stock Omarchy showing through, anything from the game that must not ship (logos, names, weapons).

## Scorecard (paste into the PR)

```
Surface: <name>   Scene: <scene>   Reference: <file>   Build: <commit>
Objective
[ ] Colours at N sample points equal tokens (table attached)
[ ] Geometry within 2px of spec at 1080p (table attached)
[ ] Fonts loaded: Rajdhani / Orbitron confirmed by <method>
[ ] Zero QML warnings in shell log
[ ] Keyboard path complete; hint bar shows real keys
[ ] Animations-off and FX-off verified
[ ] 2560x1440 and scale 2 captured, nothing clipped or blurred
Judged (pass/fail + one sentence each)
[ ] Two-colour logic   [ ] Dark red-tinted depth   [ ] Hard geometry   [ ] Type   [ ] Signal noise
Differences found and fixed this round: …
Differences remaining (with issue links): …
```

## Reviewing someone else's PR

You did not write it, and your job is to find what is different. Start from the reference, not from their description. List at least five concrete observations with coordinates or crops ("tab strip sits 6px lower than reference; inactive tabs are `#E0564E`, token is `#FF6159`"). If you truly find nothing after the full checklist, say which five things you compared and how. Request changes for any objective failure; approve with follow-up issues for at most one judged failure.

## Limits to remember

The reference PNGs are 256-colour palette images, so sampled reference colours are approximate; the tokens (taken from the game's own style values) are the truth for colour. The test VM renders with software GL: shapes and colours are right, frame rates are not.
