# T01 Test harness and CI

**Priority** P0 · **Wave** 1 · **Depends on** T00 · **Owns** `tools/` (except `px.py`), `tests/`, `.github/workflows/`, `docs/decisions/ADR-000-test-loop.md`

## Outcome
Anyone (agent or CI) can boot stock Omarchy, install this repo into it, drive the desktop and get screenshots and recordings out with one command each, as specified in `docs/TESTING.md`.

## Read first
`docs/TESTING.md` (the spec for this task). Upstream: `test/ci-vm`, `.github/workflows/test.yml`, `test/headless`, `agents/skills/visual-verification.md`, `bin/omarchy-agent-look-plugin`.

## Build
1. **Probe the machine** and write ADR-000: is `/dev/kvm` present and usable, is Docker usable, CPU/RAM/disk, time from `tools/vm up` to desktop-ready with KVM (and with software emulation if there is no KVM). Decide the standard loop (local VM or CI artifacts) by the rule in TESTING.md.
2. `tools/vm` with the subcommands in TESTING.md. Cache the image under `~/.cache/omarchy-2077/` keyed by sha256. Resolution and scale are set inside the guest with Hyprland monitor config after boot. `sync` copies the working tree and runs the installer if `bin/omarchy-2077` exists, otherwise only copies.
3. `tools/shots` (`gallery`, `scenes [name…]`, `motion <scene>`) and the scene runner: each `tests/scenes/<name>.sh` declares `REF=<screenshot name>` and optional `CROP=`, sets up state, the runner captures, tears down, and calls `tools/sxs`. Provide scenes `stock-desktop`, `stock-menu`, `stock-notification` against stock Omarchy so the harness is proven before any of our UI exists.
4. `tools/sxs` (ImageMagick or Pillow): reference left, ours right, equal height, labels, optional crop, optional 200% zoom inset.
5. `tools/check` (L0): parsers, `qmllint`, `shellcheck`, token lint, forbidden-string scan (list in `tests/forbidden.txt`: the game's title and studio names, in-world corporation and character names, weapon words), GLSL check. It must pass on the current tree.
6. `tools/gate` collecting evidence folders and zips.
7. Workflows `check.yml` and `scenes.yml` as specified; `scenes.yml` uploads `out/` and posts a contact sheet comment. Keep Actions minutes low: path filters, concurrency cancel, image fetched to `/dev/shm` like upstream.
8. `tools/bootstrap.sh`: idempotent install of everything a fresh agent machine needs (qemu, ffmpeg, imagemagick, python deps, qml tooling, gh). Also write `devin/blueprint.yaml` that runs it and pre-fetches the VM image, following Devin's blueprint reference, and say in the PR that the owner should apply it in Devin's environment settings.

## Done when
- [ ] `tools/bootstrap.sh && tools/vm up && tools/shots scenes stock-desktop stock-menu stock-notification && tools/vm down` works from a clean machine and produces three side-by-sides.
- [ ] `tools/vm rec` yields a 60fps clip and `tools/shots motion` a frame strip.
- [ ] Both workflows are green on the PR; the contact-sheet comment appears.
- [ ] ADR-000 states the loop every later task must use, with measured timings.
- [ ] `tools/check` passes.

## Evidence in PR
The three side-by-sides, the timings table, a link to the green workflow run.

## Not in this task
Any Omarchy 2077 UI.
