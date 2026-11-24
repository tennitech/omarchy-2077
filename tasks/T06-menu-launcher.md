# T06 Menu and launcher

**Priority** P0 · **Wave** 2 · **Depends on** Gate A · **Owns** `shell/plugins/nc77.menu/`

## Outcome
Super+Space opens the game's main menu: the left glass column with the brush wordmark and a caps list, driven by Omarchy's real menu definition, plus the app launcher as an inventory grid (SURFACES.md S04, S05).

## Read first
SURFACES.md S04/S05, DESIGN.md §5 "Left glass column", ADR-002. Screenshots `main-menu`, `main-menu-2`, `main-menu-3`, `pause`, `inventory`, `backpack`. Upstream `docs/menu.md`, `shell/plugins/menu/` (`Menu.qml`, `MenuModel.js`), `default/omarchy/omarchy-menu.jsonc`.

## Build
- Follow ADR-002 for clone vs own. Either way the menu tree, `when:`/`checked:` guards, actions and user extensions come from upstream's model code unchanged; only the view is ours.
- View: glass column 310 wide at x=90, full height, `glassRed` tint over blur with scanlines; `art/wordmark-brush.svg` at the top; list of `NcMenuItem`; selected item has the cyan frame, hatched chip and a 2-flash blink on move; submenu = list glitches to the child list, a microtext breadcrumb shows the path; checked items show an ON chip at the right; typing filters across the whole tree and shows the query in an `NcTextField` chip under the wordmark; version line bottom-left shows the Omarchy version and ours.
- Right side of the screen: dim blurred desktop; when the highlighted entry has a description or keybinding, show it in an `NcCard` at mid-right; hint bar bottom-right with the real keys.
- Launcher: if apps are launched by our plugin (ADR-002), an inventory grid page: filter chips (All, plus categories), `NcTile` per app with icon and name, detail card for the highlighted app, type-to-filter. If the launcher is external, style it through `[launcher]` tokens and record the limits.
- Open and close follow DESIGN.md §6; opening must feel instant (upstream budget: menu mapped within 150ms warm).

## Done when
- [ ] Scenes `menu-root`, `menu-sub`, `menu-filter`, `launcher` vs `main-menu`, `pause`, `inventory`.
- [ ] Every entry of the stock menu and a sample user extension works exactly as in the stock menu (run upstream's menu model tests against our plugin if cloned).
- [ ] Warm open under 150ms in the VM-scaled budget; keyboard-only and mouse-only use both complete.
- [ ] Common acceptance checks pass; scorecard attached.

## Not in this task
Session/power menu (T11), settings hub.
