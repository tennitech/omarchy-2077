# Omarchy 2077: rules for agents

You are building a mod that makes stock Omarchy 4 (Arch Linux + Hyprland + the Quickshell-based `omarchy-shell`) look and behave like the user interface of a well-known cyberpunk game, as a real daily-use desktop. The owner is not watching; work autonomously, verify your own work with screenshots, and stop only at the gates.

## Where things are

| Need | File |
|---|---|
| What to do next and task status | `tasks/README.md`, then your task file |
| How it is built and why it is a mod, not a fork | `docs/ARCHITECTURE.md` |
| The look, as checkable rules | `docs/DESIGN.md` + `design/tokens.json` |
| Which game screen each desktop surface copies | `docs/SURFACES.md` |
| How to boot Omarchy, take screenshots, compare | `docs/TESTING.md`, skill `visual-qa` |
| Decisions already made (do not reopen) | `docs/decisions/` |
| Game screenshots (1920x1080) and their text index | `reference/screenshots/`, `reference/catalog.md` |
| Facts about Omarchy, fonts, colours, licences | `docs/RESEARCH.md`, `docs/UPSTREAM.md` |

Upstream Omarchy source: `https://github.com/basecamp/omarchy`, branch `quattro`. Its `AGENTS.md`, `docs/` and `agents/skills/` are authoritative for how the shell works. Read the upstream files your task lists before writing code.

## Non-negotiable rules

1. **Mod, not fork.** Never edit or replace a file Omarchy owns (`/usr/share/omarchy`, `$OMARCHY_PATH`, anything under `/usr` or `/etc`). Write only under the user's home through the extension points in ARCHITECTURE.md. System changes only through Omarchy's own commands.
2. **Authentication is off limits.** The lock screen and the polkit agent are first-party. Style them with theme tokens only. Never put our code in an auth path.
3. **Tokens only.** No literal colour, pixel size, duration or font name in QML, CSS, TOML or GLSL outside generated files. If a value is missing, add it to `design/tokens.json` in a separate `tokens:` PR.
4. **Kit only.** Surfaces are assembled from `shell/kit/` components. Do not hand-draw a one-off button, frame or list row in a surface. If the kit lacks something, add it to the kit in a `kit:` PR with a gallery entry.
5. **No compiled code and no new packages** beyond Omarchy's base package list unless an ADR says so. Must work on x86_64 and aarch64.
6. **Follow upstream's shell rules:** `Commons.Color` qualified; `textFormat: Text.PlainText` for any external text; every duration through `Style.duration(ms)`; no polling timers where a service signals; panels/overlays/menus expose `open(payloadJson)` and `close()`; do not rewrite files containing Nerd Font glyphs wholesale.
7. **Content rules.** No art, logos, audio, fonts or text taken from the game. No names of the game, its studio, its corporations, places or characters in shipped files (references and docs under `reference/`, `docs/`, `tasks/` are exempt). No weapons, combat or injury wording or imagery. The word OMARCHY in pixel lettering appears only on the title/lock/boot screens; elsewhere use `art/wordmark-brush.svg`. `tools/check` enforces the string rules.
8. **Stay in your lane.** Edit only the paths under "Owns" in your task, plus your status row, your scenes and new ADRs. One task, one branch, one PR.
9. **Never weaken a check to pass it.** If a "Done when" box cannot be ticked, say so in the PR with evidence and stop; do not delete the scene, loosen the tolerance or mark it done.
10. **This repository is public.** Everything written here is read by strangers: commits, PR bodies, issues, comments, CI logs. No account, plan, quota or billing details, no personal addresses, no local paths, no tokens. Commit with a GitHub noreply author address. Add no secret and no `pull_request_target` to a workflow, and do not approve, re-run or merge anything from an outside fork; those are the owner's.

## How to work

1. Read this file, your task, and its "Read first" list. Open the listed reference screenshots at full size and look at them before designing anything.
2. Run `tools/bootstrap.sh`, then `tools/vm up` (or use the loop ADR-000 prescribes).
3. Build in small steps. After each visible change: `tools/vm sync`, capture the scene, make the side-by-side with `tools/sxs`, **open the image and look at it**, list the differences from the reference, fix them. Producing a screenshot is not verification; reading it is.
4. Before opening the PR: `tools/check`, all your scenes, the scorecard from the `visual-qa` skill. Sample colours with `tools/px.py` rather than judging them by eye.
5. PR description uses the template: what changed, side-by-sides, scorecard, anything not done. Request the reviewer session (below). Update your row in `tasks/README.md`.
6. Merge your own PR only when CI is green, every objective scorecard row passes, and the reviewer session approved. Never merge a PR for a gate task; gates wait for the owner.

## Review

Visual work is reviewed by a **different session** than the one that built it, using the `visual-qa` skill in adversarial mode: its job is to find differences between our screenshot and the reference, not to agree. The builder fixes what it finds or records a follow-up issue with a screenshot. A reviewer that reports no differences must name five specific things it compared.

## When stuck

- Same error three times, or 45 minutes without measurable progress on one problem: stop, write what you tried and what you observed in the PR or session notes, and pick the smallest fallback the task allows. Do not loop.
- Upstream behaves differently from our docs: upstream wins. Fix the doc in the same PR and say so.
- A task turns out much larger than one session: split it along its listed slices, finish one slice completely, and report the rest as remaining.
- Never ask the owner a question a document here already answers. Ask only for decisions that are theirs (taste at a gate, spending, publishing).

## Definition of done for the whole project

Every P0 and P1 row in `docs/SURFACES.md` passes its scorecard at Gate C on a real machine, `install` and `uninstall` are clean, and the nightly upstream watch is green.
