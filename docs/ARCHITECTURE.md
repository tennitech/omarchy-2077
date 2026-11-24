# Architecture

Omarchy 2077 is a **mod that installs on top of stock Omarchy 4.x**. It is not a fork and it never edits a file Omarchy owns.

## Why a mod and not a fork

Omarchy (repo `basecamp/omarchy`, default branch `quattro`, release 4.5.0 on 2026-11-05) lands commits daily and ships migrations on every `omarchy update`. A fork would need a rebase per release and would break the official update path, Try Omarchy on the Mac (which boots the official `aarch64` image and "changes no file that Omarchy owns"), and the VM image our tests boot.

Omarchy 4 made the fork unnecessary. The whole desktop (bar, menu, panels, notifications, OSD, lock, dock) is one Quickshell process, `omarchy-shell`, written in QML and built from **plugins**, and third-party plugins are a supported, documented extension point. Combined with the theme system, user templates, icon sets, hooks and menu extensions, everything we need is reachable from the user's home directory.

Rules that follow from this:

1. Write only under `~/.config`, `~/.local/share`, `~/.local/state/omarchy-2077`. Never under `/usr/share/omarchy` or `$OMARCHY_PATH`.
2. System-level pieces (Plymouth, SDDM) go only through Omarchy's own commands (`omarchy plymouth set`), never by writing system files ourselves.
3. No compiled code: QML, JS, GLSL, shell, TOML, CSS, SVG only. No Hyprland C++ plugins. The same tree must work on `x86_64` and `aarch64`.
4. Uninstall must restore the stock desktop exactly.

## Extension points we use

All verified against upstream at commit `94a8c3c` (2026-11-23); the claim-by-claim audit is in [UPSTREAM.md](UPSTREAM.md). Paths in the "Upstream doc" column are in the Omarchy repo.

| # | Channel | Installed to | What we put there | Upstream doc |
|---|---|---|---|---|
| 1 | Theme | `~/.config/omarchy/themes/night-city` (symlink to `theme/` in this repo) | `colors.toml`, `shell.toml`, `hyprland.lua`, `backgrounds/` (+ `intros/`, `loops/`), `unlock.png`, `btop.theme`, `ghostty.conf`, `neovim.lua`, `qtengine.colors`, `chromium.theme`, `obsidian.css`, `keyboard.rgb`, previews | `docs/theming.md` |
| 2 | Shell plugins | `~/.config/omarchy/plugins/nc77.*` (real copies of `shell/plugins/*` with `shell/kit/` copied in as `kit/`; never symlinks, see ADR-001) | Our own bar, hub, power menu, title overlay, desktop HUD, SFX service; clones of the menu, notifications and OSD | `docs/omarchy-shell.md`, `default/agents/skills/omarchy-make-plugin/SKILL.md` |
| 3 | Icon set | `~/.config/omarchy/icons/night-city` | `*.svg.tpl` app icons drawn in theme colours | `docs/theming.md` (App icons) |
| 4 | Hooks | `~/.config/omarchy/hooks/{post-update,post-boot,theme-set}.d/` | Re-verify after updates, start-of-session title, follow theme switches | `manual/31-dotfiles.md` |
| 5 | Menu extension | `~/.config/omarchy/extensions/omarchy-menu.jsonc` | A "Night City" submenu: FX level, SFX, reapply, uninstall | `docs/menu.md` |
| 6 | Branding | `~/.config/omarchy/branding/{screensaver,about}.txt` | Wordmark for screensaver and About | `manual/41-branding.md` |
| 7 | Boot logo/colours | via `omarchy plymouth set <bg> <fg> <logo.png>` | Plymouth + SDDM colours and logo | `manual/41-branding.md` |
| 8 | User app config | `~/.config/gtk-{3,4}.0/gtk.css`, `~/.config/starship.toml`, cursor theme in `~/.local/share/icons`, fonts in `~/.local/share/fonts` | App chrome, prompt, cursor, fonts | n/a (plain XDG) |

### Facts about the theme channel that shape the design

- A theme the user wrote by hand, or a **symlink to a working copy**, is staged in full. A theme cloned by `omarchy theme install <git url>` has its `*.lua`, terminal configs and `vscode.json` dropped. We therefore install by symlink (full power) and, as a secondary deliverable, keep the theme directory valid as a colour-only theme for people who install it from git.
- `shell.toml` controls shell surface roles, control states, borders (solid or gradient, per-side widths), spacing, type scale and bar size. It does **not** control shape (no chamfers) or font family (the shell uses the fontconfig `monospace` alias, set by `omarchy font set`).
- A background can have a silent **intro video** (`backgrounds/intros/<same-name>.mp4`, 5 to 7 s) that plays at login and on theme switch, and a **loop** (`backgrounds/loops/`). This is the supported way to get a boot cinematic and a living wallpaper.
- `unlock.png` is the logo Plymouth and SDDM show (`omarchy-plymouth-set-by-theme`). The lock screen does not use it: it shows the current background, blurred (ADR-005).

### Facts about the plugin channel that shape the design

- Kinds: `bar` (replaces the whole bar), `bar-widget`, `panel`, `overlay`, `menu`, `service`. A manifest may declare several kinds.
- Third-party plugins run unsandboxed in the shell process but receive **capability-scoped facades**, not the trusted host objects. **Authentication is first-party only**: the lock screen (`omarchy.lock`) and polkit agent (`omarchy.polkit`) cannot be replaced by a plugin. We style those two through `shell.toml` (`[lock]`, `[polkit]`) and `unlock.png` only. Do not attempt to work around this.
- `omarchy plugin clone omarchy.<x>` copies a built-in into `~/.config/omarchy/plugins/<user>.<x>`, records `clonedFrom` in its manifest, and routes calls for the original id to the clone. A clone is a fork of upstream QML and will drift, so we clone only when a surface cannot be done as our own plugin. We clone `omarchy.menu` (ADR-002), `omarchy.notifications` (ADR-003) and `omarchy.osd` (T11); a clone may carry our own id (`nc77.*`) as long as the manifest records `omarchy.clonedFrom`, and enabling it disables the source.
- Plugins must contain no symlinks: `omarchy plugin validate` and the shell's load checks reject them, and the hot-reload watcher does not follow them (ADR-001).
- The shared UI kit `qs.Ui` (Panel, Button, Toggle, Dropdown, PanelSlider, PopupCard, KeyboardPanel) belongs to the package and cannot be restyled beyond tokens. That is why we ship **our own kit** and our own surfaces instead of reskinning the built-in panels.
- Upstream rules our QML must follow: qualify the palette as `Commons.Color` (Qt 6.12 has its own `Color`); `textFormat: Text.PlainText` on any text that shows external data; every duration through `Style.duration(ms)`; no polling timers when an event source exists; `open(payloadJson)` / `close()` on panels, overlays and menus.
- `qt6-multimedia`, `qt6-svg`, `ffmpeg`, `imagemagick`, `grim` are in Omarchy's base package list, so sound playback, SVG and capture need no extra packages.

## Repo layout (target)

```
theme/                      -> ~/.config/omarchy/themes/night-city
shell/kit/                  shared QML kit (Nc* components, generated Tokens.qml, shaders/)
shell/plugins/nc77.bar/     kind: bar            HUD top bar
shell/plugins/nc77.menu/    kind: menu           clone of omarchy.menu: Omarchy menu + launcher grid (ADR-002)
shell/plugins/nc77.hub/     kind: overlay        fullscreen Settings hub with tabs
shell/plugins/nc77.power/   kind: overlay        pause-menu style session menu + confirm dialog
shell/plugins/nc77.toasts/  kind: service        clone of omarchy.notifications, our Toast view (ADR-003)
shell/plugins/nc77.osd/     kind: panel          clone of omarchy.osd, our view (T11)
shell/plugins/nc77.title/   kind: overlay        title / "press to continue" splash (cosmetic, not auth)
shell/plugins/nc77.hud/     kind: service        desktop HUD widgets on the background layer
shell/plugins/nc77.sfx/     kind: service        UI sound effects
shell/plugins/nc77.gallery/ kind: overlay        dev only: renders every kit component and state
icons/night-city/           -> ~/.config/omarchy/icons/night-city
cursors/                    hyprcursor + Xcursor theme
fonts/                      OFL fonts we ship
sounds/                     original sound pack (generated by tools/gen-sfx) + README for local imports
apps/                       gtk css, starship, fastfetch, tmux, vscode, etc.
fx/                         Hyprland screen shader (GLSL) at three levels
bin/omarchy-2077            CLI: install | uninstall | status | doctor | fx | sfx | update
install.sh / uninstall.sh   thin wrappers around the CLI
tools/                      px.py, gen-tokens, vm (test VM driver), shots (scene capture), sxs (side-by-side), upstream-watch
tests/                      static checks + scene scripts
design/tokens.json          source of truth for the look
reference/                  game screenshots, catalogue, title art (private; stripped on public export)
```

How plugins share the kit (ADR-001): the repo keeps one `shell/kit/`; install and `tools/vm sync` copy it as a real `kit/` directory into every installed plugin folder, and QML imports it as `import "kit"`. Symlinks are rejected by the plugin loader's checks and are not watched for hot reload; a single multi-kind plugin cannot hold several overlays and clones.

## What each OS surface becomes

See [SURFACES.md](SURFACES.md) for the full map from desktop surface to game reference, implementation channel and acceptance checks.

## Effects: how "curved, like a CRT" is done without breaking input

The game's menus and HUD look curved because they are drawn on a slightly spherical plane with lens distortion and chromatic fringing at the edges. A compositor screen shader that bends the whole picture also bends where things appear relative to the pointer, so we split the effect:

- **Geometry curvature (always on):** our own surfaces draw the curve. Long rules bow by a few pixels (`shape.barRule.sagitta`), side panels get a small perspective rotation (`Rotation` on the Y axis, which Qt maps input through correctly), HUD widgets in the corners are tilted toward the centre.
- **Per-surface shaders (level subtle and up):** scanlines, glow, chromatic fringe and glitch transitions are `ShaderEffect`s inside our QML, applied to our layers only.
- **Screen shader (level full only):** `fx/full.frag` through Hyprland's `decoration.screen_shader`, set from our theme's `hyprland.lua` so it survives reloads (ADR-006), adds barrel distortion, vignette, grain and aberration to the whole output. It is opt-in because distortion offsets the pointer by up to ~20 px in the corners at 1080p.

Levels are `off`, `subtle` (default), `full`, switched by `omarchy-2077 fx <level>` and by the Graphics tab of the hub (Film Grain, Chromatic Aberration, Scanlines, Curvature toggles, mirroring the game's own Graphics settings). Level `off` must cost nothing: no shader passes loaded.

Shaders must be GLSL ES 3.0 compatible and cheap: Try Omarchy on the Mac renders through virtio-gpu without Vulkan.

## Staying current with Omarchy

1. **Nothing to rebase.** `omarchy update` replaces the package; our files live in the home directory and survive.
2. **Declared dependencies.** `compat/watch.txt` lists every upstream file whose contract we rely on, with the reason (plugin registry, facades and load checks, the cloned plugin sources, theme staging and templates, Hyprland theme loading, menu routing, hooks, packages). `compat/pin` holds the upstream commit we last passed against.
3. **Nightly watch (GitHub Actions cron, free):** `tools/upstream-watch` diffs the watched files between `compat/pin` and upstream `HEAD`; boots the current stable Omarchy VM image, installs the mod, runs `omarchy-2077 doctor` and the scene suite. If watched files changed or anything fails, it opens or updates one issue titled `Upstream drift` with the diff and failing scenes. If nothing fails, it bumps `compat/pin` by PR.
4. **Repair.** While the Devin subscription is active, a Devin automation triggers a session on that issue. Afterwards, the issue is the work order for any agent: it contains the diff, the failing screenshots and the files to touch.
5. **On the user's machine:** the `post-update` hook runs `omarchy-2077 doctor --quiet`, which checks the installed Omarchy version against `compat/range`, validates our plugins load without QML errors, and on failure switches to **safe mode** (stock bar and menu, theme colours kept) with one notification explaining how to update the mod. A broken mod must never leave the user without a working bar.

## Platforms

| Host | How Omarchy runs | Status |
|---|---|---|
| Mac (Apple Silicon) | Try Omarchy app, official `aarch64` image, `edge` channel | Primary acceptance target (Gate C) |
| PC | Native install or the published `x86_64` VM image | What CI and Devin test against |
| Windows | Omarchy in a VM (VirtualBox per upstream manual; Hyper-V/VMware also work with the ISO) | Same mod, no extra code; documented in README after v1 |

Because `edge` on ARM can be ahead of `stable` on x86, `doctor` reports the installed Omarchy version and CI runs the scene suite against both `stable` and `edge` images when both exist.
