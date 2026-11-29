# The success toast (nc77.toasts, T10) against the game's LEVEL UP banner: a
# solid cyanSoft banner with dark caps text and a small chevron. Checks: a
# low-urgency notification with a success mark (the transfer.complete
# category, or the "success" hint) is a success banner; one without it stays
# an info card; its text is what was sent.
# shellcheck shell=bash disable=SC2034
REF=level-up
CROP=1380,20,540,120
REF_CROP=760,40,540,120
SETTLE=1
TOAST_SCENE=toast-success
# shellcheck source=toast-helpers.bash
source "$NC77_ROOT/tests/scenes/toast-helpers.bash"

setup() {
  reset_desktop
  toast_park_pointer
  toast_ready || true
  toast_send -a Backup -u 0 -t 0 "Nightly backup" >/dev/null
  toast_wait_count 1
  toast_expect "low urgency without a success mark" "$(toast_get '.cards[0].template')" info
  vm_sh 'omarchy-shell -q notifications dismissAll >/dev/null 2>&1 || true'
  toast_wait_count 0
  toast_send -a Backup -u 0 -t 0 -H success b true "Backup complete" >/dev/null
  toast_wait_count 1
  toast_expect "with the success hint" "$(toast_get '.cards[0].template')" success
  vm_sh 'omarchy-shell -q notifications dismissAll >/dev/null 2>&1 || true'
  toast_wait_count 0
  toast_send -a Backup -u 0 -c transfer.complete -t 0 "Backup complete" "1204 files" >/dev/null
  toast_wait_count 1
  toast_check_card success
  toast_expect "title" "$(toast_get '.cards[0].title')" "Backup complete"
  toast_expect "detail" "$(toast_get '.cards[0].body')" "1204 files"
  toast_finish
}
teardown() { toast_teardown; }
