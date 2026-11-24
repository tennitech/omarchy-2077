# Terminal and file manager tiled, the terminal focused: border colours, gaps,
# square corners, terminal colours (docs/SURFACES.md S01, S02).
# shellcheck shell=bash disable=SC2034
REF=storage
SETTLE=2

setup() {
  reset_desktop
  vm_sh 'setsid uwsm-app -- nautilus --new-window >/dev/null 2>&1 &'
  wait_for 20 'hyprctl clients -j | jq -e "length == 1"'
  vm_sh 'setsid uwsm-app -- xdg-terminal-exec >/dev/null 2>&1 &'
  wait_for 20 'hyprctl clients -j | jq -e "length == 2"'
  # Text in every palette colour, then leave the terminal focused.
  wait_for 10 'hyprctl activewindow -j | jq -e ".class | test(\"foot|ghostty|alacritty|kitty\"; \"i\")"'
  sleep 1
  vm_sh 'wtype "clear; ls --color=always -la /usr/share/omarchy | head -18"; wtype -k Return'
}
teardown() { reset_desktop; }
