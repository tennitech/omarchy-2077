# T14 Screen FX and shaders

**Priority** P1 · **Wave** 3 · **Depends on** Gate B · **Owns** `fx/`, `shell/kit/shaders/`, `fx` subcommand of the CLI

## Outcome
The scanline, glow, chromatic-fringe and curved-glass feel of the game's interface at three levels, without breaking pointer accuracy or battery life (ARCHITECTURE.md "Effects", SURFACES.md S28).

## Read first
ARCHITECTURE.md "Effects", `tokens.json` `fx`, ADR-006, DESIGN.md §1 item 5. Zoom into `graphics`, `main-menu`, `pause`, `configuring-system`, `press-to-continue` at 300% to see scanline period, fringe width and the bow of long lines. `docs/RESEARCH.md` lists MIT-licensed shader references; do not copy from unlicensed repos.

## Build
- Kit shaders (`ShaderEffect`, compiled per upstream's Qt version): `scan.frag` (scanlines + grain, already stubbed by T04), `fringe.frag` (1 to 3px red/cyan split growing with distance from screen centre), `glitch.frag` (slice offsets for transitions, driven by a 0..1 progress and a seed), `bloom.frag` (cheap two-pass glow for lights). Each takes its strength from `Tokens.fx` and compiles out to nothing at level `off`.
- Screen shaders for Hyprland: `fx/subtle.frag` (scanlines 5%, vignette, grain, fringe 0.0012; **no geometric distortion**), `fx/full.frag` (adds barrel curvature 0.035 with black rounded corners outside the tube and stronger values). GLSL ES 3.0, single pass, no loops over more than 4 taps.
- `omarchy-2077 fx off|subtle|full` writes `~/.config/omarchy-2077/fx.json`, applies or clears the screen shader by the method in ADR-006, and notifies the shell so kit shaders follow; state persists across reloads and theme switches; switching to another theme clears the screen shader and switching back restores it (ADR-006: `theme/hyprland.lua` reads `fx.json`, so no `theme-set` hook is needed).
- Hub GRAPHICS toggles (T07) map onto the same config: preset selects a level, individual toggles override single effects.
- Automatic drop to `off` on battery saver or when Omarchy's animations toggle is off; never apply the screen shader during screen recording or screenshots taken through Omarchy's capture commands unless `fx.json` says `"capture": true`.

## Done when
- [ ] Scenes `fx-off`, `fx-subtle`, `fx-full` of the same desktop; 300% crops next to matching crops of `graphics` show the same scanline period and fringe.
- [ ] Level `subtle`: clicking a 1px target in each screen corner hits it (pointer mapping unchanged). Level `full`: measured pointer offset documented in the hub tooltip text.
- [ ] `off` loads no shader (verified in the shell log and `hyprctl` option readback).
- [ ] Frame time on the VM recorded for each level; note that real numbers come at Gate C.
- [ ] Shaders pass `glslangValidator`; common acceptance checks pass.
