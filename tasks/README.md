# Tasks

Each file is one work order sized for one agent session (a few hours of focused work). A task is **done** when every box under "Done when" is ticked in its PR and the PR is merged. Status lives in the table below; the coordinator updates it in the same PR that completes a task.

Read `AGENTS.md` first, then the task, then only the documents the task lists under "Read first".

## Order and parallelism

```
Wave 1 (serial)      T00 -> T01 -> T02 -> T03 -> T04 -> [Gate A]
Wave 2 (parallel)    T05  T06  T07 -> T08 -> T09   T10  T11  T12      -> [Gate B]
Wave 3 (parallel)    T13  T14  T15  T16  T17  T18  T19  T20
Wave 4 (serial)      T21 -> T22 -> T23 -> [Gate C] -> v1.0
```

- T02 and T03 may run in parallel with each other once T01 is merged.
- Inside a wave, tasks own disjoint directories (see "Owns"), so they can run at the same time without conflicts. A task never edits files outside "Owns" except `tasks/README.md` (its own status row), `tests/scenes/` (its own scenes) and `docs/decisions/` (new ADRs). Needed changes to the kit or tokens go in a separate small PR titled `kit:` or `tokens:` that is merged first.
- Do not start Wave 2 before Gate A is recorded as passed in this file. Do not start a P2 task while a P0 task in the same wave is unfinished.

## Status

| ID | Task | Pri | Wave | Suggested Devin mode | Status |
|---|---|---|---|---|---|
| T00 | Upstream audit and decisions | P0 | 1 | Normal | done |
| T01 | Test harness and CI | P0 | 1 | Normal | done |
| T02 | Fonts, wordmarks, title art | P0 | 1 | Normal | done |
| T03 | Tokens generator, theme base, installer skeleton | P0 | 1 | Fusion | done |
| T04 | UI kit and gallery | P0 | 1 | Normal (Ultra only for a retry after a failed Gate A) | done: slices a (#23), b (#47) and c (#48) merged |
| — | **Gate A: kit review** | | | human | passed 2026-11-24 with a required fix list ([review 1](../docs/gates/gate-a-review-1.md)): its items 1 to 4 merged in #55; the owner's additions #51 (curved-screen geometry) and #50 (3D object icons) merged in #62 and #66 |
| T05 | Top bar | P0 | 2 | Normal | done (#72): bar built and installed; scenes bar, bar-plain, bar-click, bar-survive, bar-multi green. Follow-ups in #73 (crowded strip off-centre, multi-monitor scale with #41, uninstall unverified, glyphs) |
| T06 | Menu and launcher | P0 | 2 | Normal | done (#74): nc77.menu clone of omarchy.menu with the main-menu view, and the launcher grid; scenes menu-root, menu-sub, menu-filter, menu-mouse, menu-extension, launcher green. Follow-ups in #83 (glass, scrollbar, wordmark size, launcher slots) |
| T07 | Settings hub: frame, SOUND, GRAPHICS | P0 | 2 | Normal | done (#71): frame, SOUND and GRAPHICS; scenes hub-sound and hub-graphics green with their state checks. Follow-ups in #75 |
| T08 | Settings hub: NETWORK, DISPLAY, POWER, INTERFACE, KEY BINDINGS | P0 | 2 | Fusion | done (#77, #79): all five tabs. Follow-ups in #80 (POWER, INTERFACE, KEY BINDINGS) and #88 (NETWORK, DISPLAY; Wi-Fi and Bluetooth rows are only shown through the preview hook, the test VM has neither) |
| T09 | Hub JOURNAL: notification history | P1 | 2 | Fusion | done (#93): JOURNAL tab on the hub, notification history kept by `nc77.toasts`, dismiss and clear. Follow-ups in #101 |
| T10 | Notification toasts | P0 | 2 | Normal | done (#87): `nc77.toasts`, five templates (info, message, success, critical, progress) and the stack; six toast scenes green. Follow-ups in #96 (card backing, banner text, emblems; motion not exercised) |
| T11 | OSD, session menu, confirm dialog | P0 | 2 | Fusion | done (#76, #86): `NcConfirm`, `nc77.osd`, and the session menu `nc77.power` on the kit's `NcMenuColumn` (Super+Escape, the power key, a System submenu row; scenes power-menu, power-confirm; commands checked through a test hook, never run in CI). Follow-ups in #78 and #123 |
| T12 | Title splash, lock, boot logo | P0/P1 | 2 | Normal | done (#90, #106): `nc77.title` splash and boot strip, shown once per login through the post-boot hook, `omarchy-2077 title on|off`, a Title Screen row on GRAPHICS; lock and boot by theme tokens only (ADR-009). Follow-ups in #104 (lock-failed scene, art haze, parallax, large PNGs) |
| — | **Gate B: scenes review** | | | human | pending |
| T13 | Desktop HUD widgets and window ornaments | P2 | 3 | Normal | partial: slice 1 done (#97): `nc77.hud` minimap, tracker, tickers, identity mark; scenes hud-empty, hud-with-windows. Window ornaments and later slices in #112 |
| T14 | Screen FX and shaders | P1 | 3 | Normal | in review: draft #98, branch `t14-screen-fx` (screen shaders, `omarchy-2077 fx`, scenes fx-off/subtle/full); bloom.frag, live power-saver drop and capture exclusion left |
| T15 | App themes (terminal, GTK, Qt, editors, tools) | P0/P1 | 3 | Fusion (Lite for the bulk config files) | a done (terminal); b, c todo |
| T16 | Wallpapers, intro video, loop, branding text | P1 | 3 | Normal | done (#44): three wallpapers, neon-bars intro and loop, branding text |
| T17 | Icon set | P1 | 3 | Fusion | partial: app icons merged (#27); UI glyphs in `shell/kit/icons/` to come after the kit |
| T18 | Cursor theme | P1 | 3 | Fusion | in review: #30, fix list in #31 |
| T19 | Sound pack and SFX service | P1 | 3 | Fusion | partial: pack, service and CLI merged (#29); kit and surface wiring to follow |
| T20 | Motion pass | P1 | 3 | Normal | partial: measured index (#64), timing tokens and kit motion parts (#69) merged; frame timing not verified (the test VM delivers about 2 distinct frames a second), surfaces adopt the parts as they are built |
| T21 | Installer, doctor, safe mode, hooks | P0 | 4 | Fusion | done (#94): doctor, safe mode, hooks, preflight, `update`, `install.sh`; `install` workflow with 117 checks (uninstall leaves the home byte-identical, kill at every step converges). Follow-ups in #103 (real machine, trace of writes) |
| T22 | Upstream watch | P0 | 4 | Fusion | done (#91): `tools/upstream-watch` and a daily report-only workflow that keeps one `Upstream drift` issue; no VM and no pin-bump PR on schedule by design. Opening and closing the issue is verified only after the first run on main |
| T23 | Polish, docs, public export, release | P0 | 4 | Normal | partial: documented install, desktop tests, and uninstall. Install and doctor pass on a 2019 Intel MacBook Pro with Omarchy 4.6.0-1. Remaining hardware checks and Gate C pending |
| — | **Gate C: real machine** | | | human | pending |

Modes are suggestions based on Cognition's own guidance (Fusion for most work, Lite for high-volume simple work, Ultra for the hardest tasks). Visual tasks get a frontier-led mode because judging a screenshot against a reference is the part cheaper models are worst at.

## If the budget runs short

Finish in this order and stop cleanly: all P0 rows, then T14, T19, T16, T18, T17, T20, then P2. A coherent P0-only build (theme, bar, menu, hub, toasts, OSD, session menu, lock, terminal, installer) is a complete product; half of everything is not.
