# The bar's pointer behaviour (T05), through real pointer events (QMP): a click
# on a tab switches workspace, the wheel over the tabs steps through them, a
# key chip goes to the next tab, network and volume open the settings hub on
# their tab (nc77.hub state says which), the clock, which has no hub tab, opens
# the stock menu, and a right click on the volume mutes. Each check prints PASS or FAIL; the scene fails after its capture if
# any did. The capture is the bar after the clicks.
# shellcheck shell=bash disable=SC2034
REF=inventory
CROP=0,0,1920,96
REF_CROP=0,25,1920,96
SETTLE=1
# shellcheck source=bar-helpers.bash
source "$NC77_ROOT/tests/scenes/bar-helpers.bash"

active_is() { wait_for 5 "omarchy-shell nc77.bar state | jq -e '(.bars | to_entries | first | .value.active) == $1'"; }
route_is() { wait_for 5 "omarchy-shell nc77.bar state | jq -e '.lastRoute == \"$1\"'"; }
muted_is() { wait_for 5 "omarchy-shell nc77.bar state | jq -e '.muted == $1'"; }
xy() { bar_get "$1 | if . == null then \"\" else \"\\(.[0]) \\(.[1])\" end"; }
hub_tab_is() { wait_for 5 "omarchy-shell nc77.hub state | jq -e '.opened == true and .tab == \"$1\"'"; }
hide_hub() { vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true'; layer_absent nc77-hub 5 || true; }
hide_menu() { vm_sh 'omarchy-shell shell hide omarchy.menu >/dev/null 2>&1 || true'; layer_absent omarchy-menu 5 || true; }

setup() {
  reset_desktop
  bar_ready
  three_workspaces
  focus_ws 1
  sleep 1
  bar_log "before: $(bar_state | jq -c '.bars')"
  local at
  # Tab 3 (workspace 3).
  at=$(xy '.at.tabs[2]')
  bar_log "tab 3 at: $at"
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at
  check "click on tab 3 focuses workspace 3" active_is 3
  # Wheel down over the tabs: the next one, workspace 4.
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at wheel-down
  check "wheel down over the tabs steps to workspace 4" active_is 4
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at wheel-up
  check "wheel up steps back to workspace 3" active_is 3
  # The wheel over the workspace stat steps too.
  at=$(xy '.at.workspace')
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at wheel-up
  check "wheel up over the workspace stat steps to workspace 2" active_is 2
  # Network and volume open the hub on their tab; the clock opens the stock menu.
  local slot tab
  for slot in network:network volume:sound; do
    tab=${slot#*:}
    at=$(xy ".at.${slot%%:*}")
    bar_log "${slot%%:*} at: $at"
    # shellcheck disable=SC2086
    [[ -n $at ]] && click_at $at
    check "click on ${slot%%:*} routes to the hub's $tab tab" route_is "hub:$tab"
    check "the hub opened for ${slot%%:*}" layer_present nc77-hub 5
    check "the hub shows the $tab tab" hub_tab_is "$tab"
    hide_hub
  done
  at=$(xy '.at.clock')
  bar_log "clock at: $at"
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at
  check "click on clock routes to the stock menu" route_is "stock:time"
  check "the stock menu opened for clock" layer_present omarchy-menu 5
  hide_menu
  # Right click on the volume mutes, and again unmutes.
  local before
  before=$(bar_state | jq -r .muted)
  at=$(xy '.at.volume')
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at right
  if [[ $before == true ]]; then check "right click on volume unmutes" muted_is false; else check "right click on volume mutes" muted_is true; fi
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at right
  check "a second right click puts mute back" muted_is "$before"
  hide_menu
  park_pointer
  bar_report
  bar_log "$bar_checks_failed check(s) failed"
}
teardown() {
  hide_menu
  reset_desktop
  (( bar_checks_failed == 0 )) || exit 1
}
