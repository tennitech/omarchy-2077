# The session menu's question (T11, NcConfirm) against confirm-save. Before
# the capture it checks, through real input (QMP keys and pointer), for each
# of RESTART, SHUT DOWN and LOG OUT:
#   - Enter on the row opens the dialog with the keyboard on CANCEL;
#   - Esc, and Enter on CANCEL, cancel: the dialog goes, the session menu
#     stays open on the same row and takes the keys again (the game's pause
#     menu returns to itself when a question is backed out of), and nothing
#     is issued;
#   - Left, Enter confirms: the menu closes, leaves no layer, and the row's
#     command, exactly the System menu's, is issued.
# Then by pointer: a click on RESTART asks, a click on CANCEL returns, a
# click on the backdrop returns, a click on CONFIRM issues.
# Nothing is run for real: the test hook (power-helpers.bash) records each
# command instead. The capture is SHUT DOWN's question, the keyboard on
# CANCEL. The card sits where confirm-save has it (620,299), so both sides
# are cropped alike.
# shellcheck shell=bash disable=SC2034
REF=confirm-save
CROP=540,240,840,280
REF_CROP=540,240,840,280
SETTLE=1.5
# shellcheck source=power-helpers.bash
source "$NC77_ROOT/tests/scenes/power-helpers.bash"

# ask <row>: opens the menu, puts the cursor on the row, Enter.
ask() {
  power_open || return 1
  power_cursor_to "$1" || return 1
  vm key ret
  power_is '.confirm.shown and .confirm.activeFocus' 5
}

# back_in_menu <row>: no dialog, the menu still up on that row, keys to it.
back_in_menu() {
  power_is ".confirm.shown == false and .opened and .asking == \"\" and .cursor == $(power_row "$1") and .focus == \"menu\"" 5 &&
    layer_present nc77-power 2
}

setup() {
  local id entry act at
  reset_desktop
  park_pointer
  power_hook_on

  for id in restart shutdown logout; do
    case $id in restart) entry=system.reboot ;; *) entry=system.$id ;; esac
    act=$(upstream_action "$entry")

    if ask "$id"; then
      pcheck "$id asks, on CANCEL" power_is '.confirm.focus == "cancel" and .asking != ""' 2
      power_log "$id asks: $(power_get .confirm.text)"
      vm key esc
      pcheck "Esc cancels $id and returns to the menu on it" back_in_menu "$id"
      pcheck "Esc issued nothing" nothing_issued
      vm key ret
      pcheck "Enter asks again" power_is '.confirm.shown and .confirm.focus == "cancel"' 5
      vm key ret
      pcheck "Enter on CANCEL cancels $id and returns" back_in_menu "$id"
      pcheck "CANCEL issued nothing" nothing_issued
      vm key up
      vm key down
      pcheck "the menu has the keys again" power_is ".cursor == $(power_row "$id")"
      vm key ret
      power_is '.confirm.shown' 5 || true
      vm key left
      pcheck "Left moves to CONFIRM" power_is '.confirm.focus == "confirm"'
      vm key ret
      pcheck "CONFIRM closes the menu and leaves no layer" layer_absent nc77-power 5
      pcheck "$id issued '$act'" issued "$act"
      power_clear_issued
    else
      power_log "FAIL $id did not ask. State: $(power_state | jq -c . 2>/dev/null)"
      power_failed=$((power_failed + 1))
      power_close
    fi
  done

  # Pointer.
  act=$(upstream_action system.reboot)
  power_open || true
  at=$(power_row_xy restart)
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at
  pcheck "a click on RESTART asks" power_is '.confirm.shown and .confirm.focus == "cancel"' 5
  at=$(power_get '.confirm.cancelAt | "\(.[0]) \(.[1])"')
  # shellcheck disable=SC2086
  click_at $at
  pcheck "a click on CANCEL returns to the menu" power_is '.confirm.shown == false and .opened' 5
  pcheck "CANCEL issued nothing" nothing_issued
  at=$(power_row_xy restart)
  # shellcheck disable=SC2086
  click_at $at
  power_is '.confirm.shown' 5 || true
  click_at 200 900
  pcheck "a click on the backdrop returns to the menu" power_is '.confirm.shown == false and .opened' 5
  pcheck "the backdrop issued nothing" nothing_issued
  # shellcheck disable=SC2086
  click_at $at
  power_is '.confirm.shown' 5 || true
  at=$(power_get '.confirm.confirmAt | "\(.[0]) \(.[1])"')
  # shellcheck disable=SC2086
  click_at $at
  pcheck "a click on CONFIRM closes the menu and leaves no layer" layer_absent nc77-power 5
  pcheck "RESTART by pointer issued '$act'" issued "$act"
  power_clear_issued
  park_pointer

  # The still: SHUT DOWN's question.
  ask shutdown || power_failed=$((power_failed + 1))
  park_pointer
  power_log "dialog: $(power_get '.confirm | {text, focus, card}' | jq -c . 2>/dev/null)"
  power_shell_log
  power_log "$power_failed check(s) failed"
}

teardown() {
  power_close
  pcheck "closing from the question issued nothing" nothing_issued
  power_hook_off
  reset_desktop
  (( power_failed == 0 )) || exit 1
}
