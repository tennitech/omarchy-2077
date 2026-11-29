# Type-to-filter (T06): "corners" typed on the root list searches the whole
# tree; the query shows in the chip under the wordmark, the matches carry the
# ON tag where checked, and the card on the right says where a match lives.
# Escape clears the query, a second Escape closes.
# shellcheck shell=bash disable=SC2034
REF=main-menu
SETTLE=1.5
# shellcheck source=menu-helpers.bash
source "$NC77_ROOT/tests/scenes/menu-helpers.bash"

setup() {
  reset_desktop
  menu_open root
  type_keys corners
  mcheck "typing filters the whole tree" menu_is '.filter == "corners" and (.rows | length) > 0 and all(.rows[]; .id | startswith("appearance."))'
  mcheck "a checked match carries the ON tag" menu_is 'any(.rows[]; .on)'
  mcheck "the card shows where the match lives" menu_is '.card != null'
  park_pointer
  menu_report
}
teardown() {
  vm key esc
  mcheck "Escape clears the query" menu_is '.filter == "" and .menu == "root"'
  vm key esc
  mcheck "a second Escape closes" layer_absent omarchy-menu 5
  menu_close
  menu_log "$menu_failed check(s) failed"
  (( menu_failed == 0 )) || exit 1
}
