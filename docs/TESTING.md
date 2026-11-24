# Testing and visual verification

A desktop shell cannot be verified by unit tests alone, and booting an operating system for every change is slow. The ladder below keeps the cheap checks in front and makes the expensive one scriptable. T01 builds it; every later task uses it.

## The ladder

| Level | What | Cost | When |
|---|---|---|---|
| L0 Static | `tools/check`: JSON/TOML/JSONC parse, manifest schema, `qmllint` on our QML (Qt 6.12, Quickshell and upstream `qs.*` modules from an Omarchy-stable container, `tools/qmllint/Dockerfile`; plugins staged with their `kit/` copy; zero warnings), `shellcheck`, token lint (no hex colour, px size, duration or font name outside generated files), forbidden-string scan (game names, weapon words), GLSL compile check with `glslangValidator` | seconds, no display | every commit, CI |
| L1 Gallery | `nc77.gallery` overlay renders every kit component in every state on a 1920x1080 sheet, running in the real shell inside the test VM; `tools/shots gallery` saves `out/gallery/*.png` | ~10 s per run once the VM is up | kit work, token changes |
| L2 Scenes | `tools/shots scenes` drives the real desktop in the VM through scripted states and saves `out/scenes/<scene>.png` | ~1 to 2 min for the full set | every surface PR, CI |
| L3 Motion | `tools/shots motion <scene>` records 60fps clips of transitions and tiles frames into strips | minutes | motion and FX tasks |
| L4 Real machine | The mod installed in Try Omarchy on the Mac | human, ~15 min | Gate C |

## The test VM (L1 to L3)

Upstream publishes an installed Omarchy as a VM image and boots it in CI for its own tests. We reuse that mechanism instead of inventing one. Read these upstream files first: `test/ci-vm`, `.github/workflows/test.yml`, `agents/skills/visual-verification.md`, `docs/testing.md`.

Key facts from upstream's CI:

- `https://nightly.omarchy.org/stable/latest.json` gives `.vm.url` (qcow2), `.vm.sha256`, `.vm.unpacked` (base URL for `vmlinuz`, `initrd`, `cmdline`), `.omarchy_version`.
- Boot is direct-kernel QEMU with KVM, `virtio-vga`, user networking with an SSH port forward; an SSH key is injected through an SMBIOS systemd credential; the user is `omarchy`; the desktop session starts by itself and publishes `HYPRLAND_INSTANCE_SIGNATURE` in the user systemd environment.
- GitHub's `ubuntu` runners expose `/dev/kvm`; upstream runs QEMU from an Arch container there.
- Idle blanking must be disabled first: `systemd-run --user --quiet --collect --wait omarchy-toggle-idle stay-awake`.
- From SSH, export `HYPRLAND_INSTANCE_SIGNATURE` and `WAYLAND_DISPLAY` before `hyprctl`, capture or recording commands.
- Screenshots: `omarchy capture screenshot fullscreen save` (or `grim`). Recording: `omarchy screenrecord --fullscreen` / `--stop-recording`.
- Driving the UI: `omarchy-shell <target> <method>` for IPC, `omarchy-shell shell summon <plugin-id> '<json>'`, `omarchy-notification-send`, `wtype` for typing, `hyprctl dispatch` / `hyprctl eval` for focus and pointer moves. Global keybindings need QMP key injection from the host, not `wtype`.

`tools/vm` wraps this:

```
tools/vm up [--channel stable|edge] [--res 1920x1080] [--scale 1]   # fetch+cache image, boot, wait for SSH and desktop
tools/vm sync        # rsync the repo into the VM and run bin/omarchy-2077 install --dev
tools/vm sh '<cmd>'  # run a command in the desktop session environment
tools/vm shot <out.png>
tools/vm rec start|stop <out.mp4>
tools/vm key '<qmp key combo>'
tools/vm down
```

The VM stays up for a whole work session; the edit-to-screenshot loop is `tools/vm sync && tools/shots <what>`.

**If the Devin machine has no usable `/dev/kvm`:** T01 measures software-emulated boot time. If the desktop is not up within 5 minutes, the fallback loop is CI: push the branch, the `scenes` workflow runs on GitHub's KVM runners and uploads `out/` as an artifact, fetch it with `gh run download`. Slower per iteration (several minutes) but needs nothing from the agent's machine. T01 records which loop applies in `docs/decisions/ADR-000-test-loop.md`, and every later task follows it.

The VM uses software GL (`llvmpipe`), so shaders render correctly but slowly; frame-rate claims are checked at L4 only.

## Scenes (L2)

A scene is a small script in `tests/scenes/<name>.sh` that puts the desktop into one state and names the reference it is compared with. T01 creates the runner and the first three; each surface task adds its own.

| Scene | State | Compared with |
|---|---|---|
| `desktop-idle` | Empty workspace 1, wallpaper, bar, HUD widgets | `gameplay`, `inventory` (bar) |
| `desktop-windows` | Terminal + file manager tiled, one focused | `storage` |
| `menu-root`, `menu-sub` | Omarchy menu open, third item selected; a submenu | `main-menu`, `pause` |
| `hub-sound` … `hub-keybindings` | Each hub tab, one row focused | `sound`, `video`, `graphics`, `key-bindings` |
| `toast-info`, `toast-message`, `toast-success`, `toast-critical`, `toast-stack` | Sent with `omarchy-notification-send` | `entering-a-new-area`, `incoming-call`, `level-up`, `attention` |
| `osd-volume`, `osd-mute` | After volume IPC | `sound` |
| `power-menu`, `power-confirm` | Session menu; confirm on Shut Down | `pause`, `confirm-save` |
| `title` | Title splash | `press-to-continue`, title art |
| `lock` | Lock preview surface (upstream renders LockView without engaging the lock for its tests; reuse that) | `press-to-continue` |
| `polkit` | An auth prompt | `confirm-save` |
| `terminal`, `btop`, `nvim`, `files`, `browser` | Apps with sample content | `messages`, `vehicles-database` |
| `picker-theme`, `clipboard`, `emoji` | Stock overlays under our tokens | `select-difficulty-level` |

`tools/sxs <reference.png> <ours.png> <out.png> [--crop x,y,w,h]` writes a labelled side-by-side (reference left, ours right, same scale). These images are what an agent looks at and what goes in the PR.

## Scorecards

Each surface task ends with a scorecard (template in `.agents/skills/visual-qa/SKILL.md`): objective rows (token colours at named sample points, measured sizes, fonts actually loaded per `fc-match`/QML `fontInfo`, zero QML warnings) and judged rows (five design signatures from DESIGN.md §1, each pass/fail with one sentence). A PR may merge only with every objective row passing and at most one judged row marked as a follow-up issue.

The judged rows are filled by a **separate reviewer session** that did not write the code and is told to look for differences, not to confirm. This is the main protection against a weaker model approving its own work.

## CI (GitHub Actions)

- `check.yml` on every push: L0. Target under 2 minutes.
- `scenes.yml` on PRs that touch `shell/`, `theme/`, `fx/`, `apps/`: boot the stable image, install, run all scenes, upload `out/` as an artifact, post the side-by-side contact sheet as a PR comment. Target under 12 minutes.
- `upstream-watch.yml` nightly: see ARCHITECTURE.md "Staying current".

A private repo on a free GitHub plan has 2,000 Actions minutes a month; `scenes.yml` must be path-filtered and cancel superseded runs to stay inside that.

## Gates (human + Fable review)

Three points where work stops until reviewed against the references by someone other than the builder:

- **Gate A, after T04:** the gallery. Everything else inherits from the kit, so a wrong kit multiplies. Evidence: `out/gallery/*.png` and side-by-sides for toggle, selector, slider, tab strip, menu item, list row, dialog card, key hints.
- **Gate B, after Wave 2:** the full scene set.
- **Gate C, before v1.0:** the mod running in Try Omarchy on the Mac, with FX and SFX, including install, `omarchy update`, uninstall.

`tools/gate <A|B|C>` collects the evidence into `out/gate-<x>/` with an `index.md` and zips it. See DEVIN-RUNBOOK.md for what to do with the zip.
