# ADR-007 Bar click routing and safe mode

Status: accepted (T00, upstream `quattro` @ `94a8c3c`)

## Context
- A full-bar plugin (kind `bar`) receives `PluginShellApi` with `summon(id, payloadJson)`, `toggle`, `hide` and `isPluginOpen` (`shell/services/PluginShellApi.qml:46-58`). A full bar gets lifecycle control over non-auth UI plugins (`docs/omarchy-shell.md:52`). Panels, overlays and menus must implement `open(payloadJson)` / `close()` (`agents/skills/shell-dev.md` "Plugin contract"). The same calls exist from the CLI: `omarchy-shell shell summon <id> '<json>'` (`docs/omarchy-shell.md:104-136`).
- Only one bar is active, chosen by `bar.id` in `shell.json`; the stock `omarchy.bar` is used when `bar.id` is unset or when the selected third-party bar cannot load (`docs/omarchy-shell.md:48-49`, `PluginRegistry.qml:153-156`). The stock panels are first-party (`omarchy.audio`, `omarchy.network`, `omarchy.bluetooth`, `omarchy.power`, `omarchy.monitor`, `omarchy.clock`, `omarchy.weather`) and are always available (`PluginRegistry.qml:135-148`).

## Decision
- `nc77.bar` opens the hub with `shell.toggle("nc77.hub", JSON.stringify({ tab: "<tab>" }))` (sound, network, power, display, time). `nc77.hub.open(payloadJson)` selects the tab; a second click on the same item closes it. Other callers (keybinds, menu) use `omarchy-shell shell summon nc77.hub '{"tab":"..."}'`.
- We never disable or clone the stock panels. Safe mode (doctor/uninstall) runs `omarchy bar use omarchy.bar` and disables our UI plugins with `omarchy plugin disable` (which also restores cloned sources). The stock bar then opens the stock panels as usual. If `nc77.bar` fails to load, the shell falls back to `omarchy.bar` by itself.

## Consequence
No routing table lives outside our bar and hub. The hub's tab ids are a public contract (documented in T07).
