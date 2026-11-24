# Every cursor shape at 1x and 2x on dark and light, drawn from the installed
# Xcursor files (docs/SURFACES.md S26). The reference shows the game's frame
# pointer next to the settings list.
# shellcheck shell=bash disable=SC2034
REF=graphics
SETTLE=2

setup() {
  reset_desktop
  vm_sh '$HOME/omarchy-2077/cursors/sheet $HOME/.local/share/icons/omarchy-2077 /tmp/nc77-cursor-sheet.png
    setsid uwsm-app -- imv -f -s none /tmp/nc77-cursor-sheet.png >/dev/null 2>&1 &'
  wait_for 20 'hyprctl clients -j | jq -e "any(.[]; .class | test(\"imv\"))"'
  # Park the pointer in a corner so it does not cover a shape.
  vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 1919, y = 1079 })" >/dev/null'
}
teardown() { reset_desktop; }
