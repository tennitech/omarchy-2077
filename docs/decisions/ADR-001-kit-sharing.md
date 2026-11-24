# ADR-001 Kit sharing between plugins

Status: accepted (T00, upstream `quattro` @ `94a8c3c`)

## Context
ARCHITECTURE.md planned one shared QML kit reached from each plugin through a relative symlink `kit -> ../../kit`, with plugins themselves symlinked into `~/.config/omarchy/plugins/`. T01 is not merged, so this was settled by reading the loader, plus a local `inotifywait` test of the exact watcher command.

Findings (upstream paths):
- `bin/omarchy-plugin-validate:111-116` refuses any symlink anywhere inside a plugin folder; `manual/32-shell-plugins.md:96` says these are "the same checks the shell does at load time", and `omarchy plugin add` / `update` run them (`bin/omarchy-plugin-add:126`, `bin/omarchy-plugin-update:72`). `find` on a symlinked plugin folder reports the folder itself as a link, so a symlinked plugin folder fails too.
- Hot reload is `inotifywait -m -r ... <pluginsDir>` (`shell/services/PluginRegistry.qml:726-750`). `inotifywait -r` does not follow symlinks: in the test, edits inside a symlinked plugin folder and through a `kit` symlink produced no events; only real files under the plugins directory did.
- One manifest may declare several kinds, but with one entry point per kind (`omarchy.menu` = `menu` + `bar-widget`, `shell/plugins/menu/manifest.json`). We need four overlays, three services and clones of first-party plugins, so a single multi-kind plugin cannot hold them.

## Options
1. Symlinks (`kit -> ../../kit`, plugin folders symlinked): fails validation, and no hot reload.
2. One multi-kind plugin: one entry per kind, so it cannot hold four overlays plus clones (clones are separate folders by design).
3. Vendor the kit: the repo keeps one `shell/kit/`; install and `tools/vm sync` copy it as a real `kit/` directory into every installed plugin folder, and plugin folders are copied, not linked.

## Decision
Option 3. Every installed plugin is a real directory with no symlinks, containing its own copy of the kit at `kit/`, imported as `import "kit"`. Plugin folders in the repo do not contain `kit/`; it is added at install/sync time only.

## Consequence
- `omarchy plugin validate` passes and hot reload works for both plugin and kit edits (each copy is a real file under the watched directory). Services with `keepLoaded: true` still need `omarchy-restart-shell` after a code change (`docs/omarchy-shell.md:50`).
- Kit singletons (generated `Tokens.qml`) exist once per plugin; they must stay stateless. Shared runtime state (sound, FX level) goes through a service and its IPC target, never through a kit singleton.
- `install --dev` copies instead of symlinking plugins; the theme may stay a symlink (themes are not validated this way).
