# Helpers for the nc77.bar scenes (T05), sourced by tests/scenes/bar*.sh after
# lib.sh. Not a scene itself: tools/shots runs only *.sh.
# shellcheck shell=bash

# The bar's own report: what each screen's bar shows and where (Bar.qml state()).
bar_state() { vm_sh 'omarchy-shell nc77.bar state 2>/dev/null'; }

# jq over the first screen's report.
bar_get() { bar_state | jq -r "(.bars | to_entries | first | .value) | $1"; }

bar_log() { echo "bar scene: $*" >&2; }

# The shell's log in the guest (omarchy-launch-shell runs it under
# systemd-cat -t omarchy-shell), as a function the guest commands below call.
# shellcheck disable=SC2016
shell_log_fn='shell_log() { journalctl --user -b -t omarchy-shell --no-pager 2>/dev/null || journalctl -b -t omarchy-shell --no-pager 2>/dev/null; };' 

# Fails, with what would explain it in the CI log, unless nc77.bar is the
# bar in use and its layer is on screen.
bar_ready() {
  local id
  id=$(vm_sh 'omarchy-shell shell listShellConfig 2>/dev/null | jq -r ".bar.id // \"\""' || true)
  bar_log "shell.json bar.id: '${id}'"
  if [[ $id != nc77.bar ]]; then
    bar_log "nc77.bar is not the bar in use. Plugin as the shell sees it:"
    vm_sh 'omarchy-shell shell listPlugins 2>/dev/null | jq -c ".[] | select(.id == \"nc77.bar\")"; ls -la ~/.config/omarchy/plugins/' >&2 || true
    return 1
  fi
  if ! layer_present nc77-bar 20; then
    bar_log "no nc77-bar layer. Layers:"
    vm_sh 'hyprctl layers -j | jq -c "[.. | objects | select(.namespace?) | .namespace]"' >&2 || true
    bar_log "shell log (nc77 and errors):"
    vm_sh "$shell_log_fn"' shell_log | grep -iE "nc77|qml|error|warn" | tail -n 60' >&2 || true
    return 1
  fi
}

# Prints the bar's state and the shell's QML warnings about our files.
bar_report() {
  bar_log "state: $(bar_state | jq -c . 2>/dev/null || echo unavailable)"
  bar_log "shell log lines about nc77.bar:"
  vm_sh "$shell_log_fn"' shell_log | grep -E "nc77\.bar|plugins/nc77\.bar|nc77-bar" | tail -n 40' >&2 || true
}

# open_on <workspace> <clients after> <class pattern> <command...>: opens an app on a
# workspace. Waits for that app's window, by class, on that workspace, then
# for the count.
open_on() {
  local ws=$1 count=$2 class=$3
  shift 3
  vm_sh "hyprctl dispatch 'hl.dsp.focus({ workspace = $ws })' >/dev/null"
  vm_sh "$* >/dev/null 2>&1 &"
  if ! wait_for 60 "hyprctl clients -j | jq -e --arg c '$class' 'any(.[]; .workspace.id == $ws and (.class | test(\$c; \"i\")))'" ||
    ! wait_for 10 "hyprctl clients -j | jq -e 'length == $count'"; then
    bar_log "windows: $(vm_sh 'hyprctl clients -j | jq -c "[.[] | {class, workspace: .workspace.id}]"')"
    return 1
  fi
}

# Terminal on 1, file manager on 2, terminal on 3: three workspaces occupied.
three_workspaces() {
  open_on 1 1 'alacritty|ghostty|kitty|foot' setsid uwsm-app -- xdg-terminal-exec
  open_on 2 2 'folio|nautilus' omarchy-launch-files
  open_on 3 3 'alacritty|ghostty|kitty|foot' setsid uwsm-app -- xdg-terminal-exec
  sleep 0.5
}

focus_ws() { vm_sh "hyprctl dispatch 'hl.dsp.focus({ workspace = $1 })' >/dev/null"; }

park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }

start_player() {
  stop_player
  vm_sh 'setsid python3 ~/omarchy-2077/tests/scenes/bar-player.py >/tmp/nc77-player.log 2>&1 &'
  wait_for 10 'busctl --user list 2>/dev/null | grep -q org.mpris.MediaPlayer2.nc77scene' ||
    { bar_log "the scene player did not come up:"; vm_sh 'cat /tmp/nc77-player.log' >&2 || true; }
}

# The pattern is bracketed, and alone in its command, so pkill does not match
# the shell that runs it.
stop_player() { vm_sh 'pkill -f "[b]ar-player.py" >/dev/null 2>&1 || true'; }

# The pointer, through QMP: Hyprland puts the cursor where we say, then the
# VM's mouse presses a button there (a real pointer event, as a click is).
qmp_sock=${NC77_VM_STATE:-$HOME/.local/state/omarchy-2077/vm}/qmp.sock

qmp_send() {
  { echo '{"execute":"qmp_capabilities"}'; for c in "$@"; do echo "$c"; done; sleep 0.3; } |
    socat - "UNIX-CONNECT:$qmp_sock" >/dev/null
}

qmp_button() {
  local button=$1
  qmp_send "{\"execute\":\"input-send-event\",\"arguments\":{\"events\":[{\"type\":\"btn\",\"data\":{\"down\":true,\"button\":\"$button\"}}]}}" \
    "{\"execute\":\"input-send-event\",\"arguments\":{\"events\":[{\"type\":\"btn\",\"data\":{\"down\":false,\"button\":\"$button\"}}]}}"
}

# point_at <x> <y>; click_at <x> <y> [left|right|middle|wheel-up|wheel-down]
point_at() { vm_sh "hyprctl dispatch 'hl.dsp.cursor.move({ x = $1, y = $2 })' >/dev/null"; sleep 0.3; }
click_at() { point_at "$1" "$2"; qmp_button "${3:-left}"; sleep 0.5; }

# Checks: each prints PASS or FAIL; bar_checks_failed counts the failures.
bar_checks_failed=0
check() {
  local what=$1
  shift
  if "$@"; then bar_log "PASS $what"; else bar_log "FAIL $what"; bar_checks_failed=$((bar_checks_failed + 1)); fi
}
