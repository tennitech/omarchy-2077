# The Omarchy menu (T06, docs/SURFACES.md S04) against the game's main menu:
# opened with Super+Space, the stock binding, which now reaches nc77.menu
# (ADR-002), the third row selected with the keyboard. Also times warm opens.
# shellcheck shell=bash disable=SC2034
REF=main-menu
SETTLE=1.5
# shellcheck source=menu-helpers.bash
source "$NC77_ROOT/tests/scenes/menu-helpers.bash"

setup() {
  reset_desktop
  menu_plugins
  menu_lint
  menu_open root
  menu_close
  menu_timing
  menu_timing stock
  menu_plugins
  vm key meta_l-spc
  mcheck "Super+Space opens the menu" layer_present omarchy-menu 10
  mcheck "it is nc77.menu, on the root list" menu_is '.opened and .menu == "root" and (.rows | length) > 0' 10
  vm key down
  vm key down
  mcheck "Down twice puts the cursor on the third row" menu_is '.selected == 2'
  park_pointer
  menu_report
  menu_log "$menu_failed check(s) failed"
}
teardown() {
  menu_close
  (( menu_failed == 0 )) || exit 1
}
