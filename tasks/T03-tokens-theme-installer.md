# T03 Tokens generator, theme base, installer skeleton

**Priority** P0 · **Wave** 1 · **Depends on** T01 (T02 for fonts) · **Owns** `tools/gen-tokens`, `theme/` (except `backgrounds/`, `unlock.png`), `shell/kit/Tokens.qml` (generated), `bin/omarchy-2077`, `install.sh`, `uninstall.sh`

## Outcome
`./install.sh` on stock Omarchy gives a desktop in the right colours with square cyan/red window borders and every stock shell surface restyled as far as tokens allow. This is the safe-mode look and the base everything else sits on.

## Read first
`design/tokens.json`, `docs/DESIGN.md` §1-§2, `docs/SURFACES.md` rows S01, S02, S14, S18, S19, S31, ADR-005. Upstream `docs/theming.md`, `default/themed/shell.toml.tpl`, `default/themed/hyprland.lua.tpl`, `themes/tokyo-night/` and `themes/hackerman/` as examples, `default/agents/skills/omarchy-make-theme/SKILL.md`.

## Build
1. `tools/gen-tokens`: reads `design/tokens.json`, writes `shell/kit/Tokens.qml` (QML singleton: colours, type styles, shape, motion, fx), `theme/colors.toml`, a `tokens.css` and `tokens.glsl` for later tasks. Generated files carry a "generated, do not edit" header; `tools/check` fails if they are stale.
2. `theme/colors.toml` with every key upstream requires; contrast rules from the make-theme skill hold (`omarchy agent look theme theme/` reports no problems).
3. `theme/shell.toml`, hand-written and complete: corner radius 0 everywhere; `[bar]`, `[popups]`, `[tooltip]`, `[notifications]`, `[menu]`, `[launcher]` (no upstream consumer yet, ADR-002; keep it complete), `[polkit]`, `[lock]` (every token in ADR-005), `[image-picker]`, `[controls]` mapped to DESIGN.md roles (resting red outline 1px, hover/focus cyan outline, selected = solid `redRow` fill with a 4 to 6px left border where per-side widths allow, popups on translucent `bg`), `[font]` scale, `[spacing]`.
4. `theme/hyprland.lua`: rounding 0; border 2; active border cyan, inactive `redDark`; gaps 8/12; shadow configured as a soft cyan glow on the focused window; blur on for our layer namespaces; animation curves matching `motion.ease` with short durations; nothing that changes key bindings.
5. Colour-only files where a template is not enough: `btop.theme`, `qtengine.colors`, `chromium.theme`, `keyboard.rgb`. (Terminal, editors and GTK are T15.)
6. `bin/omarchy-2077` with `install [--dev]`, `uninstall`, `status`: symlink `theme/` to `~/.config/omarchy/themes/omarchy-2077`, install fonts, `omarchy theme set "Omarchy 2077"`; record every change in `~/.local/state/omarchy-2077/manifest.json` with backups so `uninstall` reverses exactly and restores the previous theme. Idempotent. `--dev` symlinks the theme instead of copying it; plugins are always copied, never symlinked, with `shell/kit/` copied into each as `kit/` (ADR-001). Plugins are added by their own tasks through a small registration table in the CLI.
7. Scenes: `desktop-idle`, `desktop-windows`, `polkit`, `picker-theme`, `clipboard`, `emoji`, `stock-menu-themed`.

## Done when
- [ ] Fresh VM: `./install.sh` then scenes pass capture; `./uninstall.sh` returns `omarchy theme current`, `~/.config/omarchy` and fonts to their prior state (diff of a before/after file listing is empty apart from our state dir).
- [ ] `tools/px.py` samples in `desktop-windows`: focused border = `cyan`, terminal background = `bg`, terminal text = `paper`; in `border-unfocused` (the file manager made opaque for the capture, since stock draws inactive windows at 0.96 opacity, border included): unfocused border = `redDark`.
- [ ] No rounded corner anywhere in the seven scenes at 200% zoom.
- [ ] `omarchy agent look theme` clean; `tools/check` passes.

## Evidence in PR
Seven side-by-sides (ours vs stock Tokyo Night for the same scene, and vs the reference named in SURFACES.md), sample table.

## Not in this task
Shapes that tokens cannot express (chamfers), own plugins, terminal shader, GTK CSS.
