---
name: nc77-build
description: How to build, install and iterate on Omarchy 2077 shell plugins and theme files inside the test VM. Use when starting any implementation task in this repo, writing QML for a plugin, or when a plugin does not load. Triggers - start task, new plugin, QML, kit component, install into VM, plugin not loading, hot reload.
---

# Building Omarchy 2077

## Loop

```
tools/bootstrap.sh            # once per machine
tools/vm up                   # once per session; leaves the VM running
tools/vm sync                 # copy tree + install --dev (theme symlinked; plugins copied with kit/, ADR-001)
tools/shots scenes <scene…>   # capture + side-by-side into out/
tools/vm sh 'journalctl --user -b -t omarchy-shell --no-pager | tail -50'   # shell log: QML errors land here
tools/check                   # before every commit
```

Saving a file under an installed plugin hot-reloads it; if a change does not show, `tools/vm sh 'omarchy-shell shell rescanPlugins'`, then `omarchy-restart-shell` as the last resort.

## Plugin skeleton

```
shell/plugins/nc77.<name>/
  manifest.json     schemaVersion 1, id "nc77.<name>", name, version, kinds, entryPoints
  <Entry>.qml       an Item; panels/overlays/menus expose open(payloadJson) and close()
  kit/              copy of shell/kit, added at install/sync (ADR-001; never a symlink)
  i18n/en.json      strings (use Commons.Translations; English is enough for v1)
```

Validate with `omarchy plugin validate <dir>` in the VM. Register the plugin in the installer table in `bin/omarchy-2077` so install enables it and uninstall removes it.

## QML habits for this repo

- `import "kit"` and take every value from `Tokens`: `Tokens.color.cyan`, `Tokens.type.menu`, `Tokens.shape.chamfer.md`, `Tokens.motion.base`.
- Scale: multiply canvas px by the kit's `Nc.s` (output height / 1080, snapped so 1px lines stay 1 device pixel).
- Shapes: `NcCutRect` for anything with a fill or outline. No `Rectangle { radius: … }`, no `border.width` on plain rectangles for visible chrome.
- Text: `NcLabel { style: "menu" }`. Raw `Text` only inside the kit.
- State colours: rest red, hover `redHot`, focus/selected cyan. Use the kit's `NcState` helper rather than ad hoc bindings.
- Motion: kit motion components; durations via `Style.duration(Tokens.motion.base)`.
- Data: prefer Quickshell services (`Quickshell.Services.Pipewire`, `UPower`, `Mpris`, `SystemTray`, `Quickshell.Hyprland`, `Quickshell.Networking`) and the proxies upstream hands to plugins (ADR-004). A `Timer` that starts a `Process` is almost always wrong.
- Upstream requirements: `Commons.Color` qualified, `Text.PlainText` for external text, no property named `state`/`visible`/`enabled`/`width`/`opacity`.

## When a plugin does not load

1. Shell log (command above): the first QML error is the cause; later ones are noise.
2. `omarchy plugin validate`: manifest problems.
3. `tools/vm sh 'omarchy-shell shell listPlugins' | jq '.[] | select(.id|startswith("nc77"))'`: discovered? enabled?
4. Symlink targets resolve inside the VM? (`tools/vm sync` rewrites them.)
5. Import path: the installed plugin has a real `kit/` directory, and the plugin folder holds no symlinks (`omarchy plugin validate <dir>`).

## Commit and PR

Small commits. Branch `t<NN>-<slug>`. PR title `T<NN>: <what>`. Evidence images go in the PR body (uploaded), not committed, except files a task explicitly places under `reference/` or `theme/`.
