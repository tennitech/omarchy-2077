# Upstream audit

Audited: `basecamp/omarchy` branch `quattro` at commit `94a8c3c3321129fae87a329947711355897e69fd` (2026-11-23). Current stable release: `v4.5.0` (tag `ac2690cd`, branch `v4-5-0`, published VM image `4.5.0-3`). `shell/services/PluginRegistry.qml` is identical on `v4-5-0` and on the audited commit. `compat/pin` holds the audited commit, and `compat/range` holds the minimum version (`4.5.0`).

Line numbers refer to the audited commit. Hyprland facts refer to `hyprwm/Hyprland` `main`.

## Claims in ARCHITECTURE.md

| # | Claim (ARCHITECTURE.md line) | Result | Source |
|---|---|---|---|
| 1 | Default branch `quattro`, release 4.5.0 (L7) | confirmed | tag `v4.5.0`; VM image metadata `4.5.0-3` |
| 2 | Bar, menu, panels, notifications, OSD, lock and dock are all plugins in one Quickshell process (L9) | confirmed | `docs/omarchy-shell.md:1-10`; `manual/32-shell-plugins.md:3`; `shell/plugins/` |
| 3 | Everything we need is reachable from the home directory (L9, L13) | confirmed | `docs/omarchy-shell.md:58-98`; `docs/theming.md:19-33`; `manual/31-dotfiles.md:35-48` |
| 4 | Plymouth and SDDM only through `omarchy plymouth set` (L14, L30) | confirmed | `bin/omarchy-plymouth-set:26-27,111` (refresh-plymouth / refresh-sddm modes) |
| 5 | Theme installed at `~/.config/omarchy/themes/omarchy-2077` as a symlink (L24, L35) | confirmed | `docs/theming.md:55-63` (a symlink to a working copy is the user's own and is staged in full) |
| 6 | Plugins installed as symlinks `~/.config/omarchy/plugins/nc77.* -> shell/plugins/*` (L25) | **corrected** | `bin/omarchy-plugin-validate:111-116` rejects any symlink in or as a plugin folder; `manual/32-shell-plugins.md:96`; watcher `PluginRegistry.qml:726-750` does not follow symlinks. Plugins are copied (ADR-001) |
| 7 | Icon set at `~/.config/omarchy/icons/omarchy-2077`, `*.svg.tpl` (L26) | confirmed | `docs/theming.md:393-434` |
| 8 | Hooks `~/.config/omarchy/hooks/{post-update,post-boot,theme-set}.d/` (L27) | confirmed | `manual/31-dotfiles.md:35-44` (also `font-set`, `battery-low`, `pre-refresh-pacman`) |
| 9 | Menu extension `~/.config/omarchy/extensions/omarchy-menu.jsonc` (L28) | confirmed | `docs/menu.md:1-19,56-62` |
| 10 | Branding `~/.config/omarchy/branding/{screensaver,about}.txt` (L29) | confirmed | `manual/41-branding.md:25,31` |
| 11 | Hand-written or symlinked themes stage in full; git-cloned themes lose `*.lua`, terminal configs and `vscode.json` (L35) | confirmed | `docs/theming.md:55-73` (symlinks inside a cloned theme are dropped too) |
| 12 | `shell.toml` controls roles, states, borders, spacing, type scale and bar size, but not shape or font family (L36) | confirmed | `docs/theming.md:185-328`; `docs/omarchy-shell.md:388-389` (fontconfig `monospace`, `omarchy font set`) |
| 13 | Background intro video (`backgrounds/intros/<name>.mp4`, 5-7 s) and loops (L37) | confirmed | `docs/theming.md:11-15` (a loop is paused on battery or when animations are off) |
| 14 | `unlock.png` is the Plymouth and SDDM logo (L38) | confirmed | `bin/omarchy-plymouth-set-by-theme:7,53`; it is not used by the lock screen (ADR-005) |
| 15 | Kinds `bar`, `bar-widget`, `panel`, `overlay`, `menu`, `service`; a manifest may declare several kinds (L42) | confirmed | `docs/omarchy-shell.md:37-46`; `shell/plugins/menu/manifest.json` (one entry point per kind) |
| 16 | Third-party plugins are unsandboxed and get capability-scoped facades; lock and polkit cannot be replaced (L43) | confirmed | `docs/omarchy-shell.md:52`; `PluginRegistry.qml:661-666`; `test/shell.d/plugin-auth-boundary-test.sh` |
| 17 | `omarchy plugin clone` copies to `<user>.<x>`, records `clonedFrom` and routes the original id (L44) | confirmed | `bin/omarchy-plugin-clone:60-79,131-133`; `PluginRegistry.qml:104-116,172-178,580-587` (any id with `omarchy.clonedFrom` gets the source's capabilities, and the source is disabled while the clone is enabled) |
| 18 | `qs.Ui` kit belongs to the package and is restyled only through tokens (L45) | confirmed | `docs/omarchy-shell.md:236-244`; `default/agents/skills/omarchy-make-plugin/SKILL.md:137` |
| 19 | QML rules: `Commons.Color`, `Text.PlainText`, `Style.duration`, no polling, `open(payloadJson)` / `close()` (L46) | confirmed | `docs/omarchy-shell.md:199-211`; `AGENTS.md:124`; `default/agents/skills/omarchy-make-plugin/SKILL.md:123-152`; `agents/skills/shell-dev.md` "Plugin contract" |
| 20 | `qt6-multimedia`, `qt6-svg`, `ffmpeg`, `imagemagick`, `grim` are base packages (L47) | confirmed | `install/omarchy-base.packages:45,58,71,130,131` |
| 21 | `nc77.menu` is an own `menu` plugin (L55) | **corrected** | It is a clone of `omarchy.menu`, because `bin/omarchy-menu:21-30` and the keybinds address `omarchy.menu` (ADR-002) |
| 22 | `nc77.toasts` may be a clone or our own service (L58) | **corrected** | It is a clone of `omarchy.notifications` (ADR-003) |
| 23 | `nc77.osd` is an own `panel` (L59) | **corrected** | It is a clone of `omarchy.osd` (kind `panel`, `keepLoaded`), as T11 already says (`shell/plugins/osd/manifest.json`) |
| 24 | Kit shared by the relative symlink `kit -> ../../kit` (L78) | **corrected** | A copied `kit/` directory per plugin (ADR-001) |
| 25 | Screen shader through Hyprland `decoration.screen_shader` (L90) | confirmed | Hyprland `src/config/values/ConfigValues.cpp:234`; set and persist as in ADR-006 |
| 26 | `omarchy update` replaces the package; files in home survive (L98) | confirmed | `docs/update-process.md` "Path 1: `omarchy update`"; `docs/file-layout.md` "Mental model" |
| 27 | Watched-file list (L99) | **corrected** | Full list with reasons in `compat/watch.txt` (adds the plugin facades, validate/clone/bar/menu commands, the cloned plugin sources, `default/hypr/omarchy.lua`, docs and packages) |
| 28 | `post-update` hook can run doctor; safe mode = stock bar and menu (L102) | confirmed | `manual/31-dotfiles.md:39`; `docs/omarchy-shell.md:48-49`; ADR-007 |
| 29 | `edge` and `stable` channels (L108-112) | confirmed | `docs/update-process.md` "Channels and versions" |

## Other upstream facts later tasks need

| Fact | Source |
|---|---|
| Hot reload watches only real files under `~/.config/omarchy/plugins/` with `inotifywait -r`; `keepLoaded` services reload only on a shell restart | `PluginRegistry.qml:726-750`; `docs/omarchy-shell.md:50` |
| `omarchy-shell shell reloadPlugins` forces a reload | `shell/shell.qml:1886`; `agents/skills/shell-dev.md` "IPC" |
| No consumer of `[launcher]` in `quattro`; the dock's Apps grid uses `[menu]` | `shell/Commons/Color.qml` (no launcher role); `shell/plugins/dock/AppGrid.qml:198` |
| Super+Space = `{ menu = "root" }`; Super+Alt+Space = dock Apps | `default/hypr/bindings/utilities.lua:3-4` |
| Lock draws the current background (a video background becomes a still), with blur fixed in code | `shell/plugins/lock/LockView.qml:10,44-45,110-131` |
| Lock preview for scenes: `omarchy-shell lock preview`, layer `omarchy-lock-preview` | `test/shell.d/lock-appear-budget-test.sh:27-32`; `shell/plugins/lock/Service.qml:540` |
| A theme's `hyprland.lua` is required on every Hyprland config load | `default/hypr/omarchy.lua:34` |
| Third-party ids beginning `omarchy.` are rejected | `PluginRegistry.qml:661-666` |
| Clock pattern: `WallClock.qml` replaces `SystemClock` (DST bug) | `shell/plugins/panels/clock/WallClock.qml:4-9` |
| Hyprland 0.56 shows its own colours (borders, shadows) lighter than written (`#431618` as `#451C1E`); window contents are untouched. `tools/gen-tokens` writes the inverse (`screen` filter) | measured with `tools/px.py` in the stable VM (T03) |
| A theme with no `backgrounds/` leaves `current/background` pointing at a deleted file; files in `~/.config/omarchy/backgrounds/<theme>/` are overlaid on the theme's own | `docs/theming.md:9`; observed in the stable VM (T03) |
| Inactive windows tagged `transparent-window` (terminals, the file manager) are drawn at 0.96 opacity, border included, so an unfocused border is the token blended 4% with what is behind it (`#411619` to `#49181B` over the stock wallpaper). The theme keeps this as shipped. On a window with the `opaque` property set (what `omarchy-hyprland-window-transparency-toggle` does) it is exactly `#431618`; the `border-unfocused` scene measures it that way | `default/hypr/helpers.lua:327`, `default/hypr/windows.lua:22`; measured in the stable VM (T03) |
| The clipboard and emoji overlays draw the selected row from `menu.selected-background` and `menu.selected-text` only; unlike the menu they have no selected border to theme. The image picker has no scrim | `shell/plugins/clipboard/Clipboard.qml:486`, `shell/plugins/emojis/Emojis.qml`, `shell/Commons/Color.qml:133` (T03) |
| The lock service keeps the previous wallpaper path decoded until the next lock request, so any theme switch (stock to stock included) logs `lock/Service.qml: Cannot open ...current/theme/backgrounds/...` on the next display change; the path is re-read when the lock starts | `shell/plugins/lock/Service.qml:142,230,613`; observed in the stable VM (T03) |
