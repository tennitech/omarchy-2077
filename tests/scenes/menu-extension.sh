# A user menu extension (T06): an entry added to
# ~/.config/omarchy/extensions/omarchy-menu.jsonc shows on the root list
# without a restart and runs its action from there, as in the stock menu. The
# user's own file is put back afterwards. The capture is the root list with
# the added row selected.
# shellcheck shell=bash disable=SC2034
REF=main-menu
SETTLE=1.5
# shellcheck source=menu-helpers.bash
source "$NC77_ROOT/tests/scenes/menu-helpers.bash"

# Expanded by the guest's shell, not here.
# shellcheck disable=SC2088
ext='~/.config/omarchy/extensions/omarchy-menu.jsonc'

setup() {
  reset_desktop
  vm_sh "rm -f /tmp/nc77-ext-ran; mkdir -p ~/.config/omarchy/extensions
    [[ -e $ext ]] && cp $ext /tmp/nc77-ext-backup.jsonc
    printf '%s\n' '{' '  \"nc77-scene\": {\"label\":\"Scene Check\",\"action\":\"touch /tmp/nc77-ext-ran\"}' '}' > $ext"
  menu_open root
  mcheck "the extension's row is on the root list" menu_is 'any(.rows[]; .id == "nc77-scene")' 10
  mcheck "Down reaches it" cursor_to nc77-scene
  park_pointer
  menu_report
}
teardown() {
  vm key ret
  mcheck "Enter runs the extension's action" wait_for 10 'test -e /tmp/nc77-ext-ran'
  menu_close
  vm_sh "if [[ -e /tmp/nc77-ext-backup.jsonc ]]; then mv /tmp/nc77-ext-backup.jsonc $ext; else rm -f $ext; fi; rm -f /tmp/nc77-ext-ran"
  menu_log "$menu_failed check(s) failed"
  (( menu_failed == 0 )) || exit 1
}
