# T07 Settings hub: frame, SOUND, GRAPHICS

**Priority** P0 · **Wave** 2 · **Depends on** Gate A · **Owns** `shell/plugins/nc77.hub/` (frame, `tabs/Sound.qml`, `tabs/Graphics.qml`)

## Outcome
The fullscreen Settings screen of the game as a working desktop control centre, with the frame every other tab plugs into and the first two tabs (SURFACES.md S06).

## Read first
SURFACES.md S06, DESIGN.md §5 "Fullscreen menu". Screenshots `sound`, `graphics`, `gameplay`, `video`, `controls`, `gamma-correction`. Upstream `shell/plugins/panels/audio/` (how it talks to PipeWire), `docs/audio-tuning.md`.

## Build
- Overlay plugin, summoned with a payload naming the tab: `omarchy-shell shell summon nc77.hub '{"tab":"sound"}'`; a keybinding and a menu entry are registered by the installer.
- Frame = gallery page "Settings" made real: `bgRedTop` gradient over the blurred desktop, `NcTabStrip` with `[1]`/`[3]` chips bound to previous/next tab keys, scrolling content column with section bands, side buttons, DEFAULTS, hint bar (`Esc Close`, `F1 Restore Defaults`, mouse `Select`), microtext blocks, thin scrollbar. Tabs are lazy-loaded components registered in one list so T08 and T09 only add files.
- Rows are declared as data (label, control type, getter, setter, options) so tabs stay short and uniform.
- SOUND: section Output (device `NcSelector`, Master Volume `NcSlider`, Mute `NcToggle`), Input (device, volume, mute), Applications (one slider per playing stream), Interface (UI SFX volume and on/off; stored for T19).
- GRAPHICS: section Effects (Quality preset selector `Off / Subtle / Full`, then toggles Film Grain, Chromatic Aberration, Scanlines, Curvature; they write the fx config T14 reads), section Motion (Animations toggle = Omarchy's own toggle, Idle Motion toggle, Login Intro toggle), section Background (wallpaper selector with thumbnail, opens the stock picker from a side button).
- All state is live two-way: changing volume elsewhere moves the slider.

## Done when
- [ ] Scenes `hub-sound`, `hub-graphics` vs `sound`, `graphics`: blend overlay lines up as in Gate A.
- [ ] Each control changes the real system state and reflects external changes within 100ms (verified by `wpctl`/`pactl` and Omarchy toggles in the scene script).
- [ ] Tab switching by `1`/`3` keys, arrows, mouse; focus never lost; Esc closes and returns focus to the previous window.
- [ ] Adding a tab requires one new file and one list entry (demonstrate with a stub tab in the PR description).
- [ ] Common acceptance checks pass; scorecard attached.

## Not in this task
Other tabs; the shaders themselves.
