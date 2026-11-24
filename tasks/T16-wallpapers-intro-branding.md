# T16 Wallpapers, intro video, loop, branding text

**Priority** P1 · **Wave** 3 · **Depends on** T02 · **Owns** `theme/backgrounds/`, `art/wallpapers/`, `apps/branding/`

## Outcome
Original wallpapers in the game's visual world, a login cinematic and a living background, all through Omarchy's own background, intro and loop mechanism (SURFACES.md S16, S29).

## Read first
Upstream `docs/theming.md` paragraphs on `backgrounds/`, `intros/`, `loops/` (duration, encoding and first/last-frame rules are strict; follow them exactly). Screenshots `press-to-continue`, `main-menu` (background), `security-systems`, `map`, `breach-protocol`, `neural-transmission`. T02's `art/title/` scene.

## Build
- Three wallpapers rendered from our own procedural scenes at 3840x2160 and 5120x2880 (QML/SVG/GLSL render scripts in `art/wallpapers/`, deterministic): `1-neon-bars` (the title scene without wordmark, calm centre so windows read well), `2-wire-city` (an invented city block map in red wireframe solids with cyan road lines on dark navy, isometric, not a copy of the game's map), `3-data-wall` (dark navy field of dot-matrix columns, thin grid, a few cyan highlights). Keep the central 60% low-contrast; busy detail toward edges. Upstream's rule "never draw wallpapers with code" exists because generated photo-like scenes look bad; these are graphic compositions, so they must be judged by eye at full size and iterated until they look deliberate, not noisy.
- `backgrounds/intros/1-neon-bars.mp4`: 6s, silent; bars sweep in along the perspective plane, two glitch hits, dot-matrix columns type down, settles exactly on the still. `backgrounds/loops/1-neon-bars.mp4`: ≤15s seamless (light flowing along bars, slow dust), encoded as upstream specifies (H.264, one keyframe, no B-frames, colour tags, first frame = still).
- Rendering: drive the scene by a time parameter, dump frames offscreen in the VM or locally, encode with ffmpeg; script it (`art/wallpapers/render-video`).
- `apps/branding/screensaver.txt` and `about.txt` from `art/wordmark-brush.svg` via `omarchy transcode ascii` (tune width/threshold until the letters are clean); installer places them with backup.

## Done when
- [ ] `omarchy agent look theme theme/` reports no background problems; each still side by side with its reference mood.
- [ ] In the VM: logging in plays the intro and lands on the still with no visible jump (frame strip of the handoff); the loop repeats with no visible seam (strip across the loop point).
- [ ] File sizes: stills < 4 MB each, intro < 6 MB, loop < 12 MB.
- [ ] No game imagery, logos or names in any frame.
