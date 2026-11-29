# ADR-009 Title splash, login intro and boot splash

Status: proposed (T12, upstream `quattro`)

## Context and findings
- Upstream's login sequence (`docs/theming.md`): on a fresh login the startup cover (`shell/startup-cover.qml`) draws the boot splash's look above the bar and wallpaper until the bar has loaded and the background intro (OWE) has a moving frame, then fades over 420 ms. Login intros are keyed on the Hyprland instance signature, so they play once per login and not on a shell restart.
- Post-boot hooks (`~/.config/omarchy/hooks/post-boot.d/`) run once when the desktop starts, after sign-in (`default/agents/skills/omarchy/hooks.md`).
- The boot splash and the login screen no longer take an image: `omarchy-plymouth-set` and `unlock.png` are gone from `quattro`. Both take only `splash_background`, `splash_foreground`, `splash_accent` and `splash_error` from `colors.toml`, which `omarchy-theme-set` writes through a passwordless sudoers rule (`docs/boot-splash.md`, Colors). Plymouth only draws the shutdown splash and Apple Silicon's unlock, in Omarchy's own look, which no theme changes.

## Decision
1. **Order at login.** The title splash (`nc77.title`) is summoned by our post-boot hook (`omarchy-2077 hook post-boot` runs the installed plugin's `post-boot.sh` after its doctor check, never in safe mode), after the startup cover has gone. It sits on the overlay layer, so the intro video plays underneath it; when the splash glitches out the desktop is already showing the intro's end or the still. The splash never replaces or delays the intro and never takes part in sign-in.
2. **Once per login.** The hook writes `$XDG_RUNTIME_DIR/nc77-title-$HYPRLAND_INSTANCE_SIGNATURE` and does nothing when it exists, the same key upstream uses for login intros.
3. **Off switch.** `~/.config/omarchy-2077/title.json` with `"enabled": false`, written by `omarchy-2077 title on|off` and the hub's GRAPHICS "Title Screen" row (the GRAPHICS "Login Intro" row was already Omarchy's own background-intro switch, so the title gets its own label). Uninstall removes the file.
4. **Boot splash and login screen.** Colours only, as upstream allows: `splash_*` in `colors.toml` from `design/tokens.json` (`omarchyPalette`). No `boot apply` command is needed: `omarchy-theme-set` applies them. A custom splash image or greeter QML would mean editing files Omarchy owns and is out of scope (P2 at most, and only through an upstream extension point if one appears).

## Consequence
The pixel OMARCHY wordmark appears on the title splash only; the lock shows the title art without it (ADR-005), and the boot splash shows upstream's logo in our colours.
