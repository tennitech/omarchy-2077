# The confirm dialog (NcConfirm, T11, docs/SURFACES.md S11) live over the
# desktop, against confirm-save. No surface asks with it yet, so the kit
# gallery hosts it ({"confirm": {...}}, LiveConfirm.qml). Before the capture
# it checks the dialog's keys and pointer through real input (QMP):
#   - a destructive question opens with the keyboard on CANCEL, a plain one on
#     CONFIRM; Left, Right and Tab move between the two;
#   - Esc cancels, Enter answers with the current button, a click on either
#     button answers with it, a click on the backdrop cancels;
#   - every answer closes the dialog and leaves no layer behind.
# The gallery unloads when the dialog closes, so answers are read from the
# shell's log ("nc77.gallery: confirm <tag> <answer>"). Each check prints
# "confirm-dialog: ok|FAILED ..." to stderr; any FAILED fails the scene after
# the capture. The capture is a destructive question over a terminal, the
# keyboard on CANCEL. Our card is centred on the screen (its top at 447); the
# reference's sits at 299, so the side-by-side crops each at its own card.
# shellcheck shell=bash disable=SC2034
REF=confirm-save
CROP=540,388,840,280
REF_CROP=540,240,840,280
SETTLE=1

failures=0
say() { echo "confirm-dialog: $*" >&2; }
expect() { # expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then say "ok      $1 ($2)"; else say "FAILED  $1: got '$2', wanted '$3'"; failures=$((failures + 1)); fi
}
state() { vm_sh 'omarchy-shell nc77.gallery state 2>/dev/null'; }
field() { state | jq -r "$1" 2>/dev/null || echo unavailable; }
key() { vm key "$1"; sleep 0.3; }
shell_log() { vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null'; }
park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }

qmp_sock=${NC77_VM_STATE:-$HOME/.local/state/omarchy-2077/vm}/qmp.sock
# A left click where the pointer is put: Hyprland moves the cursor, the VM's
# mouse presses there (a real pointer event).
click() {
  vm_sh "hyprctl dispatch 'hl.dsp.cursor.move({ x = $1, y = $2 })' >/dev/null"
  sleep 0.3
  { echo '{"execute":"qmp_capabilities"}'
    echo '{"execute":"input-send-event","arguments":{"events":[{"type":"btn","data":{"down":true,"button":"left"}}]}}'
    sleep 0.1
    echo '{"execute":"input-send-event","arguments":{"events":[{"type":"btn","data":{"down":false,"button":"left"}}]}}'
    sleep 0.3; } | socat - "UNIX-CONNECT:$qmp_sock" >/dev/null
  sleep 0.5
}

# ask <tag> [extra payload json]: opens the dialog and waits for it.
ask() {
  local payload out extra=${2:-}
  [[ -n $extra ]] || extra='{}'
  payload=$(jq -cn --arg tag "$1" --argjson extra "$extra" \
    '{confirm: ({tag: $tag, text: "Replace this layout with the new one?", detail: "The saved layout cannot be brought back.", icon: "storage-card"} + $extra)}')
  out=$(vm_sh "omarchy-shell shell summon nc77.gallery '$payload' 2>&1") || say "summon failed: $out"
  if ! layer_present nc77-gallery 15; then
    say "FAILED  no nc77-gallery layer after summon ($1). Shell log:"
    shell_log | grep -iE "nc77|qml|error|warn" | tail -n 40 | sed 's/^/confirm-dialog: log: /' >&2 || true
    failures=$((failures + 1))
    return 1
  fi
  # The window takes focus once its content is revealed.
  wait_for 5 "omarchy-shell nc77.gallery state | jq -e '.confirm.shown and .confirm.activeFocus'" ||
    say "note: dialog not focused yet: $(state)"
  say "state ($1): $(state | jq -c .confirm 2>/dev/null)"
}

# answered <tag> <answer>: the log has the answer and the layer is gone.
answered() {
  local got
  if layer_absent nc77-gallery 5; then say "ok      $1 closed, no layer left"; else say "FAILED  $1 left its layer up"; failures=$((failures + 1)); fi
  got=$(shell_log | grep -o "nc77.gallery: confirm $1 [a-z]*" | tail -1 | awk '{print $4}')
  expect "$1 answer" "${got:-none}" "$2"
}

open_terminal() {
  vm_sh "hyprctl dispatch 'hl.dsp.focus({ workspace = 1 })' >/dev/null; setsid uwsm-app -- xdg-terminal-exec >/dev/null 2>&1 &"
  wait_for 25 "hyprctl clients -j | jq -e 'length >= 1'" || say "note: no terminal window came up"
  sleep 1
}

setup() {
  reset_desktop
  park_pointer
  open_terminal

  # Keys: default focus, moves, Esc, Enter.
  if ask k1; then
    expect "destructive opens on" "$(field .confirm.focus)" cancel
    key left
    expect "Left moves to" "$(field .confirm.focus)" confirm
    key tab
    expect "Tab moves to" "$(field .confirm.focus)" cancel
    key right
    expect "Right stays on" "$(field .confirm.focus)" cancel
    key esc
    answered k1 canceled
  fi
  if ask k2; then
    key left
    key ret
    answered k2 confirmed
  fi
  if ask k3 '{"kind":"confirm"}'; then
    expect "plain question opens on" "$(field .confirm.focus)" confirm
    key ret
    answered k3 confirmed
  fi
  if ask k4; then
    key ret
    answered k4 canceled
  fi

  # Pointer: each button, then the backdrop.
  local at
  if ask m1; then
    at=$(field '.confirm.cancelAt | "\(.[0]) \(.[1])"')
    say "CANCEL at $at"
    # shellcheck disable=SC2086
    click $at
    answered m1 canceled
  fi
  if ask m2; then
    at=$(field '.confirm.confirmAt | "\(.[0]) \(.[1])"')
    say "CONFIRM at $at"
    # shellcheck disable=SC2086
    click $at
    answered m2 confirmed
  fi
  if ask m3; then
    click 200 900
    answered m3 canceled
  fi
  park_pointer

  # The still.
  ask still || true
  say "card: $(field '.confirm.card | map(tostring) | join(",")')"
  say "shell log lines about the gallery:"
  shell_log | grep -E "nc77\.gallery|plugins/nc77\.gallery|nc77-gallery" | grep -v "nc77.gallery: confirm" | tail -n 20 | sed 's/^/confirm-dialog: log: /' >&2 || true
  say "$failures check(s) failed"
}

teardown() {
  vm_sh 'omarchy-shell shell hide nc77.gallery >/dev/null 2>&1 || true'
  reset_desktop
  (( failures == 0 )) || exit 1
}
