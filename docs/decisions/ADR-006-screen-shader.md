# ADR-006 Screen shader

Status: accepted (T00, upstream `quattro` @ `94a8c3c`)

## Context
- Omarchy 4 configures Hyprland in Lua. Runtime changes go through `hyprctl eval "<lua>"`, with options grouped as in `hl.config({ ... })`, e.g. `hyprctl eval 'hl.config({ misc = { disable_autoreload = true } })'` (`bin/omarchy-hyprland-reload-guard:73,101,107`) and `hyprctl eval "hl.device({ ... })"` (`bin/omarchy-toggle-input-device:48`).
- The option is `decoration:screen_shader`: a string path, default empty, which refreshes the screen shader when set (Hyprland `src/config/values/ConfigValues.cpp:234`). Upstream Omarchy sets no screen shader anywhere.
- `omarchy-theme-set` reloads Hyprland on every theme change (`bin/omarchy-theme-set:630`). A reload re-reads the config files, so a value set only with `hyprctl eval` is lost.
- On every config load Hyprland requires the current theme's `hyprland.lua` (`default/hypr/omarchy.lua:34`, `require_optional.module("omarchy.current.theme.hyprland")`). A hand-written theme `hyprland.lua` wins over the template (`docs/theming.md`, activation flow).

## Decision
- Set at runtime: `hyprctl eval 'hl.config({ decoration = { screen_shader = "/home/<user>/.local/share/omarchy-2077/fx/full.frag" } })'` (absolute path).
- Clear at runtime: `hyprctl eval 'hl.config({ decoration = { screen_shader = "" } })'`.
- Persistence: `theme/hyprland.lua` reads the FX level from `~/.config/omarchy-2077/fx.json` and sets `decoration.screen_shader` to the matching shader, or `""` for `off`. `omarchy-2077 fx <level>` writes the file, then runs the `hyprctl eval` above for an immediate change.

## Consequence
The shader survives `omarchy-theme-set` reloads and logins while Omarchy 2077 is the active theme. Switching to another theme clears it automatically, since that theme's `hyprland.lua` does not set it, and switching back restores it. No `theme-set` hook is needed for the shader. Lua in our theme is dropped when the theme is installed from git (`docs/theming.md` "What an installed theme may not ship"), so the FX level `full` needs the symlink or copy install.
