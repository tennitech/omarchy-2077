# Motion index: reference walkthrough video

Source: `reference/video/ui-walkthrough-1080p.mp4` (see `reference/README.md`), 1920x1080, 60 fps constant frame rate. Frame number = round(t × 60). At 60 fps one frame is 16.7 ms; every millisecond figure below is frames × 16.7.

Written for T20 steps 1 and 2. The frame strips in `strips/` are the evidence; the last two sections turn the measurements into rules and proposed token values.

## Conventions

- **First changed**: the first frame that differs from the frame before it, read off a 60 fps strip.
- **Settled**: the first frame after which the element no longer changes.
- **t_start / t_end**: first changed / settled divided by 60, to 0.1 s. Frame numbers are the authority.
- **Region**: x,y,w,h in the 1920x1080 frame of the element that changes.
- **Cleanliness**: whether anything else on screen moves at the same time.
- Frame accuracy: seeking with `-ss` before `-i` lands on the exact frame (checked against `select=eq(n,…)` and against the hard cut at frame 183).
- Tools (kept out of git, in `out/motion/work/`): `d.py t0 dur [crop] [thr]` prints the per-frame mean absolute luma difference from the previous frame, with absolute frame numbers; `strip.sh first n cols out.jpg [crop] [w]` tiles every frame from `first`.

**Caveat: encoder keyframes.** The file has an I-frame every 5.5 s (0, 5.5, 11.0, 16.5, 22.0, 27.5, 33.0 …) plus extra ones at cuts. On otherwise static screens each one produces a one-frame difference blip of about 1 to 2. These are **not** UI motion: ignore any "idle motion" that lands on a multiple of 5.5 s.

## Frame strips

Each strip tiles every frame, left to right then top to bottom, starting 2 frames before the first change and ending 2 frames after it settles, so the first cell is the before state and the last cell the settled state. There are no frame labels (the local ffmpeg has no `drawtext`): cell *k* (counting from 0) is frame `first + k`. Regenerate with `strip.sh first n cols out.jpg crop width`.

| Strip | Section | Frames (first to last) | n | Cols | Crop w:h:x:y | Cell width |
|---|---|---|---|---|---|---|
| `menu-open.jpg` | 1b | 44571 to 44598 | 28 | 8 | 760:800:0:100 | 300 |
| `logo-glitch.jpg` | 1b | 44571 to 44586 | 16 | 8 | 580:170:30:140 | 400 |
| `hover.jpg` | 2a | 602 to 637 | 36 | 6 | 440:140:170:440 | 360 |
| `hover-first.jpg` | 2c | 318 to 359 | 42 | 6 | 440:110:170:525 | 360 |
| `row-press.jpg` | 2d | 943 to 954 | 12 | 6 | 470:70:920:600 | 360 |
| `submenu-enter.jpg` | 3a | 7713 to 7741 | 29 | 6 | 1300:800:30:230 | 360 |
| `submenu-back.jpg` | 3b | 10424 to 10457 | 34 | 6 | full frame | 340 |
| `tab-change.jpg` | 4a | 1242 to 1247 | 6 | 6 | 1120:840:400:25 | 400 |
| `toggle.jpg` | 5a | 1732 to 1763 | 32 | 6 | 920:55:480:735 | 400 |
| `selector.jpg` | 6a | 2219 to 2224 | 6 | 6 | 460:60:924:222 | 360 |
| `slider.jpg` | 7a | 1118 to 1141 | 24 | 6 | 460:56:924:316 | 360 |
| `dialog-open.jpg` | 8a open | 10772 to 10808 | 37 | 6 | 820:380:580:250 | 360 |
| `dialog-close.jpg` | 8a close | 10956 to 10979 | 24 | 6 | 820:380:580:250 | 360 |
| `dialog-open-dim.jpg` | 8c open | 30858 to 30908 | 51 | 6 | 880:300:560:270 | 360 |
| `hub-tab.jpg` | 9a | 13074 to 13092 | 19 | 6 | 640:300:648:26 | 400 |
| `toast-in.jpg` | 10a in | 25940 to 26022 | 83 | 8 | 460:200:0:440 | 300 |
| `toast-out.jpg` | 10a out | 26198 to 26217 | 20 | 8 | 460:200:0:440 | 300 |

Ranges that differ from the table rows below: `row-press` ends at 954 because the fill is still changing at 952; `dialog-close` starts at 10956 because the backdrop starts brightening at 10958, four frames before the dialog fades; `toast-out` starts at 26198 because the text has started dimming by 26200.

---

## 1. Menu open

| # | t_start | t_end | first changed | settled | region | what happens | cleanliness |
|---|---|---|---|---|---|---|---|
| 1a | 3.1 | 3.6 | 183 | 215 | 0,0,760,860 (logo, left red column, item list) | Hard cut from the title art to a dark frame with the 6 main-menu items already in place (183); logo and translucent red column at 184; background scene at 185; small residual steps at 203 and 214 to 215. A cut plus 2 frames of layering, not a tween. | Clean (nothing else moves), but this is the video's edit cut, so the "open" is 2 to 3 frames. |
| 1b | 742.9 | 743.3 | 44573 | 44596 | 0,100,760,800 (logo, red column, pause items) | Cut from gameplay to the pause menu at 44573 (red column, no logo yet). The logo arrives **slice-glitched** (horizontal bands offset sideways, colour fringing) 44574 to 44581 and is whole from 44582. The 7 pause items fade from 0 to full over 44589 to 44592, 16 frames after the cut. Small residual to 44596. The large difference at 44601 to 44602 is the first item's highlight appearing, not part of the open. | Good: the background is a static dimmed world. Best example of the logo glitch. Strips: `menu-open.jpg`, `logo-glitch.jpg`. |
| 1c | 124.8 | 125.4 | 7486 | 7522 | full screen; panels at 30,230,1860,780 | Hub (inventory page) opens: cut to black background and character model (7486), red gradient background at 7488, then the left and right equipment panels build in as ghosted, flickering boxes 7494 to 7510 and settle around 7522. | Medium: the character model idles throughout; differences up to 7541 are the model, not UI. |

## 2. Menu item hover and selection move

Main-menu hover has three stages: (i) the 4 cyan corner brackets travel from the old item to the new one (5 frames); (ii) on the next frame the new row gets the yellow outline and yellow text and the old row reverts to red; (iii) 8 frames later a cyan **fill flash** fills the row and drains away.

| # | t_start | t_end | first changed | settled | region | what happens | cleanliness |
|---|---|---|---|---|---|---|---|
| 2a | 10.1 | 10.6 | 604 | 635 | 170,450,440,110 (NEW GAME and LOAD GAME rows) | NEW GAME to LOAD GAME. Brackets start stretching down at 604 and reach LOAD GAME at 608; outline and text swap at 609. Fill flash: 617 a thin band at the top of the row, 618 most of the row, 619 to 622 full bright fill, 623 to 624 the bright fill gives way to a dim cyan tint from the top down, tint held 624 to 632, tint clears 633 to 634 (lowest band last). Static from 635. | **Cleanest.** Only the menu column changes. Strip: `hover.jpg`. |
| 2b | 9.3 | 9.8 | 555 | 585 | 170,400,440,110 (CONTINUE and NEW GAME rows) | CONTINUE to NEW GAME. Brackets move 555 to 559; swap at 560; fill flash 568 to 575, faint bands to 583. | Not fully clean: the save-preview card on the right (x≈620 to 1060) disappears at 560 and the background changes. Use 2a for the row itself. |
| 2c | 5.3 | 6.0 | 320 | 357 | 170,565,440,70 (SETTINGS row) | First hover (no previous selection): brackets appear small at the right end of the row and open out to full size 320 to 323; outline and yellow text at 324; from 326 a bright cyan block (about a quarter of the row wide) runs **right to left**, leaving a dim tint behind it that then retracts towards the left; last sliver gone at 357 (31 frames from 326). | Clean. A different kind (appears from nothing; right-to-left wipe). Later differences 371 to 407 are a second move. Strip: `hover-first.jpg`. |
| 2d | 15.7 | 15.9 | 945 | 951 | 924,700,460,60 as drafted; the row is actually at 920,600,470,70 (settings: Radioport Volume slider) | Settings-list variant. The selection arrives on the row 934 to 937 (row turns from red to cyan, brackets close in). 8 frames later, at 945, a full-row cyan fill; it fades to the normal selected tint by 951, last change 952. The value (65) does not change. | Clean; settings page static. Strip: `row-press.jpg`. |

## 3. Submenu change (enter and back)

Main menu to settings and settings to main menu are **hard cuts in the video edit** (frames 686 and 5388, both on encoder keyframes); no animation is visible. The usable examples are inside the hub.

| # | t_start | t_end | first changed | settled | region | what happens | cleanliness |
|---|---|---|---|---|---|---|---|
| 3a enter | 128.6 | 129.0 | 7715 | 7739 | 30,230,1300,800 (inventory panels to weapon list) | Inventory overview to weapon list. The strip shows: weapon column and tooltip jump left and show a **ghost/echo copy** 7717 to 7719; tooltip and weapon column gone at 7720; the lower-left panels (cyberware, quick access) slide and fade out 7720 to 7723; the 2-column weapon grid builds in with a stagger 7724 to 7739. | Medium: the character model turns 7710 to 7713 and fades out; mouse cursor present. Strip: `submenu-enter.jpg`. |
| 3b back | 173.8 | 174.2 | 10426 | 10455 | full screen | Weapon list to overview: grid drops out at 10426 (empty background), character model returns 10429 to 10431, left and right panels build in as faint outlines from about 10435, settle around 10450, tail to 10455. | Medium: the character model pops and turns; otherwise clean. Strip: `submenu-back.jpg`. |

## 4. Settings tab change (top tab strip)

Every settings tab change is **instant**: label colours swap (old to red, new to cyan) and the whole content panel is replaced on the same frame. No slide, no fade, no underline travel.

| # | t_start | t_end | first changed | settled | region | what happens | cleanliness |
|---|---|---|---|---|---|---|---|
| 4a | 20.7 | 20.8 | 1244 | 1245 | 400,25,1120,45 (tabs); panel 470,160,990,700 | SOUND to CONTROLS. One-frame swap at 1244. The residual at 1245 is the new page's selection settling on its first row (row label turns cyan, brackets shrink to their resting place). | Clean. Strip: `tab-change.jpg`. |
| 4b | 40.5 | 40.5 | 2431 | 2432 | same | GAMEPLAY to GRAPHICS. One-frame swap. Small differences in the tab strip at 2416 to 2425 are not visible in the strip (probably the LB/RB glyph glow). | Clean. |
| 4c | 80.8 | 80.8 | 4847 | 4848 | same | A later tab pair (not identified by name), single-frame swap, nothing else moving. | Clean (difference only). |

Other tab-change frames found by difference only: 1858, 3819, 4140, 4528, 4703. Several have hover or flash activity around them and are less clean.

## 5. Toggle flip (ON/OFF)

| # | t_start | t_end | first changed | settled | region | what happens | cleanliness |
|---|---|---|---|---|---|---|---|
| 5a | 28.9 | 29.4 | 1734 | 1761 | 1240,738,140,44 (switch); row 480,735,920,55 | "Invert horizontal axis" OFF to ON. Selection arrives 1734 to 1736 (brackets close in, label turns cyan, OFF knob brightens). 8 frames later a full-row cyan fill at 1744; bright to about 1751, then a dim tint to 1758. The value flips on **one frame, 1759**: knob jumps right, red to cyan, label OFF to ON; the tint is gone on the same frame. Settled 1761. | Clean. The knob does not slide; it jumps. Strip: `toggle.jpg`. |
| 5b | 30.4 | 30.4 | 1822 | 1823 | same | Same toggle ON to OFF with the row already selected: instant one-frame swap at 1822, **no flash**. | Clean (difference only). |

## 6. Selector change (◁ value ▷)

| # | t_start | t_end | first changed | settled | region | what happens | cleanliness |
|---|---|---|---|---|---|---|---|
| 6a | 37.0 | 37.0 | 2221 | 2222 | 924,222,460,60 (HDD Mode) | Auto to Off. The value text swaps on one frame; the small index underline next to the text jumps to a new x position (its position encodes the option index). | Clean. Strip: `selector.jpg`. |
| 6b | 37.6 | 37.6 | 2253 | 2254 | same | Off to On, same one-frame swap. | Clean. |
| 6c | 38.1 | 38.1 | 2288 | 2289 | same | On to Auto (wrap-around), one-frame swap; the brackets pulse slightly at 2302 to 2310 afterwards. | Clean. |

## 7. Slider drag

No continuous drag occurs anywhere in the video: sliders are stepped with arrows or clicks and the knob **jumps** one step per input.

| # | t_start | t_end | first changed | settled | region | what happens | cleanliness |
|---|---|---|---|---|---|---|---|
| 7a | 18.7 | 19.0 | 1120 | 1139 | 924,316,460,56 (Master Volume) | The row gains its hover state 1106 to 1112 (red to cyan). 8 frames later a full-row cyan fill at 1120, bright to 1127, dim tint to 1137. Value 50 to 55 with the knob jump on frame 1138. | Clean. Strip: `slider.jpg`. |
| 7b | 50.1 | 50.2 | 3008 | 3010 | 920,395,560,70 (sharpness slider, graphics) | 0.65 to 0.70: knob and value jump on one frame, 3008; a "modified" asterisk appears to the right at 3009. A hover bar fading at 2998 to 3000 precedes it. | Clean (difference only). |

## 8. Dialog open and close (confirmation popup)

Common pattern: the page behind dims, a vertical left accent bar appears first, the box **unfolds horizontally from the left**, text fades in, the button row fades in last. Close is a short fade. Two dialogs show a **one-frame preview flash** of the finished dialog before the build starts.

| # | t_start | t_end | first changed | settled | region | what happens | cleanliness |
|---|---|---|---|---|---|---|---|
| 8a open | 179.6 | 180.1 | 10774 | 10806 | 620,260,760,360 (quantity dialog; the box starts about x=600) | One-frame flash of the finished dialog over an already dimmed page at 10774, gone at 10775. The page behind then dims from full brightness to about two thirds (mean luma 27 to 18) over 10775 to 10787, with nothing else drawn until 10781. Left bar grows vertically 10781 to 10789; box widens from the left 10790 to 10798 (about 80 % of the width by 10795, then decelerating); title and slider fade in 10794 to 10800 while it is still widening; the title rule extends to full length by about 10804; CONFIRM/CANCEL fade 10803 to 10805. | Clean (crafting page static). **Best open.** Strip: `dialog-open.jpg`. |
| 8a close | 182.7 | 182.9 | 10962 | 10977 | same | After the CONFIRM click (10944): the backdrop starts brightening at 10958 and is back to full at 10967; the dialog fades 10962 to 10967 and is gone at 10967, so the two run together, about 10 frames in all. The changes at 10968 to 10972 are the crafting page updating its content (the blueprint preview disappears), not part of the close. | Mouse cursor in view; otherwise clean. Strip: `dialog-close.jpg`. |
| 8b open | 170.9 | 171.5 | 10264 | 10287 | 620,240,700,560 ("choose slot" dialog) | Tooltip vanishes 10255; tiny cyan tab at the top-left 10264, widens 10270 to 10276 into a header; full-height empty box at 10277; three item cards fade in 10278 to 10282; CANCEL fades 10285 to 10287. | Cursor moves over it; otherwise clean. |
| 8b close | 173.1 | 173.2 | 10383 | 10391 | same | Crossfade: the list behind shows through from 10383, dialog gone 10390. | Clean. |
| 8c open | 514.3 | 515.1 | 30860 | 30906 | 600,270,820,300 (implant purchase confirm) | A different kind. The whole screen takes a red tint in one frame at 30860 and keeps it while the dialog is open. A short left accent bar at 30863; the box outline extends from it to full width 30864 to 30866 and brightens to 30869, with the button row fading in alongside; a title underline sweeps left to right 30877 to 30882; question text fades in 30883 to 30886; the box grows from 1 to 2 lines at 30887; the icon fades in 30888 to 30891. Differences after that are the cursor. | Background 3D head dimmed but static. Strip: `dialog-open-dim.jpg`. |
| 8c close | 515.8 | 516.1 | 30946 | 30964 | full screen | Dialog fades 30946 to 30950; the red tint lifts 30951 to 30958 (after the fade, not with it); the capacity bar on the left animates at the same time (not part of the close). | Medium. |

## 9. Hub tab change

Unlike settings, hub tabs animate: label colours swap on the first frame, page content cuts and fades in, and the cyan underline **slides** from the old tab to the new one.

| # | t_start | t_end | first changed | settled | region | what happens | cleanliness |
|---|---|---|---|---|---|---|---|
| 9a | 217.9 | 218.2 | 13076 | 13090 | 648,26,640,56 (tab strip); page 0,110,1920,960 | MAP to CHARACTER (mouse click). Label swap and page cut at 13076. Underline (measured at y≈76): holds under MAP 13077 to 13080, then moves and stretches, left edge x 944 to 1004 and right edge 997 to 1119, slow start, fastest 13084 to 13087, decelerating; 95 % there at 13089, last pixel at 13092. Page content fades in and drifts down a little 13078 to 13090. Hover glow on CHARACTER from 13062 precedes it. | Mouse pointer sits on the tab; otherwise clean. Strip: `hub-tab.jpg`. |
| 9b | 229.1 | 229.6 | 13746 | 13775 | same | CHARACTER to JOURNAL. Label swap at 13746. Underline holds 13747 to 13749, then moves 13750 to 13768: left edge x 1004 to 1127, right edge 1121 to 1223 (about twice the 9a distance), same slow-start, fast-middle, slow-end profile. Page content builds 13749 to 13774. | Hand cursor over the JOURNAL tab throughout (tab-strip differences continue to 13785 because of it). |

Other hub tab-strip activity (difference only, not inspected): 9547, 9566, 12502 to 12524.

## 10. Toast / notification

Exists in the gameplay HUD (top left).

| # | t_start | t_end | first changed | settled | region | what happens | cleanliness |
|---|---|---|---|---|---|---|---|
| 10a in | 432.4 | 433.7 | 25942 | 26020 | 0,440,460,200 | "Job complete" toast. One-frame preview flash of the finished label and title at 25942; small header microtext types in 25943 to 25956; a gold card assembles from flat panels that swing into place 25956 to 25975; green icon 25976; the **label** text is revealed by a moving solid block (typewriter with a block cursor) 25986 to 26003; the label blinks off for 2 frames 26004 to 26005; the large title appears at 26009 to 26010; the title dims 26012 to 26016 and comes back at 26017 while a ghost copy of the card flickers above it (26008 to 26013); settled 26020. | The gameplay camera moves behind (dark, low contrast). Usable for the element; background not static. Strip: `toast-in.jpg`. |
| 10a out | 436.8 | 437.0 | 26206 | 26215 | same | Text brightness falls slowly from about 26168 (as the next toast starts arriving) and then fades out 26204 to 26213 (visible fade; peak luma starts dropping at 26200), gone at 26214. | Not clean (overlaps 10b). Strip: `toast-out.jpg`. |
| 10b in | 436.3 | 437.1 | 26177 | 26223 | 0,480,460,200 | Message toast: phone glyph and red card fade in 26177 to 26195; sender name revealed by the highlight block 26197 to 26203; reply bubble outline draws at 26216; text in at 26220. | Overlaps 10a out; moving background. |
| 10b out | n/a | n/a | 26286 | n/a | n/a | Ends with a hard video cut at 26286; no out animation visible. | n/a |

## 11. Title screen to menu

Not available as an animation. 0 to 3.05 s is title/loading art (large logo over a neon scene with a small status word under it); at frame 183 (an encoder keyframe) the video **cuts** to the main menu. No "press to continue" prompt is dismissed. See 1a for what the menu does after the cut. In 0 to 3.0 s the difference alternates high and low every other frame (frames 3, 5, 7, 9 …): that section is 30 fps content duplicated to 60.

---

## Sections of the video (approximate, from hard-cut detection and thumbnails)

| time (s) | screen |
|---|---|
| 0.0 to 3.05 | title / loading art |
| 3.05 to 11.43 | main menu (hovers 5.3 to 11.4) |
| 11.43 to 89.80 | settings: SOUND 11.4 to 20.7, CONTROLS 20.7 to 31.0, GAMEPLAY 31.0 to 40.5, GRAPHICS 40.5 to about 63.6, later tabs about 63.6 to 89.8 (swaps at 63.65, 69.0, 75.47, 78.38, 80.78) |
| 89.8 to 124.8 | gameplay (city street, then dark interior) |
| 124.8 to about 278 | hub: inventory 124.8 to about 198 (weapon list 128.6 to 173.8, slot dialog 171 to 173, crafting about 175 to 183 with the quantity dialog 179.6 to 182.9), map about 198 to 218, character 218 to 229, journal 229 to about 278 |
| about 278 to 335.7 | gameplay (driving, subtitles) |
| 335.7 to 347.6 | transit-map style screen and gameplay |
| 347.6 to 379.4 | gameplay / conversation; list overlay about 366 to 375 |
| 379.4 to 471.3 | gameplay (alleys); toasts 432.4 to 438.1; radial time-skip widget about 450 |
| 471.3 to 507 | gameplay / conversation at a clinic |
| 507 to 527 | implant screen with confirm dialogs 514 to 525 |
| 527 to 560 | clinic, vendor / backpack grids (about 534 to 560) |
| 560 to 652 | gameplay with heavy flashes (not useful) |
| 652 to 667 | in-world computer/email UI |
| 667 to 742.0 | gameplay, long conversation |
| 742.0 to 742.88 | gameplay (outdoor road) |
| 742.88 to 744.66 | pause menu (see 1b) |

## Idle motion while static

| t (s) | frames | region | what | confidence |
|---|---|---|---|---|
| 22.30 to 24.62 | every ~5 frames (1338, 1342, 1347 …) | 600,1020,700,60 (bottom-centre microtext) | A faint dark horizontal streak steps across under the small ID microtext, about 12 steps per second. Low contrast (difference ≈2.4). | medium |
| 23.97 to 24.62 | 1438, 1442, 1453, 1468, 1472 to 1477 | 1860,100,60,900 (right-edge microtext column) | Sporadic one-frame flickers of the vertical microtext on the right edge. | medium (difference only) |
| 4.17 to 4.38 | 250 to 263 | 160,390,520,300 (main menu column) | Low-amplitude flicker before any input (could be the background video through the translucent column). | low |
| 135.4 to 137.5, 139.8 to 140.5 | 8125 to 8250, 8388 to 8431 | 648,26,640,56 (hub tab strip) | Repeated equal-amplitude (5.58) blips on the tab strip; looks like a glow pulse or cursor, not inspected. | low |
| every 5.5 s | 1320, 1650, 1980, 2310 … | anywhere | Encoder keyframe blips: **not** UI motion. | high |

## Characteristic glitches and flickers on appear

- **Logo slice glitch** on pause-menu open: frames 44574 to 44581, region about 40,140,560,170 (horizontal band offsets and colour fringing, 8 frames).
- **One-frame preview flash**: the finished element appears for a single frame, disappears, then builds properly: dialog at 10774, toast at 25942.
- **Ghost/echo copy** of panels offset left on submenu exit: 7717 to 7719.
- **Block-cursor text reveal** (a solid highlight block runs ahead of the characters): toasts 25986 to 26003 and 26197 to 26203.
- **Fill flash** after a selection arrives (full-row cyan fill, then drain) on menu rows, settings rows, toggles and sliders: 617 to 634, 945 to 952, 1744 to 1758, 1120 to 1137.
- **Blink**: the toast label goes off for 2 frames (26004 to 26005) after its reveal, and the toast title dims for 5 frames (26012 to 26016) after it appears.
- Brightness flicker after a toast settles: 26012 to 26019.
- No colour split was seen on settings, menu, dialog or hub transitions; colour fringing appears only on the pause-menu logo.

---

## Measured vocabulary and proposed tokens

Frames are at 60 fps (1 frame = 16.7 ms). Each rule cites the strip it was checked against. Where the strips disagreed with the figures this section was drafted from, the correction is stated.

**Value changes are instant.** Settings tab swap (1244), toggle flip (1759, 1822: the knob jumps, it does not slide), selector value (2221, 2253, 2288), slider knob (1138, 3008): 0 ms, one frame. No slide, no fade, no colour split. Strips: `tab-change`, `toggle`, `selector`, `slider`.

**Selection move.** The corner brackets travel from the old row to the new one in 5 frames (604 to 608, about 83 ms; 2b: 555 to 559). The outline and text colour swap on the frame *after* the brackets arrive (609, 560), not on the arrival frame. First selection: the brackets appear small at the right end of the row and open out over 4 frames (320 to 323, 67 ms); the outline follows on the next frame (324). Strips: `hover`, `hover-first`.

**Fill flash.** It starts 8 frames (133 ms) after the selection arrives, every time it was measured: 609 to 617 (menu), 937 to 945 (settings row), 1736 to 1744 (toggle), 1112 to 1120 (slider). On the menu (2a): the fill grows **from the top down** over 617 to 618 (2 frames; the draft said bottom-up), full bright fill 619 to 622 (4 frames), the bright fill gives way to a dim tint 623 to 624, the tint holds to 632 and clears 633 to 634 with the lowest band last (the draft said the top band went last). 617 to 634 is 18 frames, 300 ms; the drain from the end of full to clear is 12 frames (200 ms). On a settings row (2d) the fill is full in 1 frame (945) and fades in about 6 frames to the selected tint (951, last change 952). On first hover (2c) it is not a fill but a bright block about a quarter of the row wide that runs right to left from 326, with a dim tint behind it that then retracts leftwards, gone at 357 (31 frames, 517 ms). On the toggle and the slider the flash runs 1744 to 1758 (15 frames, 250 ms) and 1120 to 1137 (18 frames, 300 ms) and the value commits on the frame after it ends (1759, 1138).

*Is the menu flash at 617 part of hover or a press/confirm?* **Part of hover.** Each of the three consecutive menu moves (2b, 2a, 2c) has one, none of them is followed by any navigation, and the settings row in 2d gets the same flash 8 frames after its selection arrives with no value change. The same evidence makes the "press flash" on the toggle and slider look like the hover flash too: both start exactly 8 frames after their selection arrives, and 5b, a press on an already selected toggle, commits on one frame with no flash at all. The video shows no input, so whether the press in 5a and 7a happened during the flash (and was held until it ended) or right at its end is **undetermined**. The flash-then-commit order is what the reference shows either way.

**Hub tab.** Label colours swap at once (13076, 13746) and the page cuts at the same frame. The underline does not start at once: it holds for 4 frames, then moves with a slow start, a fast middle and a slow end. 9a: 13077 to 13092, 16 frames (267 ms), 95 % there by 13089 (13 frames, 217 ms). 9b: 13747 to 13768, 22 frames (367 ms); the draft's 13770 end (24 frames, 400 ms) includes the last 2 frames of noise from the cursor over the tab. The difference is distance: in 9b the left edge travels about 125 px against about 60 px in 9a, so the duration grows with distance (not in proportion). The easing is the same in both and includes an ease-in phase, which upstream forbids. Page content fades in over 13078 to 13090 (13 frames) in 9a and 13749 to 13774 (26 frames) in 9b, again longer for the longer move. Strip: `hub-tab`.

**Dialog open (8a).** One-frame preview flash of the finished dialog (10774). What the draft called 6 frames of nothing is the **backdrop dimming**: from 10775 to 10787 (13 frames, 217 ms) the page behind falls to about two thirds of its brightness, and nothing is drawn until 10781. Left accent bar grows vertically 10781 to 10789 (9 frames, 150 ms). The box widens from the left 10790 to 10798 (9 frames, 150 ms, decelerating, about 80 % done by 10795); the draft's 4 frames covers only the fast part. Title and content fade 10794 to 10800 (7 frames, 117 ms) while the box is still widening; 2-frame gap; buttons fade 10803 to 10805 (3 frames, 50 ms). 10774 to 10805 is 32 frames, 533 ms. Strip: `dialog-open`.

**Dialog close.** 8a: the backdrop starts brightening at 10958 and the dialog fades 10962 to 10967 (6 frames, 100 ms); both are done at 10967, so the whole close is 10 frames (167 ms) and the backdrop does *not* re-brighten afterwards. The "fade 6, backdrop re-brightens 8 more" sequence is 8c, not 8a: there the dialog fades 30946 to 30950 (5 frames) and only then the red tint lifts, 30951 to 30958 (8 frames). Strip: `dialog-close`.

**8c variant.** The whole screen takes a red tint in one frame (30860) and keeps it for the life of the dialog (it is a step, not a one-frame flash). A short left accent bar at 30863; the outline extends from it to full width 30864 to 30866 and brightens to 30869 (6 to 7 frames); the underline sweeps left to right 30877 to 30882 (6 frames); the text fades 30883 to 30886 (4 to 5 frames). Strip: `dialog-open-dim`.

**Menu open (1b).** The logo arrives slice-glitched with colour fringing for 8 frames (44574 to 44581, 133 ms). The items fade in over 4 frames (44589 to 44592, 67 ms), starting 16 frames (267 ms) after the cut. Strips: `menu-open`, `logo-glitch`.

**Submenu (3a).** The outgoing panels show a ghost copy offset left for 3 frames, but at 7717 to 7719, not 7715 to 7717 as drafted. The screen is not empty until 7724: the lower-left panels slide and fade out 7720 to 7723 (4 frames). The incoming grid builds with a stagger 7724 to 7739: 16 frames (267 ms), not 20. Back (3b): cut to empty at 10426, panels build about 10435 to 10450 (about 15 frames). Strips: `submenu-enter`, `submenu-back`.

**Toast in (10a).** One-frame preview flash (25942); header microtext types 25943 to 25956 (14 frames, 233 ms); the card assembles from flat panels 25956 to 25975 (20 frames, 333 ms); the block cursor reveals the small **label** ("job complete" line), not the large heading, 25986 to 26003 (18 frames, 300 ms); the label blinks off 2 frames (26004 to 26005); the large heading pops in at 26009 to 26010 without a reveal; then 8 frames of brightness flicker (26012 to 26019, the heading dimmed 26012 to 26016). 25942 to 26020: 79 frames, about 1.3 s. Out: visible fade 26204 to 26213 (10 frames, 167 ms), after a slower partial dim that starts when the next toast arrives. Strips: `toast-in`, `toast-out`.

**Idle.** A faint streak steps under the bottom microtext about every 5 frames (about 12 Hz; confidence medium); sporadic one-frame flickers of the edge microtext (medium, difference only). Nothing else is confirmed; ignore anything on a 5.5 s keyframe.

**Colour split appears only on the logo glitch** (44574 to 44581). None on menu rows, settings, dialogs, hub tabs, submenus or toasts. The current `motion.glitchIn` (220 ms, 4 steps, 14 px, 3 px split) is therefore not the general "things appear" animation; it applies to the wordmark/logo only, and the reference logo glitch is 133 ms (8 frames), not 220 ms.

### Proposed tokens

For a future `tokens:` change. Not applied: `design/tokens.json` is unchanged.

| Token | Value | Source frames |
|---|---|---|
| `motion.value.swapMs` | 0 | 1244, 1759, 1822, 2221, 1138, 3008 |
| `motion.select.bracketMs` | 83 (5 frames) | 604 to 608; 555 to 559 |
| `motion.select.assembleMs` | 67 (4 frames) | 320 to 323 |
| `motion.select.swapDelayFrames` | 1 | 608 to 609; 323 to 324 |
| `motion.fill.delayMs` | 133 (8 frames after the selection arrives) | 609 to 617, 937 to 945, 1736 to 1744, 1112 to 1120 |
| `motion.fill.riseMs` | 33 menu (2 frames), 17 settings (1 frame) | 617 to 618; 945 |
| `motion.fill.holdMs` | 67 (4 frames) | 619 to 622 |
| `motion.fill.drainMs` | 200 menu (12 frames); 100 settings row (6 frames) | 623 to 634; 946 to 951 |
| `motion.fill.firstWipeMs` | 517 (31 frames, right to left) | 326 to 356 |
| `motion.press.flashMs` | 250 (15 frames; slider 300) | 1744 to 1758; 1120 to 1137 |
| `motion.hubTab.underlineDelayFrames` | 4 | 13077 to 13080; 13747 to 13749 |
| `motion.hubTab.underlineMs` | 267 short move, 367 long move | 13077 to 13092; 13747 to 13768 |
| `motion.hubTab.pageFadeMs` | 217 to 433 (13 to 26 frames) | 13078 to 13090; 13749 to 13774 |
| `motion.dialog.previewFlashFrames` | 1 | 10774 |
| `motion.dialog.backdropDimMs` | 217 (13 frames) | 10775 to 10787 |
| `motion.dialog.barMs` | 150 (9 frames) | 10781 to 10789 |
| `motion.dialog.widenMs` | 150 (9 frames, decelerating) | 10790 to 10798 |
| `motion.dialog.contentFadeMs` | 117 (7 frames) | 10794 to 10800 |
| `motion.dialog.buttonFadeMs` | 50 (3 frames) | 10803 to 10805 |
| `motion.dialog.closeFadeMs` | 100 (6 frames), backdrop concurrent, 167 total | 10962 to 10967; 10958 to 10967 |
| `motion.menu.logoGlitchMs` | 133 (8 frames) | 44574 to 44581 |
| `motion.menu.itemDelayMs` | 267 (16 frames after the cut) | 44573 to 44589 |
| `motion.menu.itemFadeMs` | 67 (4 frames) | 44589 to 44592 |
| `motion.toast.previewFlashFrames` | 1 | 25942 |
| `motion.toast.headerTypeMs` | 233 (14 frames) | 25943 to 25956 |
| `motion.toast.cardBuildMs` | 333 (20 frames) | 25956 to 25975 |
| `motion.toast.blockRevealMs` | 300 (18 frames) | 25986 to 26003 |
| `motion.toast.blinkOffFrames` | 2 | 26004 to 26005 |
| `motion.toast.flickerMs` | 133 (8 frames) | 26012 to 26019 |
| `motion.toast.totalMs` | 1300 (79 frames) | 25942 to 26020 |
| `motion.toast.outMs` | 167 (10 frames) | 26204 to 26213 |
| `motion.submenu.ghostFrames` | 3 | 7717 to 7719 |
| `motion.submenu.exitMs` | 67 (4 frames) | 7720 to 7723 |
| `motion.submenu.buildMs` | 267 (16 frames, staggered) | 7724 to 7739 |
| `motion.idle.streakStepFrames` | 5 | 1338, 1342, 1347 … |

### Decisions for the builder

(a) In the toggle (5a) and slider (7a) examples the value changes on the frame after the row's fill flash ends, about 250 ms after the selection arrives. The flash itself belongs to hover (see above), and the video cannot show when the button was pressed, so this may be coincidence. Either way, on a desktop the value commits on the press frame; the flash plays over the control and never delays it.

(b) Upstream caps transitions at 300 ms: dialogs keep the reference's order and proportions scaled to 300 ms total and are focusable from the first frame; the toast build may run its full length because it never blocks input.

(c) The hub underline slide eases in and out in the reference (9a, 9b). Upstream forbids ease-in: use the kit's ease-out curve from `motion.ease` over the measured duration, scaled by distance, and keep it under 300 ms.
