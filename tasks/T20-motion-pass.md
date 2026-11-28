# T20 Motion pass

**Priority** P1 · **Wave** 3 · **Depends on** Gate B, T14 · **Owns** `shell/kit/motion/`, `reference/motion/`, motion values in `design/tokens.json`

## Outcome
Transitions match the game's, measured from the reference video rather than guessed (DESIGN.md §6).

## Read first
DESIGN.md §6, upstream `agents/skills/motion.md` and the frame-by-frame method in `agents/skills/visual-verification.md`. Download the reference video (see `reference/README.md`).

## Build
1. **Done 2026-11-26 (owner's side):** `reference/motion/index.md`. Index the video: `reference/motion/index.md` listing timestamp ranges for menu open, menu item hover, submenu change, settings tab change, toggle flip, selector change, slider drag, dialog open/close, hub tab change, toast in/out, title to menu. Use a coarse contact sheet first (`ffmpeg … fps=2,scale=320:-1,tile=8x8`).
2. **Done 2026-11-26 (owner's side):** 17 strips in `reference/motion/strips/`, measured vocabulary and proposed token values at the end of the index. For each transition, cut a full-rate frame strip (cropped to the element) into `reference/motion/strips/<name>.jpg` (small JPEGs; do not commit video clips) and write what happens frame by frame: frame count at the source frame rate, offsets in px, colour splits, what appears first.
3. **Built 2026-11-28, NOT yet verified on video** (branch `kit-motion`): tokens in `design/tokens.json` `motion` (the index's table, plus `frameMs`, `maxMs`, dialog delays, underline move distances; `glitchIn.ms` 220 to 133); the eight components in `shell/kit/` (flat, beside the other kit files, not `shell/kit/motion/`: plugins import the kit as one directory); wired into `NcMenuItem`/`NcListRow` (fill flash), `NcTabStrip` (underline slide on hub strips), `NcCard` (`unfold`), and bracket moves on the gallery's menu and hub pages; gallery page Motion and scene `gallery-motion`. First CI recording (2026-11-28) showed nothing moving: the VM renders on the CPU, so Omarchy turns Hyprland animations off and `Style.duration()` returns 0; the `gallery-motion` scene now turns them on for the recording and restores them. A recording with motion is still to come. Not built: the first-hover right-to-left wipe (2c, 517 ms, over the cap), page fade on hub tabs, toast card build, submenu ghost. Still to check on the recording: the bright fill and tint strengths (`fill.brightAlpha`, `fill.tintAlpha`, set by eye), the one-frame flashes landing on exactly one frame. Implement shared motion components in the kit, matching what the reference actually does (see the index): `NcBracketMove` (selection), `NcFillFlash`, `NcUnfold` (dialog), `NcPreviewFlash`, `NcBlockReveal` (text), `NcUnderlineSlide` (hub tabs), `NcSliceGlitch` (logo/wordmark only), `NcBlink` (toast label and title, index section 10a). Each parameterised from tokens and going through `Style.duration()`. Value changes need no component: they are instant.
4. Apply them across bar, menu, hub, toasts, OSD, dialogs, title; record ours with `tools/shots motion`, tile the same way, and put reference strip above ours.
5. Idle life: scanline drift, occasional microtext digit change, one random single-frame glitch every 8 to 20s on one element; all off with animations off, on battery, or when a fullscreen window is focused.

## Done when
- [ ] For each of the 11 transitions: reference strip over our strip, same number of frames ±1 at 60fps, same order of events. Two rows have no usable reference: "title to menu" is a hard cut in the video, and slider drag is stepped (the knob jumps one step per input, no drag); judge those two against the DESIGN.md §6 rules instead.
- [ ] No transition over 300ms except the title/intro and the toast build (decorative, never blocks input; index decision b); no ease-in, no bounce; animations-off path is instant everywhere.
- [ ] Upstream's open-time budgets still hold (menu 150ms warm, panels 150ms reopen, in VM-scaled terms).
