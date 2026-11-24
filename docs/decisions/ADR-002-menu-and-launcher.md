# ADR-002 Menu and launcher

Status: accepted (T00, upstream `quattro` @ `94a8c3c`)

## Context
- The Omarchy menu is the first-party `omarchy.menu` plugin (kinds `menu` + `bar-widget`, `keepLoaded`). Every caller reaches it by id: `bin/omarchy-menu:8,21-30` runs `omarchy-shell shell toggle|summon|hide|call omarchy.menu`, Super+Space is `{ menu = "root" }` (`default/hypr/bindings/utilities.lua:3`, dispatched in `default/hypr/helpers.lua:112`), and `omarchy-menu-select` uses the same plugin in dmenu mode (`docs/menu.md:173-191`).
- The menu model is `default/omarchy/omarchy-menu.jsonc` merged with `~/.config/omarchy/extensions/omarchy-menu.jsonc`; the shell evaluates `when` / `checked` / `disabled` (`docs/menu.md:56-113`). Providers, including `apps` (AppLibrary), are fixed by the shell (`docs/menu.md:115-148`).
- What draws the app launcher today: there is no separate launcher program. Apps are the menu's `apps` provider and the dock's app grid (`omarchy.dock`, `Apps` on Super+Alt+Space, `{ ipc = "omarchy.dock.apps" }`, `utilities.lua:4`), both fed by the shell's AppLibrary (`shell/services/AppLibrary.qml`; `shell/plugins/menu/Menu.qml:118`). The dock grid uses `Commons.Color.menu` (`shell/plugins/dock/AppGrid.qml:198`). The `[launcher]` section in `default/themed/shell.toml.tpl:154-170` has no consumer in `quattro`: `Commons.Color` has no launcher role, and nothing in `shell/`, `bin/` or `default/` reads it (`docs/omarchy-shell.md:234-235` is stale).
- Third-party menu plugins get the app list through the application-library facade (`docs/omarchy-shell.md:52`; `shell/services/PluginAppLibraryApi.qml`, exposed as `shell.appLibrary` in `PluginShellApi.qml:15`).

## Options
1. Own `menu` plugin (`nc77.menu`): nothing routes to it. Super+Space, `omarchy menu <route>`, `omarchy-menu-select` and every script would keep opening the stock menu, unless we rebind keys and still lose the CLI routes. We would also re-implement JSONC merging and guard evaluation.
2. Clone `omarchy.menu` (`omarchy plugin clone`, or the same layout with `omarchy.clonedFrom`): the registry routes the `omarchy.menu` id to an enabled clone (`PluginRegistry.qml:172-178`), gives it the source's host capabilities (`PluginRegistry.qml:104-116`), and disables the source while the clone is enabled (`PluginRegistry.qml:580-581`). The model, guard, provider and dmenu code stays upstream's.
3. Tokens only: `[menu]` tokens cannot produce the game layout.

## Decision
Option 2. `nc77.menu` is a clone of `omarchy.menu` (manifest id `nc77.menu`, `omarchy.clonedFrom: "omarchy.menu"`). We replace only the view files; the model, guard evaluation, providers, select/input modes and IPC code stay byte-identical to upstream, and are diffed nightly. The app launcher is the inventory-grid page inside this clone, fed by its `apps` provider (AppLibrary). The dock's Apps grid stays stock, styled through `[menu]`. We still write a complete `[launcher]` section so that a future consumer picks up our colours.

## Consequence
- Super+Space, `omarchy menu ...`, user extensions and `omarchy-menu-select` all show our menu with no rebinding.
- Upstream changes to the cloned files are drift; `compat/watch.txt` lists `shell/plugins/menu/` and T22 diffs our unmodified files against it.
- Safe mode = disable the clone; the source comes back automatically (`restoreCloneSource`, `PluginRegistry.qml:587`).
