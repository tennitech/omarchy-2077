# Plan

## Goal

Stock Omarchy 4, restyled so thoroughly that every screen a person touches in a normal day looks, moves and sounds like the interface of the cyberpunk game the references come from: its menus, its HUD bar, its settings screens, its notifications, its dialogs, its typography, its scanlines and curvature. It stays a normal, fast, general-purpose computer. Game-only concepts (weapons, combat, the world map, character stats) are not ported; `docs/SURFACES.md` records what each desktop surface borrows instead.

Branding: the 8-bit pixel OMARCHY lettering appears on the title, lock and boot screens only. Wherever the game would show its own logo, we show a brush-style yellow wordmark that reads OMARCHY. Everything else uses the game's type system.

## Approach in one paragraph

A mod, not a fork (see `ARCHITECTURE.md`). One file of design tokens (`design/tokens.json`) generates every colour, size, duration and font reference. One QML kit (`shell/kit/`) implements the game's controls once. Every surface is a small Omarchy shell plugin assembled from the kit. Every surface is verified by booting the real Omarchy image in a VM, driving it into a scripted state, and comparing a screenshot with the reference, first by measurement and then by a separate reviewing agent. Three gates put a stricter reviewer in front of the points where a mistake would multiply.

## Why this shape survives a weaker model

The risk with cheaper agents is not that they cannot write QML; it is that they approve their own approximate work. The plan removes judgement from as many places as possible:

1. **Decisions are already made.** Colours, sizes, fonts, geometry, which game screen each surface copies, which Omarchy extension point it uses: all in the repo. An agent that invents a value has broken a rule that CI checks (`tools/check` token lint).
2. **One place to be right.** Surfaces may only use kit components. If the toggle is right in the kit, it is right in the hub, the OSD and the power menu. Gate A reviews the kit before anything is built on it.
3. **Objective checks first.** Scorecards sample pixels at named points and compare against tokens, measure sizes, and check which font actually loaded. These pass or fail without opinion.
4. **The judge is not the author.** Judged rows are filled by a reviewer session told to find differences.
5. **Small, disjoint tasks.** Each task owns its own directories, fits one session, and has a "Done when" list. Nothing needs rework because a neighbour changed.
6. **Evidence in every PR.** Side-by-side images with the reference are committed, so a human or a stronger model can audit any step later in seconds.

## Phases

| Wave | Tasks | Result | Gate |
|---|---|---|---|
| 1 Foundations (serial) | T00 audit, T01 harness, T02 fonts and art, T03 tokens/theme/installer, T04 kit | `omarchy-2077 install` gives the right colours, fonts, borders and stock surfaces in our palette; the gallery shows every control | **A:** gallery vs references |
| 2 Shell surfaces (parallel) | T05 bar, T06 menu, T07 to T09 hub, T10 toasts, T11 OSD and session menu, T12 title/lock/boot | The desktop is recognisably the game: bar, menu, settings, notifications, power, lock | **B:** all scenes vs references |
| 3 Depth (parallel) | T13 HUD, T14 FX, T15 apps, T16 wallpapers and intro, T17 icons, T18 cursor, T19 sound, T20 motion | Apps, art, effects, sound and animation match | none (reviewers only) |
| 4 Ship (serial) | T21 installer/doctor/safe mode, T22 upstream watch, T23 polish and release | One-command install and uninstall, survives `omarchy update`, nightly drift detection | **C:** on the Mac in Try Omarchy |

Order, parallelism, status and suggested agent modes are in `tasks/README.md`.

## Gates

| Gate | Reviewer | Evidence | Pass means |
|---|---|---|---|
| A | Owner with Claude (10 to 20 minutes) | `out/gate-a.zip`: gallery sheets and side-by-sides of each control | Controls are indistinguishable from the reference at 100% zoom apart from content |
| B | Owner with Claude | `out/gate-b.zip`: every scene side-by-side | Someone who knows the game would take each screen for a real one |
| C | Owner, on the Mac | Install in Try Omarchy, use for an hour, `omarchy update`, uninstall | Nothing broken, nothing slow, nothing off-style in daily use |

How to run a gate review cheaply is in `devin/gate-review.md`.

## Priorities

P0 is the product: theme, bar, menu, hub, toasts, OSD, session menu, lock, terminal, installer, upstream watch. P1 is what makes it complete: title splash, boot logo, wallpapers and intro, icons, cursor, sound, FX, motion, GTK/Qt/editors. P2 is stretch: desktop HUD widgets, window ornaments, browser new-tab page, custom Plymouth/SDDM. If the budget runs out, stop at a clean priority boundary (order in `tasks/README.md`).

## Known risks and what the plan does about them

| Risk | Handling |
|---|---|
| Devin machines may not have usable KVM | T01 measures it first and falls back to GitHub Actions runners for screenshots (ADR-000) |
| Sharing the kit between plugins by symlink may not survive the plugin loader | Settled by ADR-001: symlinks are rejected, so the kit is copied into each plugin |
| Lock screen and polkit cannot be replaced by plugins | Styled through tokens and art only; the cosmetic title splash runs after login |
| Full-screen CRT distortion offsets the pointer | Curvature is drawn in geometry by default; the screen shader is opt-in (`full`) |
| Try Omarchy on the Mac has no Vulkan and runs the `edge` channel | Shaders are GLSL ES 3.0 and cheap; CI runs against `edge` too; frame rate is checked at Gate C |
| Upstream changes a contract we rely on | Nightly watch diffs the watched files and runs the scenes; safe mode on the user's machine |
| Game fonts: one face (Blender) is commercial | Not shipped; Chakra Petch stands in. Rajdhani and Orbitron are OFL and are what the game's own UI uses |
| Game sounds and art cannot be redistributed | Original synthesised pack and original art ship; a local import command lets an owner use their own files |
| Agent quota runs out mid-project | Front-loaded P0 order, per-task modes, usage log in `docs/BUDGET.md`, clean stopping points |

## After v1

Windows guide (Omarchy in a VM), browser new-tab page, custom Plymouth and SDDM themes, more icon coverage, public release if the fan-content rules and Omarchy's trademark guidance allow (`tools/export-public` strips `reference/`).
