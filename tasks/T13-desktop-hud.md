# T13 Desktop HUD widgets and window ornaments

**Priority** P2 · **Wave** 3 · **Depends on** Gate B · **Owns** `shell/plugins/nc77.hud/`

## Outcome
The empty desktop looks like the game's in-world HUD: a minimap of your windows, a tracker, tickers and a marquee, drawn on the wallpaper layer (SURFACES.md S17, S32).

## Read first
Screenshots `gameplay`, `hotspot`, `driving`, `call`, `elevator`, `entering-a-new-area`, `scanning`. DESIGN.md §5 "HUD corners". Upstream `shell/plugins/background/`, `shell/plugins/dock/` (how it reads workspace mode), reminders plugin.

## Build
- Background-layer surfaces (below windows, input-transparent except the minimap, which switches workspace/focus on click).
- Top-right **minimap**: 250x250 bracketed frame with a faint grid; windows of the current workspace as outlined rectangles in proportion (focused cyan, others red), a small arrow marking the pointer; caption strip under it: monitor name and resolution in dark caps on cyan, time below in red.
- Under it the **tracker**: gold caps title + one line, from the first available source: next reminder, now playing, or nothing (hidden).
- Bottom-right **tickers**: `CPU 34 ▲ 1.2   MEM 61 ▼ 0.4   NET 2.1M` in the stock-ticker style (green up, red down), updated every 5s only while visible.
- Top-centre **marquee**: one line of microtext-style scrolling text = focused window title; hidden when nothing is focused.
- Top-left identity: small Omarchy mark + hostname.
- All corner groups tilted 3 degrees toward the centre; opacity 0.9; hidden under fullscreen windows; each widget individually switchable from hub INTERFACE; default: shown only on workspaces with no tiled window covering them.
- **Window ornaments (only if cheap):** bracket corners and a tiny label outside the focused window's border, following Hyprland IPC geometry. Measure with a 60fps recording of a window drag; if ornaments lag behind the window by more than one frame, ship it disabled by default and say so.

## Done when
- [ ] Scenes `hud-empty`, `hud-with-windows` vs `gameplay`, `hotspot`.
- [ ] 30s idle: no process spawns; ticker timer stops when hidden or on battery.
- [ ] Common acceptance checks pass; scorecard attached.
