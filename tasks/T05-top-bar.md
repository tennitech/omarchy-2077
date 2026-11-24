# T05 Top bar

**Priority** P0 · **Wave** 2 · **Depends on** Gate A · **Owns** `shell/plugins/nc77.bar/`

## Outcome
A full replacement bar in the form of the game's hub top bar (SURFACES.md S03, S07).

## Read first
SURFACES.md S03/S07, DESIGN.md §5 "Hub", ADR-004, ADR-007. Screenshots `inventory`, `journal`, `backpack`, `map`, `main-menu-3`. Upstream `shell/plugins/bar/` (README, `Bar.qml`, widgets) and `docs/omarchy-shell.md` (bar kind, notch handling, `barSizeFor`).

## Build
- Manifest kind `bar`. Height 40 at scale 1 plus the rule; respects the display-cutout floor and bar position top or bottom (left/right may fall back to the stock bar).
- Left: big cyan numeral = active workspace, caps label `WORKSPACE`, pip row = occupied workspaces; then focused app name in `streetCred` caps (truncated).
- Centre: workspaces as hub tabs: line icon of the workspace's main app class + its short name, active = `cyanHot` with glow and a diamond marker, others red; key chips at both ends show the real previous/next workspace keys; click switches, scroll cycles.
- Right, in order: media (title marquee, only while playing), network, volume, battery (hidden without a battery), memory as `used/total` in the weight-slot style, clock `HH:MM` big with weekday and date small in caps beside it, tray drawer, update indicator when Omarchy has one.
- Under everything a 2px red `NcRule` across the full width with sag and glow, end notches and two microtext blocks.
- Click on network, volume, battery, clock opens `nc77.hub` on the matching tab (ADR-007); right-click keeps a quick action (mute, toggle Wi-Fi).
- No polling where a service signals (ADR-004); one shared timer for the clock.
- Register with the CLI so `install` runs `omarchy plugin enable` / `omarchy bar use nc77.bar` and `uninstall` restores the previous `bar.id`.

## Done when
- [ ] Scene `bar` (idle, three workspaces occupied, media playing, battery present/absent variants) side-by-side with `inventory` top strip: same structure, colours equal tokens, rule bowed and glowing.
- [ ] Workspace switch, scroll, every click target, tray drawer, multi-monitor (two outputs in the VM) work; bar survives `omarchy-restart-shell` and a theme switch away and back.
- [ ] Idle CPU: the shell starts no process while idle for 30 s with our bar (same test idea as upstream's `shell-idle-spawn-test`).
- [ ] Common acceptance checks in SURFACES.md pass; scorecard attached.

## Not in this task
Hub tabs, desktop HUD widgets.
