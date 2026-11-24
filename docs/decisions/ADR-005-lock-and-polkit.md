# ADR-005 Lock and polkit

Status: accepted (T00, upstream `quattro` @ `94a8c3c`)

## Context and findings
- Both are first-party services: `omarchy.lock` (`shell/plugins/lock/`, `Service.qml`, `LockView.qml`) and `omarchy.polkit` (`shell/plugins/polkit/`, `PolkitAgent.qml`), both `keepLoaded`. Third-party ids starting `omarchy.` are rejected (`PluginRegistry.qml:661-666`), auth services are kept out of third-party service maps (`docs/omarchy-shell.md:52`), and `test/shell.d/plugin-auth-boundary-test.sh` enforces this. Cloning would put our code in the auth path, which `AGENTS.md` rule 2 forbids.
- `[lock]` tokens (`default/themed/shell.toml.tpl:207-224`): `background`, `background-alpha`, `text`, `placeholder`, `text-error`, `border`, `border-active`, `border-error`, `border-alpha`, `selection`, `selection-alpha`.
- `[polkit]` tokens (`shell.toml.tpl:189-205`): `background`, `background-alpha`, `text`, `text-error`, `border`, `border-error`, `border-alpha`, `scrim`, `scrim-alpha`, `accent`.
- Colour values accept `#rrggbb` or a palette reference; `border*` also accepts `hyprland.active-border` (solid or gradient) (`docs/omarchy-shell.md:251`). Corner radius comes from Hyprland `decoration:rounding` via `Style`.
- Lock background: the lock draws the **current desktop background**, not a lock-specific file (`LockView.qml:10,110-114`). A video background is shown as a cached still frame (`LockView.qml:44-45`, `shell/plugins/lock/poster.sh`). Blur is fixed in code (`LockView.qml:128-131`, not a token).
- `unlock.png` is not used by the lock. It is the Plymouth/SDDM logo, installed by `omarchy-plymouth-set-by-theme` (`bin/omarchy-plymouth-set-by-theme:7,53`) with the theme's background/foreground colours; `preview-unlock.png` is its picker preview (`bin/omarchy-plymouth-switcher:13`). Format is PNG with alpha, drawn centred.
- Lock preview surface used by upstream tests: `omarchy-shell lock preview` shows the real `LockView` on a layer named `omarchy-lock-preview` without engaging the session lock (`test/shell.d/lock-appear-budget-test.sh:2-9,27-32,108`; `lock/Service.qml:540`).

## Options
1. Tokens + background only. 2. Clone the lock/polkit plugins (forbidden, and blocked by the auth boundary).

## Decision
Option 1. Lock and polkit stay first-party. We set every token listed above in `theme/shell.toml` (there is no separate `shell.lock.toml`). The lock shows title art only when the selected background is the title-art still. Scenes capture the lock through `omarchy-shell lock preview`.

## Consequence
The lock always shows the current wallpaper, blurred. "Title art on the lock" (S13) therefore means wallpaper 1 (title art without the wordmark) is the theme's default background. The wordmark is not on the lock unless it is in that wallpaper.
