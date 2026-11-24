# ADR-000 Test loop

Status: accepted (T01, Omarchy 4.5.0-3 stable image `fea962bb…`, upstream `quattro` @ `94a8c3c`)

## Context
docs/TESTING.md: if the Devin machine has a usable `/dev/kvm`, later tasks iterate against a local VM; if not, and a software-emulated boot does not reach the desktop within 5 minutes, the loop is CI artifacts. T01 probed the Devin machine on 2026-11-24.

| Probe | Result |
|---|---|
| `/dev/kvm` | present, `crw-rw---- root kvm`, the `ubuntu` user is in `kvm`: usable |
| Docker | usable (server 29.9.2, `docker ps` works); not needed by the VM loop, used by `tools/check` for qmllint (`tools/qmllint/Dockerfile`: Omarchy stable's Qt 6.12 and Quickshell, ~55 s to build once) |
| CPU / RAM / disk | 8 vCPUs, 31 GiB RAM, 107 GiB free on `/` |
| Host OS | Ubuntu 22.04.5, QEMU from apt |
| Image | `https://nightly.omarchy.org/stable/latest.json`, cached at `~/.cache/omarchy-2077/<sha256>/` with `stable-latest` pointing at it |

Timings (`tools/vm up`, 4 vCPUs, 6 GiB, image already cached; "ready" = SSH up, Hyprland in the user environment, `omarchy-shell` answering three pings in a row, idle inhibited, monitor at 1920x1080 scale 1, wallpaper faded in and two frames in a row identical):

| Step | KVM | Software emulation (TCG, `NC77_ACCEL=tcg`) |
|---|---|---|
| QEMU start to SSH | 5.1 to 7.6 s | 26.3 s |
| QEMU start to desktop ready | 17.8 s (11 to 12 s before waiting for the wallpaper fade) | 168.3 s (without the fade wait) |
| Guest `systemd-analyze` | 4.5 s (graphical target after 1.8 s userspace) | 25.0 s |
| `tools/shots scenes` (3 stock scenes) | 10 s | not measured |
| `tools/shots motion stock-menu` (2.7 s clip at 60fps + strip) | 4 s | not measured |
| up + 3 scenes + motion + down, VM stopped, image cached | 33 s | |

## Decision
**The standard loop is the local KVM VM.** Every later task works like this:

1. `tools/bootstrap.sh` once per machine (idempotent; the Devin blueprint runs it).
2. `tools/vm up` once per work session; it stays up.
3. After each change: `tools/vm sync && tools/shots scenes <your scenes>` (or `tools/shots gallery`), then open `out/sxs/<scene>.png` and read it.
4. Motion work: `tools/shots motion <scene>` gives `out/motion/<scene>.mp4` (60fps) and `out/motion/<scene>-strip.png`.
5. `tools/vm down` at the end.

On the CI runner this repository gets (private: 2 CPUs, 7 GiB, KVM) the image fetch takes 45 s and `tools/vm up` 44 s to a settled desktop. Its 3.9 GB `/dev/shm` cannot hold the 4.2 GB image (growing it fails with "Disk quota exceeded"), so `scenes.yml` fetches into `/dev/shm` like upstream when it fits and into the runner's temp disk otherwise.

CI (`scenes.yml`) runs the same scenes on every PR that touches `shell/`, `theme/`, `fx/`, `apps/`, `bin/`, `tools/` or `tests/scenes/` and posts the contact sheet; it is the check, not the iteration loop. A machine without KVM still reaches the desktop in under 3 minutes with TCG, which is under the 5-minute rule, so it uses the same local loop, only slower; the CI-artifact loop (`gh run download`) is the fallback only for a machine that cannot run QEMU at all.

## Consequences and harness facts
- `tools/vm sync` copies the working tree to `~/omarchy-2077` in the guest and runs `bin/omarchy-2077 install --dev` when it exists. Until the installer lands it copies each `shell/plugins/<id>/` to `~/.config/omarchy/plugins/<id>/` as a real directory with `shell/kit/` copied in as `kit/` (ADR-001); nothing is enabled.
- Resolution and scale are set in the guest after boot: `hyprctl eval "hl.monitor({...})"` plus the same rule appended to the disposable guest's `~/.config/hypr/monitors.lua`. Without the file line, a config reload during startup put the monitor back to its preferred 1024x768.
- Screenshots are `grim` in the session, streamed back over SSH. Keys are QMP `sendkey` (global Hyprland bindings need it; `wtype` only types into focused controls).
- Recording: Omarchy's default recorder, gpu-screen-recorder, exits with "using llvmpipe (software rendering)" in the VM. `tools/vm rec` uses wf-recorder instead, which `omarchy-capture-screenrecording` already supports as its fallback backend. Its binary (Arch `wf-recorder-0.6.0-2`, sha256 pinned in `tools/vm`) is copied into the guest's `/tmp` and never installed, and nothing of it ships with the mod. It runs with `-D` (no damage tracking) and `-r 60`; with damage tracking the clip stopped at the last change on screen and the stop signal waited for a new frame.
- `tools/vm up` waits for the wallpaper: it fades in about 3 s after the shell answers, and a scene captured earlier is black.
- The guest user `omarchy` has no passwordless sudo; the harness needs none.
- The VM renders with llvmpipe: shader output is correct, frame rates are not meaningful (TESTING.md, L4 only).
- The forbidden-string scan covers shipped paths only; `reference/`, `docs/`, `tasks/`, `design/`, agent and CI instructions, `README.md` and `AGENTS.md` are exempt. The planned theme and icon-set directory name `night-city` (ARCHITECTURE.md) is an in-world place name and will fail the scan once a shipped path uses it. T03 therefore ships both as `omarchy-2077` and the other documents now use that name.
