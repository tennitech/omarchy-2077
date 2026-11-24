# T12 Title splash, lock, boot logo

**Priority** P0 (lock) / P1 (splash, boot) · **Wave** 2 · **Depends on** Gate A, T02 · **Owns** `shell/plugins/nc77.title/`, the `[lock]` section of `theme/shell.toml`, `theme/preview*.png`, boot-logo part of the CLI

## Outcome
From power-on to desktop the machine looks like starting the game, with OMARCHY in pixel lettering as the title (SURFACES.md S12, S13, S15). This is the only place the pixel wordmark is used.

## Read first
DESIGN.md §8, ADR-005. `reference/title/omarchy-title.png`, screenshots `press-to-continue`, `breaching`, `configuring-system`, `save-game`. Upstream `shell/plugins/lock/` (read only), `bin/omarchy-plymouth-set`, `bin/omarchy-plymouth-set-by-theme`, `manual/41-branding.md`, `docs/theming.md` (login cover and intro sequencing).

## Build
- **Lock (tokens only):** the `[lock]` tokens in `theme/shell.toml` and the theme's default background so the stock lock shows the title art (plain version, darkened; the lock draws the current background blurred, ADR-005; capture it with `omarchy-shell lock preview`) with the field as a control field: cyan outline when active, red on failure, placeholder in red caps. Use every token ADR-005 lists; do not add code to the lock path.
- **Title splash (cosmetic overlay):** shown once per login by the `post-boot` hook after the user is already authenticated: fullscreen `title-with-wordmark` art with slow parallax of the bar layers; top-left `SYSTEM INIT` tag; centre-bottom a framed `PRESS ␣ TO CONTINUE.` chip (any key or click continues; auto-continues after 6s); then a 1.5s boot strip in the reference image's style: `SYSTEM  OMARCHY`, a framed `BOOTING...` with progress, `ARCH LINUX`, `HYPRLAND SESSION` with real kernel/session strings; then glitch out to the desktop. Must never block input for more than the splash itself, never appear on shell restart, and be skippable and disableable (`omarchy-2077 title off`, hub GRAPHICS "Login Intro").
- **Coordination with the wallpaper intro (T16):** upstream plays a background intro video at login under a black cover. Decide and document the sequence so they do not fight: splash on top first, intro plays underneath as the splash glitches out; or splash replaces the intro when both are enabled.
- **Boot and greeter:** CLI step `omarchy-2077 boot apply` runs `omarchy plymouth set <bg> <fg> theme/unlock.png` (needs sudo; the installer asks once and skips cleanly if declined) and `boot reset` runs `omarchy plymouth reset`. Record the limits of what colours/logo alone achieve; a fully custom Plymouth script and SDDM QML theme are listed as a P2 follow-up issue, not built here.
- `theme/preview.png` and `preview-unlock.png` for the theme picker, captured from real scenes.

## Done when
- [ ] Scenes `lock` (preview surface), `lock-failed`, `title`, `title-boot-strip`, plus `omarchy plymouth preview` output, vs `press-to-continue`, `breaching` and the title reference.
- [ ] Unlock works by password in the VM with our tokens; wrong password shows the red state; nothing of ours runs in the auth path (`grep` shows no change to lock or PAM files).
- [ ] Splash: appears once after login, not after `omarchy-restart-shell`; Esc, key and click all continue; disabled state verified.
- [ ] Common acceptance checks pass; scorecard attached.
