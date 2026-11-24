# T18 Cursor theme

**Priority** P1 · **Wave** 3 · **Depends on** T03 · **Owns** `cursors/`

## Outcome
The pointer matches the interface (SURFACES.md S26).

## Read first
The cursor as it appears in `graphics`, `main-menu`, `pause`, `inventory`, `confirm-save`, `journal` (crop at 400%): a cyan square frame, about 30px, with a dotted inner fill and a short centre bar. hyprcursor and Xcursor documentation; how Omarchy sets the cursor theme and size (T00 notes).

## Build
- SVG sources, generated to hyprcursor (SVG) and Xcursor (24, 32, 48, 64) by `cursors/build`.
- `default` (arrow): a sharp chamfered arrow, cyan fill, 1.5px dark keyline, hotspot at the tip. This is the default because a desktop needs a precise pointer.
- `pointer` (links, buttons): the game's square frame with centre bar, hotspot centre.
- `text`, `crosshair`, all resize directions, `grab`/`grabbing`, `not-allowed` (red), `help`, `progress` and `wait` (segmented ring, 8 frames), `zoom-in/out`.
- Variant `omarchy-2077-square`: the square frame as the default cursor too, for people who want the exact look (selectable in hub INTERFACE).
- Installer places both in `~/.local/share/icons`, sets the theme through the supported setting, restores on uninstall.

## Done when
- [ ] Scene `cursor-sheet` showing every shape at 1x and 2x on light and dark backgrounds.
- [ ] Hotspot test: clicking 1px targets with `default` and `text` hits them.
- [ ] Works in Hyprland, GTK, Qt and XWayland apps in the VM.
