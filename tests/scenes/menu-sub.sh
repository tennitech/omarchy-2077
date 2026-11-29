# A submenu (T06) against the game's pause menu: System, entered with the
# keyboard (Down to it, Enter), third row selected, the breadcrumb over the
# list. Teardown goes back with Backspace and closes with Escape.
# shellcheck shell=bash disable=SC2034
REF=pause
SETTLE=1.5
# shellcheck source=menu-helpers.bash
source "$NC77_ROOT/tests/scenes/menu-helpers.bash"

setup() {
  reset_desktop
  menu_open root
  mcheck "Down reaches System" cursor_to system
  vm key ret
  mcheck "Enter opens System" menu_is '.menu == "system" and (.rows | length) > 0'
  mcheck "the breadcrumb names it" menu_is '.crumb | test("System")'
  vm key down
  vm key down
  mcheck "Down twice puts the cursor on the third row" menu_is '.selected == 2'
  park_pointer
  menu_report
}
teardown() {
  vm key backspace
  mcheck "Backspace goes back to the root list" menu_is '.menu == "root"'
  vm key esc
  mcheck "Escape closes the menu" layer_absent omarchy-menu 5
  menu_close
  menu_log "$menu_failed check(s) failed"
  (( menu_failed == 0 )) || exit 1
}
