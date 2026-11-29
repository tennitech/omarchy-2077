# The critical toast (nc77.toasts, T10) against the game's ATTENTION card: red
# glass with a hazard-striped lip, the ATTENTION strip, the title on a solid
# red band and the body under it. Checks: a critical notification is a
# critical card; it is still there after a normal card's 8 s would be up
# (upstream: critical waits for you); the strip, title and body are as
# sent; right-click dismisses it (upstream's click routing).
# shellcheck shell=bash disable=SC2034
REF=attention
CROP=1380,20,540,280
REF_CROP=680,330,540,280
SETTLE=1
TOAST_SCENE=toast-critical
# shellcheck source=toast-helpers.bash
source "$NC77_ROOT/tests/scenes/toast-helpers.bash"

setup() {
  reset_desktop
  toast_park_pointer
  toast_ready || true
  toast_send -a "Disk Monitor" -u 2 -A free "Free space" -A open "Open files" \
    "Disk almost full" "The root partition is 96% full. Free some space to keep the system running." >/dev/null
  toast_wait_count 1
  toast_check_card critical
  toast_expect "strip" "$(toast_get '.cards[0].category')" "Attention"
  toast_expect "title" "$(toast_get '.cards[0].title')" "Disk almost full"
  sleep 9
  toast_expect "still there after 9 s" "$(toast_get '.cards | length')" 1
  # A right-click on the card's body, away from its buttons, dismisses it.
  local x y
  x=$(toast_get '.cards[0].rect[0] + 200'); y=$(toast_get '.cards[0].rect[1] + 60')
  if [[ $x =~ ^[0-9]+$ && $y =~ ^[0-9]+$ ]]; then
    toast_click "$x" "$y" right
    toast_wait_count 0 3
    toast_expect "a right-click dismisses it" "$(toast_get '.cards | length')" 0
  else
    toast_fail "no card to click"
  fi
  vm_sh 'omarchy-shell -q notifications dismissAll >/dev/null 2>&1 || true'
  toast_wait_count 0
  toast_park_pointer
  toast_send -a "Disk Monitor" -u 2 -A free "Free space" -A open "Open files" \
    "Disk almost full" "The root partition is 96% full. Free some space to keep the system running." >/dev/null
  toast_wait_count 1
  toast_finish
}
teardown() { toast_teardown; }
