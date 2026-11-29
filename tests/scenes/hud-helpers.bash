# Helpers for the nc77.hud scenes (T13), sourced by tests/scenes/hud-*.sh after
# lib.sh. Not a scene itself: tools/shots runs only *.sh.
#
# The HUD answers `omarchy-shell nc77.hud state` (what every screen shows and
# where) and `preview` (a stand-in tracker). Every check prints
# "<scene>: ok|FAILED ..." to stderr; hud_teardown fails the scene after its
# capture if any did.
# shellcheck shell=bash
# shellcheck source=bar-helpers.bash
source "$NC77_ROOT/tests/scenes/bar-helpers.bash"

hud_failures=0
hud_say() { echo "${HUD_SCENE:-hud}: $*" >&2; }
hud_state() { vm_sh 'omarchy-shell nc77.hud state 2>/dev/null'; }
# jq over the whole state, or over the first screen's report with hud_screen.
hud_get() { hud_state | jq -r "$1" 2>/dev/null || echo unavailable; }
hud_screen() { hud_get "(.screens | to_entries | first | .value) | $1"; }
hud_expect() { # hud_expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then hud_say "ok      $1 ($2)"; else hud_say "FAILED  $1: got '$2', wanted '$3'"; hud_failures=$((hud_failures + 1)); fi
}
hud_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -E "nc77\.hud|plugins/nc77\.hud|nc77-hud" | tail -n 30 | sed "s/^/${HUD_SCENE:-hud}: log: /" >&2 || true
}

# Fails, with what would explain it, unless nc77.hud answers and its layer is up.
hud_ready() {
  hud_say "plugin: $(vm_sh 'omarchy-shell shell listPlugins 2>/dev/null | jq -c "[.[] | select(.id == \"nc77.hud\") | {id, enabled}]"' || echo unavailable)"
  if ! wait_for 20 'omarchy-shell nc77.hud state 2>/dev/null | jq -e ".plugin == \"nc77.hud\""'; then
    hud_say "FAILED  nc77.hud does not answer"
    hud_log
    hud_failures=$((hud_failures + 1))
    return 1
  fi
  if layer_present nc77-hud 10; then
    hud_say "ok      the nc77-hud layer is up"
  else
    hud_say "FAILED  no nc77-hud layer; layers: $(vm_sh 'hyprctl layers -j | jq -c "[.. | objects | select(.namespace?) | .namespace]"' || true)"
    hud_failures=$((hud_failures + 1))
  fi
}

# The tickers have read /proc twice, so CPU has a figure.
hud_wait_reads() { wait_for 15 'omarchy-shell nc77.hud state 2>/dev/null | jq -e ".reads >= 2"' || hud_say "the tickers have not read twice"; }

hud_layout() { vm_sh 'omarchy-hyprland-workspace-layout-current 2>/dev/null' || echo unknown; }

# Turns the active workspace's layout to the given one (dwindle, scrolling or
# floating) with Omarchy's own toggle, and drops the notification it shows.
hud_set_layout() {
  local want=$1 i
  for i in 1 2 3; do
    [[ $(hud_layout) == "$want" ]] && break
    vm_sh 'omarchy-hyprland-workspace-layout-toggle >/dev/null 2>&1 || true'
    sleep 0.5
  done
  vm_sh 'omarchy-shell notifications dismissAll >/dev/null 2>&1 || true'
  hud_say "layout: $(hud_layout)"
}

hud_finish() {
  hud_say "state: $(hud_state | jq -c . 2>/dev/null || echo unavailable)"
  hud_say "clients: $(vm_sh 'hyprctl clients -j | jq -c "[.[] | {class, at, size, floating, workspace: .workspace.id}]"' || echo unavailable)"
  hud_log
  hud_say "$hud_failures check(s) failed"
}

hud_teardown() {
  stop_player
  vm_sh "omarchy-shell nc77.hud preview '{}' >/dev/null 2>&1 || true"
  hud_set_layout dwindle
  reset_desktop
  (( hud_failures == 0 )) || exit 1
}
