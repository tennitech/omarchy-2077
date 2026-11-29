# The desktop HUD (nc77.hud, T13) with windows that leave it in view: workspace
# 1 turned floating (Omarchy's own layout toggle), a terminal and a file
# manager on it, the terminal focused, a track playing. Against the game's
# walking HUD: the two windows on the minimap (the focused one cyan), the
# tracker with the track under it, the marquee with the terminal's title.
# A tiled window hides the HUD (show "empty", the default); checked last.
# shellcheck shell=bash disable=SC2034
REF=hotspot
SETTLE=1
HUD_SCENE=hud-with-windows
# shellcheck source=hud-helpers.bash
source "$NC77_ROOT/tests/scenes/hud-helpers.bash"

setup() {
  reset_desktop
  hud_ready || true
  hud_set_layout floating
  vm_sh 'setsid uwsm-app -- nautilus --new-window >/dev/null 2>&1 &'
  wait_for 20 'hyprctl clients -j | jq -e "length == 1"'
  vm_sh 'setsid uwsm-app -- xdg-terminal-exec >/dev/null 2>&1 &'
  wait_for 20 'hyprctl clients -j | jq -e "length == 2"'
  wait_for 10 'hyprctl activewindow -j | jq -e ".class | test(\"foot|ghostty|alacritty|kitty\"; \"i\")"'
  start_player
  park_pointer
  vm_sh 'omarchy-shell notifications dismissAll >/dev/null 2>&1 || true'
  sleep 1
  hud_wait_reads
  hud_expect "shown over floating windows" "$(hud_screen .shown)" true
  hud_expect "no tiled window" "$(hud_screen .tiled)" 0
  hud_expect "both windows on the minimap" "$(hud_screen .windows)" 2
  hud_expect "tracker drawn for the track" "$(hud_screen '.tracker != null')" true
  hud_expect "marquee drawn for the focused window" "$(hud_screen '.marquee != null')" true
  hud_finish
}
teardown() {
  # Back to tiling: the HUD goes under the default show "empty".
  hud_set_layout dwindle
  sleep 1
  hud_expect "hidden behind tiled windows" "$(hud_screen .shown)" false
  hud_teardown
}
