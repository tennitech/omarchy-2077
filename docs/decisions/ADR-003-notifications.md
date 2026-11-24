# ADR-003 Notifications

Status: accepted (T00, upstream `quattro` @ `94a8c3c`)

## Context
`omarchy.notifications` is a `service` with `keepLoaded: true` (`shell/plugins/notifications/manifest.json`). Its `Service.qml` hosts Quickshell's `NotificationServer`, which owns `org.freedesktop.Notifications` (`docs/notifications.md:3`, `Service.qml:1374`). Delivery, security filtering, markup, persistence under `~/.local/state/omarchy/notifications/`, DND and history live in `Service.qml` + `Delivery.js`, `Security.js`, `Markup.js`, `Store.js`; the card is `Toast.qml` (`docs/notifications.md:5-49`). The facade for an ordinary third-party plugin only lets it look up its own service and lifecycle (`agents/skills/shell-dev.md` "Plugin contract"); first-party service proxies are fixed objects with no generic forwarding (`shell/services/PluginFirstPartyServiceApi.qml:4`). A built-in clone inherits the source's host capabilities (`PluginRegistry.qml:104-116`). D-Bus allows only one owner of the name.

## Options
1. Tokens only: `[notifications]` sets background, text, border, border width and countdown (`default/themed/shell.toml.tpl:143-152`). That is not enough for the four templates in SURFACES S08.
2. Own service: it can only own the bus name if `omarchy.notifications` is disabled. It would then have to re-implement persistence, DND, history, click routing, the `notifications` IPC target (`docs/notifications.md:197-201`) and the sender contract.
3. Clone `omarchy.notifications`: the clone runs upstream's server and logic, and the source is disabled while the clone is enabled, so the bus has exactly one owner.

## Decision
Option 3. `nc77.toasts` is a clone of `omarchy.notifications` (`omarchy.clonedFrom: "omarchy.notifications"`). Only `Toast.qml` and the stack layout are ours; `Service.qml`, `Delivery.js`, `Security.js`, `Markup.js`, `Store.js` and `Detect.js` stay byte-identical to upstream.

## Consequence
- All notification behaviour and the IPC target stay upstream's; the journal tab (S09) reads the same history files.
- `keepLoaded` means code changes to the clone need `omarchy-restart-shell`, not hot reload.
- `shell/plugins/notifications/` is a watched path; drift in the unmodified files is re-copied by T22.
