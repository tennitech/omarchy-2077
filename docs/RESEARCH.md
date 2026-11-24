# Research notes

Facts the plan rests on, with where they came from and how sure we are. Gathered 2026-11-23. "Unconfirmed" means no primary source was found; verify before relying on it.

## 1. Omarchy

Source: `basecamp/omarchy`, branch `quattro`, commit `94a8c3c` (release 4.5.0, 2026-11-05), read directly. T00 re-verifies and writes `docs/UPSTREAM.md`.

- The desktop is one Quickshell (QML) process, `omarchy-shell`, built from plugins. Third-party plugins live in `~/.config/omarchy/plugins/<id>/` with a `manifest.json`; kinds are `bar`, `bar-widget`, `panel`, `overlay`, `menu`, `service`. CLI: `omarchy plugin add|clone|enable|validate`. Lock screen and polkit are first-party only.
- Themes live in `~/.config/omarchy/themes/<name>/`: `colors.toml`, `shell.toml`, `hyprland.lua` (Hyprland is configured in Lua), `backgrounds/` with optional `intros/*.mp4` and `loops/`, `unlock.png`, per-app files. Git-installed themes lose `*.lua`, terminal configs and `vscode.json`; hand-written or symlinked themes are staged in full.
- Other extension points: icon sets (`~/.config/omarchy/icons/<name>/*.svg.tpl`), user templates (`~/.config/omarchy/themed/*.tpl`), hooks (`~/.config/omarchy/hooks/{post-boot,post-update,pre-refresh-pacman,theme-set,font-set,battery-low}.d/`), menu extension (`~/.config/omarchy/extensions/omarchy-menu.jsonc`), branding text (`~/.config/omarchy/branding/`), `omarchy plymouth set`.
- Test infrastructure: a published VM image (`https://nightly.omarchy.org/stable/latest.json`), `test/ci-vm` (direct-kernel QEMU with KVM), screenshots and recording commands, `omarchy agent look plugin|theme`. Details in `TESTING.md`.
- Base packages include `quickshell`, `qt6-multimedia`, `qt6-svg`, `ffmpeg`, `imagemagick`, `grim`, `sddm`, `plymouth`.
- **Try Omarchy** (`omacom/try-omarchy`): Mac app, Apple Silicon, macOS 15+, runs the official `aarch64` image on the `edge` channel in a VM with GPU acceleration but no Vulkan; shared folder, clipboard, audio. "Changes no file that Omarchy owns."
- Windows: upstream documents running Omarchy in a VM; there is no native Windows port.

## 2. The game's interface

### Fonts

| Face | Role in the game | Licence | We use |
|---|---|---|---|
| Rajdhani (Indian Type Foundry) | Nearly all in-game UI text: Regular, Medium, SemiBold, Bold | SIL OFL 1.1 | Shipped, primary UI face |
| Orbitron | Small decorative numerals and labels | SIL OFL 1.1 | Shipped, decorative |
| Blender (Binnenland) | Diegetic screens, in-world websites | Commercial | **Not shipped.** Stand-in: Chakra Petch (OFL) |
| Refinery | Marketing website only | Commercial | Not used |
| Others in the game's font directory (arame, industry, digital_readout) | Minor | Mixed | Not used |

Free alternates if a face is missing a glyph: Oxanium, Tektur, Saira (all OFL). Monospace pairing for terminals: JetBrainsMono Nerd Font (already Omarchy's default) or Share Tech Mono.

Logo lettering: the game's wordmark is custom. Brush-style look-alikes exist ("Cyberpunk Is Not Dead", free; "Cyberway Riders", personal use). We do not ship either: T02 draws the OMARCHY brush wordmark as original vector art, using them at most as a visual reference for stroke character.

Confidence: high for Rajdhani and Orbitron (game files and modding documentation agree); medium for exact weights per element (measured from screenshots in T02).

### Colours

The game defines its UI colours in a style sheet (`main_colors.inkstyle`), published by the modding community (HUD Painter `DEFAULT.json`, Codeware `ThemeColors`). Those values are in `design/tokens.json`. Key ones: red `#FF6159`, active red `#FF7167`, dark red `#431618`, blue `#5EF6FF`, active blue `#28FFFF`, gold `#FFD741`, green `#1DED83`, backgrounds `#0E0E17` / `#121221` / `#161625`.

`#FCEE0A` yellow, `#00F0FF` cyan and `#FF003C` red are the **marketing** palette (box art, website). In the game's interface yellow appears almost only in the logo. We follow the interface, not the marketing.

Screenshots in `reference/` are 256-colour palette PNGs, so sampled values are approximate (`reference/measurements.md`).

### Motion and effects

No timings are published. The modding documentation names the animation and effect types the UI engine uses (glitch, scanline wipe, colour and transform interpolators) and notes that the HUD is drawn with ghosting and a spherical perspective warp. Durations in `tokens.json` are starting values; T20 measures the reference video frame by frame and corrects them.

### Sound

Game audio lives in packed archives and is extracted with WolvenKit; SoundDB (`sounddb.redmodding.org`) indexes event names. UI events of interest: `ui_menu_hover`, `ui_menu_onpress`, `ui_menu_mouse_click`, `ui_menu_tutorial_open`, `ui_menu_tutorial_close`, `ui_phone_sms`, `ui_hacking_access_granted`, `ui_hacking_access_denied`, `ui_terminal_positive`, `ui_terminal_negative`.

We do not ship game audio. T19 synthesises an original pack shaped after the character of those sounds. Freely licensed packs usable as raw material or fallback: Kenney Interface Sounds, UI Audio, Sci-Fi Sounds, Digital Audio (all CC0). An owner of the game can import their own extracted files locally with `omarchy-2077 sfx import`.

### Fan-content rules

CD PROJEKT RED's fan content guidelines (`cdprojektred.com/fan-content`) allow non-commercial fan work with a notice that it is unofficial and not approved or endorsed by them. They do not grant redistribution of extracted game assets, so we treat that as not permitted. Consequences for this repo:

- No game art, audio, fonts with commercial licences, logos or names in anything that ships.
- `reference/` (screenshots, video link) stays in the private repo and is stripped by `tools/export-public`.
- README carries the unofficial-fan-work notice. Omarchy's own name and logo are DHH/37signals' marks; check their guidance before publishing under a name containing "Omarchy".

This is a summary for engineering decisions, not legal advice; the owner decides about publication.

## 3. Prior art worth reading (not copying blindly)

| Project | What it offers | Licence |
|---|---|---|
| `augmented-ui` | CSS technique for chamfered and notched frames; good vocabulary for cut corners | BSD-2-Clause |
| `cdmorozov/kiroshi-shell` | A Quickshell shell in this style; QML ideas for cut-corner shapes | MIT |
| `bowenbride/wrayth` | Hyprland rice in this style | GPL-3.0 (do not copy code into this MIT repo) |
| `huangj1e/Hyprland-CRT-Shader`, `loqusion/hyprshade` | Screen shader technique and switching | MIT |
| `BustaChimes/ghostty-cyberdeck2077` | Ghostty theme and shader | MIT |
| `nuotsu/cyberpunk.nvim` | Neovim colour mapping | MIT |
| `CyberArch-Shell`, `hackrdotsh/ghostty-shaders` | Similar aims | **No licence: read only, copy nothing** |

Any code taken from an MIT or BSD project keeps its notice in `THIRD_PARTY_NOTICES.md`.

## 4. Devin (Cognition)

From `docs.devin.ai` (bots, billing, first run, skills, AGENTS.md, automations, computer use, blueprint reference, instructing Devin effectively, when to use Devin, best practices), `devin.ai/pricing` and the Devin Bots launch post, read 2026-11-23.

- **Bots** (launched 2026-11-17): persistent agents that own an outcome, read their Instructions at the start of every session, spawn child sessions on separate VMs, and report under "Needs you". Created from the sidebar (Bots > Create). Each Bot has its own mode and a default "child capability" mode. Available on Max, Teams and Enterprise.
- **Plans:** Free; Pro $20; Max $200 with a weekly quota (size not published, no daily cap, shared across cloud, CLI and desktop); Teams $80 a seat. After the quota, usage draws on-demand credits at API list prices; with neither, sessions pause.
- **Modes:** Lite, Normal (default), Ultra ("significantly more expensive"), Fusion (frontier lead plus cheaper sidekick; recommended for most users), SWE-2 (medium/high/max), Fast variants (about 2x speed at about 4x cost).
- **Machine:** a Linux VM per session from a snapshot, with a desktop and Chrome; "Computer use" toggle; blueprints (YAML with `initialize`, `maintenance`, `knowledge`) to preinstall tools; sessions sleep after idle and can be resumed for 14 days.
- **Repo conventions it reads:** `AGENTS.md` (first 16 KiB, automatically), Skills at `.agents/skills/<name>/SKILL.md`, PR template `devin_pr_template.md` before the standard one. It responds to PR comments and can auto-fix review findings. Automations can start sessions on a schedule or on GitHub events.
- **Their own guidance:** tasks a competent engineer could finish in about three hours or less; measurable success criteria; give verification commands; put all context up front.

Unconfirmed, verify in the account: size of the weekly quota; concurrent-session limit on Max; VM CPU/RAM/disk; whether `/dev/kvm` is usable in sessions (release notes say the VM "starts with hardware acceleration"); whether Docker is available; which models back each mode.

The promotion (one free month of Max plus $50 credits): third-party reports say it ended at 00:00 PT on 2026-11-23, that the credits are Bots-only and expire 7 days after redemption, and that the plan may renew at $200. Not confirmed by Cognition's own pages.

## 5. Observed in the owner's Devin account (2026-11-23)

These replace the "unconfirmed" items above where they overlap.

- Plan: Max, renews 2026-12-19 at $200. Weekly quota showed 0% used after two short sessions; resets every 7 days. On-demand balance $10.00, auto-reload off, so nothing can bill beyond that balance.
- A banner in the Bot's chat reads "Session usage covered by this promotion is free. Scheduled end: Nov 26, 2026, 5:05 PM EST." Work done through the Bot before then should not draw on the quota; confirm by watching the quota meter.
- **KVM works** on Devin's Linux machines; the stable Omarchy VM image boots to the Hyprland desktop (Omarchy 4.5.0-3) in about 10 seconds. The environment blueprint installs QEMU, ImageMagick, ffmpeg, shellcheck, glslang, Qt6 qmllint and caches the image.
- Mode picker: Fusion ("up to 30% cost savings"), Ultra ("highest intelligence"), Normal ("models like Opus 5.5 and GPT-6.2 Sol"), Lite. Fast mode is a per-mode toggle: "2.5x faster, 2x more expensive". New sessions had it on by default; turn it off.
- "Previews" are time-limited model picks, each with an end date (for example SWE-2 Lightning until Nov 25, GPT-6.2 Sol until Dec 1, Fable 5.2 until Nov 23). Cognition's docs say research previews "aren't optimized for everyday use" and publish no quota multipliers for them. Do not plan around them.
- Connecting a ChatGPT account (Go/Plus/Pro) makes GPT-model usage draw on that plan instead of the Devin quota; Fast mode is then unavailable, and sessions pause at the ChatGPT limit.
- A Bot bills to its creator: included quota first, then on-demand credits. The Bot has its own mode and a "Child Capability" mode (set to Normal). An on-demand cap per Bot is available under its Usage limits.
