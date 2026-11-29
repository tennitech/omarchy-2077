# The bar without a battery or a track (T05): the currency slot holds the
# volume, the media slot is gone. Workspace 1 focused, 2 and 3 occupied.
# Full frame, so the bar is also seen over the windows below it.
# shellcheck shell=bash disable=SC2034
REF=inventory
SETTLE=2
# shellcheck source=bar-helpers.bash
source "$NC77_ROOT/tests/scenes/bar-helpers.bash"

setup() {
  reset_desktop
  bar_ready
  stop_player
  vm_sh "omarchy-shell nc77.bar preview '{\"battery\":null}' >/dev/null"
  three_workspaces
  focus_ws 1
  park_pointer
  sleep 1
  bar_report
}
teardown() {
  vm_sh "omarchy-shell nc77.bar preview '{}' >/dev/null 2>&1 || true"
  reset_desktop
}
