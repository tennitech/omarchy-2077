# T00 Upstream audit and decisions

**Priority** P0 · **Wave** 1 · **Depends on** nothing · **Owns** `docs/decisions/`, `docs/UPSTREAM.md`, `compat/`

## Outcome
Every assumption in `docs/ARCHITECTURE.md` is either confirmed against the current Omarchy source or corrected, and the open design decisions are settled in writing so that no later task has to research upstream again. No product code.

## Read first
`docs/ARCHITECTURE.md`, `docs/SURFACES.md`. Then clone `https://github.com/basecamp/omarchy` (branch `quattro`) and read: `AGENTS.md`, `docs/omarchy-shell.md`, `docs/theming.md`, `docs/menu.md`, `docs/notifications.md`, `docs/testing.md`, `docs/update-process.md`, `docs/file-layout.md`, `agents/skills/shell-dev.md`, `agents/skills/motion.md`, `agents/skills/visual-verification.md`, `default/agents/skills/omarchy-make-plugin/SKILL.md`, `default/agents/skills/omarchy-make-theme/SKILL.md`, `shell/services/PluginRegistry.qml`, `shell/Commons/Style.qml`, `shell/Commons/Color.qml`, `default/themed/shell.toml.tpl`, `default/themed/hyprland.lua.tpl`, `default/hypr/looknfeel.lua`, `bin/omarchy-plugin-clone`, `bin/omarchy-theme-set`, `manual/31-dotfiles.md`, `manual/32-shell-plugins.md`.

## Build
1. `docs/UPSTREAM.md`: the upstream commit and version audited; a table "claim in ARCHITECTURE.md → confirmed / corrected (with file:line)". Fix ARCHITECTURE.md and SURFACES.md where they were wrong.
2. Decisions, one short ADR each in `docs/decisions/` (context, options, decision, consequence):
   - **ADR-001 Kit sharing.** Can several third-party plugins import one shared QML directory through a relative symlink (`kit -> ../../kit`) and still hot-reload? Prove it with a throwaway two-plugin test in the VM or, if T01 is not merged yet, by reading the loader. Otherwise choose one multi-kind plugin.
   - **ADR-002 Menu and launcher.** What draws the app launcher today (the `[launcher]` tokens are "consumed outside shell QML")? Own `menu` plugin vs clone of `omarchy.menu`: which keeps `omarchy-menu.jsonc`, `when:`/`checked:` evaluation and user extensions working with the least copied code? How does a third-party menu get the app list (the application-library facade)?
   - **ADR-003 Notifications.** Clone `omarchy.notifications` vs tokens only vs own service. Check what the facade allows a third-party service to register (the DBus notification server can have one owner).
   - **ADR-004 Bar data sources.** For each item our bar shows (workspaces, focused window, memory, battery, volume, network, clock, tray, media), name the Quickshell service or upstream proxy that provides it without polling.
   - **ADR-005 Lock and polkit.** Confirm they are first-party only; list every `[lock]` and `[polkit]` token and what `unlock.png` and the lock background accept. Find the lock preview surface upstream's tests use.
   - **ADR-006 Screen shader.** Exact Lua syntax to set and clear Hyprland's screen shader at runtime in Omarchy 4 (`hyprctl` / `hl.*`), and whether it survives `omarchy-theme-set`'s reload.
   - **ADR-007 Bar click routing.** How our bar opens `nc77.hub` on a tab, and how the stock panels remain reachable in safe mode.
   - **ADR-008 Sound playback.** `QtMultimedia SoundEffect` inside the shell vs spawning `pw-play`; latency and whether the import is available to plugins.
3. `compat/watch.txt` (upstream paths whose contract we depend on, one per line with a reason), `compat/pin` (audited commit), `compat/range` (minimum Omarchy version).
4. Anything in the plan that upstream makes impossible or much easier: list under "Plan changes" in the PR description and update the affected task files.

## Done when
- [ ] Every ADR above exists and ends in one unambiguous decision.
- [ ] `docs/UPSTREAM.md` has no "unknown" rows.
- [ ] ARCHITECTURE.md, SURFACES.md and affected task files agree with the ADRs.
- [ ] `compat/` files exist.

## Not in this task
Writing plugins, themes or tools.
