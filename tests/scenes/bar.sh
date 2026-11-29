# The bar (T05, docs/SURFACES.md S03) against the inventory top strip: three
# workspaces occupied (terminal, file manager, terminal), the second focused,
# a track playing, a battery shown. The reference's strip sits 25px lower
# than ours (our band is 40 high), so its crop starts there.
# shellcheck shell=bash disable=SC2034
REF=inventory
CROP=0,0,1920,96
REF_CROP=0,25,1920,96
SETTLE=2
# shellcheck source=bar-helpers.bash
source "$NC77_ROOT/tests/scenes/bar-helpers.bash"

setup() {
  reset_desktop
  bar_ready
  three_workspaces
  focus_ws 2
  start_player
  vm_sh "omarchy-shell nc77.bar preview '{\"battery\":0.72,\"charging\":false}' >/dev/null"
  park_pointer
  sleep 1
  bar_report
}
teardown() {
  stop_player
  vm_sh "omarchy-shell nc77.bar preview '{}' >/dev/null 2>&1 || true"
  reset_desktop
}
