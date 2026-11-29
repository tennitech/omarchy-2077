# The desktop HUD (nc77.hud, T13, docs/SURFACES.md S17) on an empty workspace,
# against the game's walking HUD: the minimap top right (empty: the grid, the
# screen's floor and the arrow), the clock under it, the tickers bottom
# right and the host's mark top left. No track plays and nothing is focused,
# so the tracker and the marquee are hidden. The side by side puts our top
# right corner beside the reference's.
# shellcheck shell=bash disable=SC2034
REF=hotspot
CROP=1380,0,540,560
REF_CROP=1380,0,540,560
SETTLE=1
HUD_SCENE=hud-empty
# shellcheck source=hud-helpers.bash
source "$NC77_ROOT/tests/scenes/hud-helpers.bash"

setup() {
  reset_desktop
  stop_player
  park_pointer
  hud_ready || true
  hud_wait_reads
  hud_expect "shown on the empty workspace" "$(hud_screen .shown)" true
  hud_expect "minimap drawn" "$(hud_screen '.minimap != null')" true
  hud_expect "tickers drawn" "$(hud_screen '.tickers != null')" true
  hud_expect "identity drawn" "$(hud_screen '.identity != null')" true
  hud_expect "no tracker without a source" "$(hud_screen '.tracker == null')" true
  hud_expect "no marquee with nothing focused" "$(hud_screen '.marquee == null')" true
  hud_expect "no windows on the minimap" "$(hud_screen .windows)" 0
  hud_expect "tickers read while shown" "$(hud_get .tickersRunning)" true
  hud_expect "a CPU figure" "$(hud_get '.tickers[0].value | test("^[0-9]+$")')" true
  hud_finish
}
teardown() { hud_teardown; }
