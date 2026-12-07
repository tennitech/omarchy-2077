# Maintaining Omarchy 2077

How to keep the mod working as upstream Omarchy moves. Read `AGENTS.md` first; its rules (mod, not fork; one task per branch and PR; never weaken a check) apply here too.

## What watches upstream

- `compat/pin` records the upstream commit we last passed against. `compat/range` records the installer’s minimum version. The official repository now lives at `omacom/omarchy` and its default branch is `quattro`.
- `compat/watch.txt`: every upstream path whose contract we rely on, with the reason. A path ending in `/` covers the whole directory.
- `tools/upstream-watch`: compares an upstream checkout between `compat/pin` and its HEAD and prints a markdown report: changed watched files with short diffs, plugin manifest fields added or removed, new `shell.toml.tpl` keys our `theme/shell.toml` does not set and removed keys it does set, built-in plugins added or removed, and a three-way merge of every plugin we clone (`omarchy.clonedFrom`). Exit 0 means nothing we depend on changed, 1 drift, 2 error. `tools/upstream-watch --help` has the options.
- `.github/workflows/upstream-watch.yml`: runs the tool daily and by hand. It opens one issue titled `Upstream drift` (label `drift`), updates it when the report changes, and closes it when there is no drift any more. It does not boot a VM, run scenes, commit, open PRs or change `compat/pin`; those are the fixer's job. Manual inputs: `base` (compare from another upstream commit, for testing) and `dry_run` (report to the job summary only).

Run it locally:

```sh
git clone --filter=blob:none -b quattro https://github.com/omacom/omarchy.git /tmp/omarchy
tools/upstream-watch --upstream /tmp/omarchy --merge-dir /tmp/merge     # pin -> quattro HEAD
tools/upstream-watch --upstream /tmp/omarchy --base <older-sha> --head "$(cat compat/pin)"  # simulate drift
tools/upstream-watch --upstream /path/to/unpacked-tree --base-dir /path/to/tree-at-pin       # two plain directories
```

## Handling a drift issue

The issue body is a complete work order; an agent can be given it as its prompt with "Fix this issue in tennitech/omarchy-2077, following AGENTS.md and docs/MAINTAINING.md." By hand or by agent:

1. Branch `drift-<short head sha>` from main. One PR for the whole issue.
2. Work down the checklist. For each item:
   - **Watched file changed**: read the diff and the reason in `compat/watch.txt`. If the contract we use (a function, IPC call, token name, file layout, hook event) still holds, nothing to do; tick it. If it changed, fix our side (the file under `shell/`, `theme/`, `bin/` or `install.sh` that uses it). If upstream now contradicts one of `docs/decisions/`, stop and raise it: a broken ADR is the owner's decision.
   - **Cloned plugin file**: see "Re-cloning a built-in plugin" below. A clean three-way merge can be taken from the run's `upstream-merge` artifact or from `--merge-dir`; a conflicted one is resolved by hand, keeping upstream's logic and our view.
   - **New `shell.toml` key**: add it to `theme/src/shell.toml.in` from tokens (add the token in a separate `tokens:` PR first if it is missing), run `tools/gen-tokens`. **Removed key**: drop or rename it there.
   - **Manifest field**: if upstream's schema gained or lost a field, update our manifests and the `manifest` check in `tools/check` to match (never loosen it to pass).
   - **New built-in plugin**: decide whether it is a surface we style (`docs/SURFACES.md`). If yes, file a task; if no, note why in the PR. Add it to `compat/watch.txt` if we start depending on it.
3. Run `tools/check` and the `scenes` workflow (or `tools/vm` locally) on the branch; the watch itself does not run scenes.
4. Set `compat/pin` to the head commit named in the issue, in the same PR. Run `tools/upstream-watch --upstream <checkout>` again: it must exit 0.
5. Link the issue (`Fixes #N`). After merge the next watch run closes it if no new drift appeared.

If upstream moved but nothing we watch changed, the job summary says so and the pin can be bumped in a one-line PR.

## Omarchy 4.6.0 hardware test

The Intel MacBook test uses the stable release `v4.6.0` (`1b37ae97a9c2`). Compare against the release and then against the default branch to distinguish what ships from changes still on `quattro`.

```sh
tools/upstream-watch --upstream /tmp/omarchy --head v4.6.0
tools/upstream-watch --upstream /tmp/omarchy --base v4.6.0 --head origin/quattro
```

The candidate carries over the stable menu’s snapshot provider, app search ranking and dock guards, plus fullscreen notification delivery and the history replacement fix. The mod uses its own menu and toast layouts. The new camera and MV7+ panels use stock styling, and fingerprint setup stays first-party. Boot and greeter colors continue to use the theme’s `splash_*` keys through Omarchy’s theme command. [4.6.0 release](https://github.com/omacom/omarchy/releases/tag/v4.6.0) · [Upstream boot splash source](https://github.com/omacom/omarchy/blob/v4.6.0/docs/boot-splash.md#colors)

Record the exact Omarchy image tested in the PR. Advance `compat/pin` after the stable VM checks pass. Use the [hardware test checklist](USER-GUIDE.md) for the remaining MacBook-specific validation.

## Re-cloning a built-in plugin and reapplying our view

Our clones (`nc77.menu` from `omarchy.menu`, `nc77.osd` from `omarchy.osd`, `nc77.toasts` from `omarchy.notifications` once built) keep upstream's model, IPC and provider files byte-identical and replace only view files (ADR-002, ADR-003).

1. Copy the upstream plugin directory at the new head (`shell/plugins/<name>/` in the upstream checkout) over a scratch copy.
2. Keep our `manifest.json` (id `nc77.*`, `omarchy.clonedFrom`), our `i18n/` and our assets. Take upstream's version of every file we keep byte-identical.
3. For the view files we replaced, start from the three-way merge (`--merge-dir`), resolve conflicts so upstream's new behaviour is kept and our look is kept, and keep the kit-only and tokens-only rules.
4. Copy the result into `shell/plugins/nc77.<name>/`, run `tools/check`, sync to the VM and run that plugin's scenes.

## On a user's machine: doctor and safe mode

`omarchy-2077 doctor`, `omarchy-2077 safe on|off`, the hooks that run doctor after `omarchy update` and at login, and their exit codes are described in the header of `bin/omarchy-2077` and in ARCHITECTURE.md "Staying current" item 5. For a drift report from a user, ask for the output of `omarchy-2077 doctor`. The `install` workflow (`tests/install/guest.sh`) exercises all of it in the VM.

## Cutting a release

T23 owns the release process and may refine this section.

1. Main is green: `check`, all scenes, and no open `Upstream drift` issue.
2. Update the version in every `shell/plugins/nc77.*/manifest.json` that changed, and write the release notes.
3. Tag `vX.Y.Z` on main with `compat/pin` in the tag message, and publish a GitHub release with the install line. Publishing anything public is the owner's call (AGENTS.md).

## Adding a surface

1. A row in `docs/SURFACES.md` naming the reference screenshot and the upstream surface it replaces.
2. A task file under `tasks/` with its "Owns" paths, built from `shell/kit/` only.
3. Every upstream file the surface depends on goes into `compat/watch.txt` with its reason, so the watch covers it from the next run.
4. Scenes under `tests/scenes/` for the surface.
