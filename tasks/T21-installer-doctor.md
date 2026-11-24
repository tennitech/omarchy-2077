# T21 Installer, doctor, safe mode, hooks

**Priority** P0 · **Wave** 4 · **Depends on** Waves 2 and 3 · **Owns** `bin/omarchy-2077`, `install.sh`, `uninstall.sh`, `hooks/`, `apps/menu-extension.jsonc`, `tests/install/`

## Outcome
One command installs, one removes, updates never leave the user with a broken desktop (ARCHITECTURE.md rules 1 to 4 and "Staying current" item 5).

## Build
- `curl -fsSL <raw install.sh> | bash` and `git clone && ./install.sh`: preflight (is this Omarchy, version within `compat/range`, architecture, free space), clone to `~/.local/share/omarchy-2077`, then `omarchy-2077 install`. Interactive summary of what will change; `--yes` for scripts; sudo is requested only for the optional boot logo step and can be declined.
- Install steps are a table of reversible operations (link, copy-with-backup, `omarchy` CLI call with recorded previous value). `status` prints the table with state; `uninstall` reverses in order and verifies; `update` = `git pull` + re-run + `doctor`.
- Use Omarchy's own commands for anything they cover (`omarchy plugin enable`, `omarchy bar use`, `omarchy theme set`, `omarchy icons set`, `omarchy hook install`, `omarchy font …`) rather than editing `shell.json` or state files by hand.
- `doctor [--quiet]`: Omarchy version vs range; every plugin loads (ask the shell: `listPlugins`, scan the journal for QML errors from our paths since last restart); theme staged; fonts present; hooks installed; fx/sfx config valid. Exit codes for scripts.
- **Safe mode:** `omarchy-2077 safe on|off`: disables our bar, menu, toasts, OSD, hub, HUD, title and returns to the stock ones while keeping the theme colours. `doctor` turns it on automatically when a P0 plugin fails to load, with one notification that says what failed and how to update.
- Hooks: `post-update.d/omarchy-2077` (doctor), `post-boot.d/omarchy-2077` (title splash trigger, fx restore), `theme-set.d/omarchy-2077` (when the theme is not `omarchy-2077`: clear screen shader, optionally hand the bar back to stock; when it is: restore).
- Menu extension: a `Omarchy 2077` submenu in the Omarchy menu (Settings hub, FX level, SFX, Safe mode, Update, Uninstall).
- Tests in the VM (`tests/install/`): fresh install; install twice; install over a user who already customised `shell.json`, `starship.toml`, GTK CSS; uninstall leaves a byte-identical home apart from our state dir (compare file listings and hashes of touched files); simulated plugin failure triggers safe mode; `omarchy update` (or the nearest safe simulation) followed by the post-update hook.
- Try Omarchy notes: verify on the `aarch64` `edge` image if one is published for VMs; otherwise document exactly what the owner must run at Gate C.

## Done when
- [ ] All install tests pass in CI on the stable image.
- [ ] Killing the installer at any step and re-running converges; `uninstall` after a partial install is clean.
- [ ] No write outside the paths allowed by ARCHITECTURE.md rule 1 (trace with `strace -f -e trace=file` or a before/after listing of `/usr`, `/etc`).
