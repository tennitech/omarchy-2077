# T08 Settings hub: NETWORK, DISPLAY, POWER, INTERFACE, KEY BINDINGS

**Priority** P0 · **Wave** 2 · **Depends on** T07 · **Owns** `shell/plugins/nc77.hub/tabs/{Network,Display,Power,Interface,KeyBindings}.qml`

## Outcome
The remaining hub tabs, each a thin declaration on T07's frame.

## Read first
T07's PR and `shell/plugins/nc77.hub/README.md`. Screenshots `video`, `interface`, `language`, `key-bindings`, `control-scheme`, `controls`. Upstream panels `network`, `bluetooth`, `power`, `monitor`, `wifiqr`; `bin/omarchy-menu-keybindings`; `manual/33-monitors.md`, `manual/36-system-sleep.md`.

## Build
- NETWORK: Wi-Fi toggle; network list as `NcListRow`s with signal bars and lock mark, selected row solid, connect/forget from hint keys (password entry uses `NcTextField`; secrets are passed to NetworkManager, never logged); Ethernet and VPN status rows; Bluetooth section with toggle and device rows (pair, connect).
- DISPLAY: one group per monitor: resolution/refresh selector, scale selector, orientation; Night Light toggle and warmth slider; brightness slider where available. Use the same commands upstream's monitor panel uses.
- POWER: power profile selector; battery read-outs in the stat style; idle times (Screensaver after, Lock after) as selectors writing `shell.json` `idle.*` through the supported command; Stay Awake toggle.
- INTERFACE: bar position selector; HUD widgets toggles (stored for T13); text size selector (`omarchy display text size`); cursor variant selector (stored for T18); "Safe mode" side button.
- KEY BINDINGS: read-only list grouped under section bands from Omarchy's keybinding source, each row label + `NcKeyChip`s, filter field; side button opens the bindings file in the editor.
- A tab that depends on missing hardware shows one dim row saying so.

## Done when
- [ ] Scenes `hub-network`, `hub-display`, `hub-power`, `hub-interface`, `hub-keybindings` vs `video`, `interface`, `key-bindings`.
- [ ] Each control verified against real state in the VM (monitor changes on the virtual output, NetworkManager in the VM, profile change); destructive or disconnecting actions ask through the confirm dialog.
- [ ] No polling timers while the hub is closed; lists update from service signals while open.
- [ ] Common acceptance checks pass; scorecard attached.
