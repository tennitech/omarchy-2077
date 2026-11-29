# Helpers for the nc77.toasts scenes (T10), sourced by tests/scenes/toast-*.sh
# after lib.sh. Not a scene itself: tools/shots runs only *.sh.
#
# Notifications are sent over D-Bus inside the VM (toast-notify.bash), with
# the urgency, category, hints and actions a real sender uses. The plugin
# keeps upstream's IPC target "notifications" and adds report(), which says
# what each card shows (its template, its texts as drawn) and where it is.
# Every check prints "<scene>: ok|FAILED ..." to stderr; toast_finish fails
# the scene after its capture if any did.
# shellcheck shell=bash

toast_failures=0
toast_say() { echo "${TOAST_SCENE:-toast}: $*" >&2; }
toast_fail() { toast_say "FAILED  $*"; toast_failures=$((toast_failures + 1)); }
toast_expect() { # toast_expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then toast_say "ok      $1 ($2)"; else toast_fail "$1: got '$2', wanted '$3'"; fi
}
toast_true() { # toast_true <what> <jq filter over the report that must give true>
  local got
  got=$(toast_get "$2")
  if [[ $got == true ]]; then toast_say "ok      $1"; else toast_fail "$1 ($2 gave '$got'; report: $(toast_report | jq -c . 2>/dev/null))"; fi
}

toast_report() { vm_sh 'omarchy-shell notifications report 2>/dev/null'; }
toast_get() { toast_report | jq -r "$1" 2>/dev/null || echo unavailable; }

# Sends one notification; prints its id. Arguments as toast-notify.bash takes them.
toast_send() {
  local q
  q=$(printf '%q ' "$@")
  vm_sh "bash ~/omarchy-2077/tests/scenes/toast-notify.bash $q"
}

toast_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -E "nc77\.toasts|notifications|Toast\.qml|Service\.qml" | tail -n 30 | sed "s/^/${TOAST_SCENE:-toast}: log: /" >&2 || true
}

# Fails, with what would explain it, unless nc77.toasts answers the
# "notifications" target in place of the built-in.
toast_ready() {
  toast_say "plugins: $(vm_sh 'omarchy-shell shell listPlugins 2>/dev/null | jq -c "[.[] | select(.id == \"nc77.toasts\" or .id == \"omarchy.notifications\") | {id, enabled}]"' || echo unavailable)"
  if wait_for 20 'omarchy-shell notifications report 2>/dev/null | jq -e ".plugin == \"nc77.toasts\""' &&
     wait_for 10 'busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.Notifications GetServerInformation'; then
    toast_say "ok      the notifications target and the bus name are nc77.toasts'"
  else
    toast_fail "the notifications target is not nc77.toasts (ping: $(vm_sh 'omarchy-shell notifications ping 2>&1' || true))"
    toast_log
    return 1
  fi
}

# The pointer, through QMP as bar-helpers.bash does it: Hyprland puts the
# cursor where we say, then the VM's mouse presses a button there.
toast_qmp() {
  { echo '{"execute":"qmp_capabilities"}'; for c in "$@"; do echo "$c"; done; sleep 0.3; } |
    socat - "UNIX-CONNECT:${NC77_VM_STATE:-$HOME/.local/state/omarchy-2077/vm}/qmp.sock" >/dev/null
}
toast_click() { # toast_click <x> <y> [left|right|middle]
  local b=${3:-left}
  vm_sh "hyprctl dispatch 'hl.dsp.cursor.move({ x = $1, y = $2 })' >/dev/null"
  sleep 0.3
  toast_qmp "{\"execute\":\"input-send-event\",\"arguments\":{\"events\":[{\"type\":\"btn\",\"data\":{\"down\":true,\"button\":\"$b\"}}]}}" \
    "{\"execute\":\"input-send-event\",\"arguments\":{\"events\":[{\"type\":\"btn\",\"data\":{\"down\":false,\"button\":\"$b\"}}]}}"
  sleep 0.5
}

toast_park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }

# Waits until the stack holds n cards.
toast_wait_count() { wait_for "${2:-10}" "[[ \$(omarchy-shell notifications report 2>/dev/null | jq -r '.cards | length') == $1 ]]" || true; }

# Checks the newest card's template and that it sits top-right, under the
# bar, inside the screen.
toast_check_card() { # toast_check_card <template>
  toast_expect "template" "$(toast_get '.cards[0].template')" "$1"
  local bar w
  # The bar's exclusive zone: what Hyprland keeps free at the top.
  bar=$(vm_sh 'hyprctl monitors -j | jq ".[0].reserved[1]"' 2>/dev/null || echo 0)
  w=$(vm_sh 'hyprctl monitors -j | jq ".[0].width"' 2>/dev/null || echo 1920)
  toast_say "reserved at the top: $bar, screen width: $w, card: $(toast_get '.cards[0].rect | @csv')"
  toast_true "under the bar" ".cards[0].rect[1] >= ${bar:-0}"
  toast_true "at the right, inside the screen" ".cards[0].rect[0] + .cards[0].rect[2] <= ${w:-1920} and .cards[0].rect[0] + .cards[0].rect[2] >= ${w:-1920} - 40"
  toast_true "the card is the token width (460)" ".cards[0].rect[2] == 460"
}

# Runs the JS unit tests on the host: upstream's notification logic against
# our clone, and our own (template choice, stack, literal markup).
toast_unit_tests() {
  if ! command -v node >/dev/null; then toast_fail "node is not installed on the host: the JS tests did not run"; return; fi
  local out
  if out=$(node "$NC77_ROOT/tests/scenes/toast-upstream/logic.cjs" 2>&1); then toast_say "ok      upstream's notification logic ($out)"; else toast_fail "upstream's notification logic: $out"; fi
  if out=$(node "$NC77_ROOT/tests/scenes/toast-logic.cjs" 2>&1); then toast_say "ok      toast logic ($out)"; else toast_fail "toast logic: $out"; fi
}

toast_finish() {
  toast_say "report: $(toast_report | jq -c . 2>/dev/null || echo unavailable)"
  toast_log
  toast_say "$toast_failures check(s) failed"
}

toast_teardown() {
  vm_sh 'omarchy-shell -q notifications dismissAll >/dev/null 2>&1 || true'
  (( toast_failures == 0 )) || exit 1
}
