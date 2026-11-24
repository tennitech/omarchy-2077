# ADR-004 Bar data sources

Status: accepted (T00, upstream `quattro` @ `94a8c3c`)

## Context
Upstream's rule (`agents/skills/shell-dev.md` "Keeping state current without polling"): use a Quickshell service that signals first, then an existing event stream, then a file watch, then a push, and poll only for state with no change signal. In that case, gate the poll and put it in one shared service. The stock bar's imports show which service each widget uses (`shell/plugins/bar/widgets/*.qml`, `shell/plugins/services/*/Service.qml`). A full-bar plugin receives proxies for the non-auth services the built-in widgets use (`docs/omarchy-shell.md:52`; `PluginShellApi.firstPartyServiceFor`, `PluginFirstPartyServiceApi.qml`).

## Decision
| Bar item | Source | Upstream precedent |
|---|---|---|
| Workspaces | `Quickshell.Hyprland` (`Hyprland.workspaces`, `focusedWorkspace`, per-workspace `lastIpcObject`) | `bar/widgets/Workspaces.qml` |
| Focused window | `Quickshell.Hyprland` `Hyprland.activeToplevel` (title/class), with `Quickshell.Wayland` `ToplevelManager.activeToplevel` as fallback | `bar/widgets/ActiveWindow.qml` |
| Memory | No event source exists. One `FileView` on `/proc/meminfo`, reloaded by a `Timer` at 5 s that runs only while the bar is visible, in a single shared instance (not per monitor) | same interval as `panels/monitor/Panel.qml:678` |
| Battery | `Quickshell.Services.UPower` `UPower.displayDevice` | `services/battery/Service.qml` |
| Volume | `Quickshell.Services.Pipewire` `Pipewire.defaultAudioSink` + `PwObjectTracker` | `bar/widgets/Microphone.qml`, `panels/audio/Panel.qml` |
| Network | `Quickshell.Networking` (devices, connectivity) | `panels/network/Panel.qml`, `bar/widgets/SystemUpdate.qml` |
| Clock | A `Timer` re-armed to the next minute boundary from epoch time, copying upstream's `WallClock.qml` pattern (not `SystemClock`, which floods the log during the DST hour) | `panels/clock/WallClock.qml:4-9` |
| Tray | `Quickshell.Services.SystemTray` `SystemTray.items` | `bar/widgets/Tray.qml` |
| Media | First-party `omarchy.media` proxy via `shell.firstPartyServiceFor("omarchy.media")` (`activePlayer`, `sourcePlayers`, `selectPlayer`, `runAction`), so player choice matches the stock bar; `Quickshell.Services.Mpris` only if the proxy is absent | `services/media/Service.qml`, `PluginFirstPartyServiceApi.qml:12-50` |

## Consequence
The only timers in `nc77.bar` are the minute clock and the gated meminfo read; `tools/check` should allow exactly these two. Everything else is signal-driven.
