# The info toast (nc77.toasts, T10, docs/SURFACES.md S08) against the game's
# "entering a new area" message: icon box with bracket corners, the app as a
# gold caps category, the title in cyan caps, one line of body in red. Also
# runs the JS unit tests on the host: upstream's notification logic
# (test/shell.d/notifications/logic.cjs) against our clone, and ours
# (template choice, the stack, markup shown literally). Checks: our plugin
# answers the notifications target and owns the bus name; a normal
# notification with no category is an info card; its category, title and
# body are what was sent; it sits top-right under the bar at the token width.
# shellcheck shell=bash disable=SC2034
REF=entering-a-new-area
CROP=1380,20,540,150
REF_CROP=0,470,540,150
SETTLE=1
TOAST_SCENE=toast-info
# shellcheck source=toast-helpers.bash
source "$NC77_ROOT/tests/scenes/toast-helpers.bash"

setup() {
  reset_desktop
  toast_park_pointer
  toast_unit_tests
  toast_ready || true
  toast_send -a "System Update" -u 1 -t 0 "Packages up to date" "Fourteen packages were upgraded" >/dev/null
  toast_wait_count 1
  toast_check_card info
  toast_expect "category" "$(toast_get '.cards[0].category')" "System Update"
  toast_expect "title" "$(toast_get '.cards[0].title')" "Packages up to date"
  toast_expect "body" "$(toast_get '.cards[0].body')" "Fourteen packages were upgraded"
  toast_finish
}
teardown() { toast_teardown; }
