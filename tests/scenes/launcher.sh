# The app launcher (T06, docs/SURFACES.md S05) against the inventory screen:
# Apps opened from the menu with the keyboard shows the apps provider as a
# grid of slots under category tabs, with the detail card on the right. The
# arrows move in the grid, Page Down steps the tabs. Teardown types a filter
# and launches the match with Enter, then closes.
# shellcheck shell=bash disable=SC2034
REF=inventory
SETTLE=2
# shellcheck source=menu-helpers.bash
source "$NC77_ROOT/tests/scenes/menu-helpers.bash"

grid_selected() { menu_get '.selected'; }

setup() {
  reset_desktop
  menu_open root
  mcheck "Down reaches Apps" cursor_to apps
  vm key ret
  mcheck "Enter on Apps opens the launcher grid" menu_is '.menu == "apps" and .grid != null and .grid.count > 0' 15
  menu_log "groups: $(menu_get '.grid.groups | join(",")')"
  local first
  first=$(grid_selected)
  vm key right
  mcheck "Right moves along the grid" menu_is ".selected != $first"
  vm key down
  mcheck "Down moves a row" menu_is ".selected != $first"
  if [[ $(menu_get '.grid.groups | length') -gt 1 ]]; then
    vm key pgdn
    mcheck "Page Down steps to the next category" menu_is '.grid.group != "all"'
    vm key pgup
    mcheck "Page Up steps back to All" menu_is '.grid.group == "all"'
  fi
  mcheck "the card describes the highlighted app" menu_is '.card != null and (.card.title | length) > 0'
  vm key right
  park_pointer
  menu_report
}
teardown() {
  local before
  before=$(vm_sh 'hyprctl clients -j | jq length')
  type_keys foot
  if menu_is '.grid.count > 0' 5; then
    vm key ret
    mcheck "Enter launches the app and closes the menu" layer_absent omarchy-menu 5
    mcheck "a window opened" wait_for 20 "hyprctl clients -j | jq -e 'length > $before'"
  else
    menu_log "no app matches 'foot' here: $(menu_get '[.rows[].label] | join(",")')"
  fi
  menu_close
  reset_desktop
  menu_log "$menu_failed check(s) failed"
  (( menu_failed == 0 )) || exit 1
}
