# The menu by mouse alone (T06): hover selects, a click on Learn opens it, a
# click on the Back hint returns, a click outside the column closes. The
# capture is the root list with the pointer over its second row.
# shellcheck shell=bash disable=SC2034
REF=main-menu
SETTLE=1.5
# shellcheck source=menu-helpers.bash
source "$NC77_ROOT/tests/scenes/menu-helpers.bash"

setup() {
  reset_desktop
  menu_open root
  local at
  at=$(row_xy learn)
  menu_log "learn at: $at"
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at
  mcheck "a click on Learn opens it" menu_is '.menu == "learn" and (.rows | length) > 0'
  at=$(hint_xy "$(menu_get '.hints[1]')")
  menu_log "back hint at: $at"
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at
  mcheck "a click on the Back hint returns to the root list" menu_is '.menu == "root"'
  click_at 1100 500
  mcheck "a click outside the column closes" layer_absent omarchy-menu 5
  menu_open root
  at=$(menu_get '.rows[1].id')
  at=$(row_xy "$at")
  # shellcheck disable=SC2086
  [[ -n $at ]] && hover_at $at
  menu_log "hover target $at, pointer at $(vm_sh 'hyprctl cursorpos' 2>/dev/null || echo unknown)"
  mcheck "hover moves the cursor to the second row" menu_is '.selected == 1'
  menu_report
}
teardown() {
  park_pointer
  menu_close
  menu_log "$menu_failed check(s) failed"
  (( menu_failed == 0 )) || exit 1
}
