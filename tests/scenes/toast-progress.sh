# The progress toast (nc77.toasts, T10): the info card with NcProgress and its
# percent, for a notification with a "value" hint (the bar under level-up's
# banner). Checks: a value hint makes a progress card showing that percent;
# an update through replaces_id changes the same card in place (upstream's
# slot reuse), so there is still one card, now at the new value.
# shellcheck shell=bash disable=SC2034
REF=level-up
CROP=1380,20,540,160
REF_CROP=760,40,540,160
SETTLE=1
TOAST_SCENE=toast-progress
# shellcheck source=toast-helpers.bash
source "$NC77_ROOT/tests/scenes/toast-helpers.bash"

setup() {
  reset_desktop
  toast_park_pointer
  toast_ready || true
  local id
  id=$(toast_send -a Downloads -u 1 -t 0 -H value i 35 "Downloading" "archlinux-x86_64.iso")
  toast_wait_count 1
  toast_check_card progress
  toast_expect "percent" "$(toast_get '.cards[0].percent')" 35
  if [[ $id =~ ^[0-9]+$ ]]; then
    toast_send -a Downloads -u 1 -t 0 -r "$id" -H value i 62 "Downloading" "archlinux-x86_64.iso" >/dev/null
    sleep 1
    toast_expect "updated in place: one card" "$(toast_get '.cards | length')" 1
    toast_expect "at the new value" "$(toast_get '.cards[0].percent')" 62
  else
    toast_fail "no notification id came back: '$id'"
  fi
  toast_finish
}
teardown() { toast_teardown; }
