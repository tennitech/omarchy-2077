# Reference material (private)

Everything in this directory is reference for building and reviewing. None of it ships, and `tools/export-public` removes the whole directory. The game screenshots and video are copyrighted by their owners and are here only for private study; do not copy pixels from them into the product.

| Path | What |
|---|---|
| `screenshots/*.png` | 101 screenshots of the game's interface, 1920x1080, 256-colour palette PNGs (collected from interfaceingame.com) |
| `catalog.md` | Text index: one entry per screenshot (kind, components, palette, shapes, type, which desktop surface it informs, priority, details worth copying) |
| `measurements.md` | Colours and geometry measured from the canonical screenshots with `tools/px.py` |
| `title/omarchy-title.png` (and `.webp`) | Composition reference for the title screen: the owner's mock-up of the game's "press to continue" screen with OMARCHY in pixel lettering. 1672x941, so it is a guide, not an asset; T02 rebuilds it at 4K+ |
| `motion/` | Created by T20: index of transitions in the reference video and frame strips |

## Reference video

A 12-minute 1080p walkthrough of the game's menus (source: YouTube video id `Qe8yMzVIdSA`) is attached to this repository's release tagged `reference-v1` as `ui-walkthrough-1080p.mp4` (266 MB, too large for git). Fetch it with:

```bash
gh release download reference-v1 --repo tennitech/omarchy-2077 --pattern '*.mp4' --dir reference/video
```

`reference/video/` is git-ignored. Use the video for motion and sound character only (T19, T20).

## Choosing references

Start from `docs/SURFACES.md`, which names the screenshots for each surface. Use `catalog.md` to find more. Always open the PNG itself before implementing; the catalogue was written from a 1280px downscale.

The most important screens, in order: `graphics`, `sound`, `gameplay`, `key-bindings` (settings vocabulary); `main-menu`, `pause` (menu column); `inventory`, `journal`, `backpack`, `vehicles-database` (hub and lists); `confirm-save` (dialog); `level-up`, `entering-a-new-area`, `incoming-call` (toasts); `press-to-continue`, `breaching` (title); `messages`, `breach-protocol` (computer-screen variant).
