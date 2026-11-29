# Helpers for scene scripts (sourced by tools/shots, host side).
# A scene defines REF (reference screenshot name, without .png), optional CROP,
# REF_CROP, ZOOM (x,y,w,h), SETTLE (seconds before capture, default 1), and
# the functions setup, teardown and optionally action (the transition that
# `tools/shots motion` records; defaults to setup).
# shellcheck shell=bash

vm() { "$NC77_ROOT/tools/vm" "$@"; }
vm_sh() { "$NC77_ROOT/tools/vm" sh "$@"; }

# wait_for <seconds> '<guest command that succeeds when ready>'
wait_for() {
  local secs=$1 cond=$2
  vm_sh "for _ in \$(seq $(( secs * 10 ))); do ($cond) >/dev/null 2>&1 && exit 0; sleep 0.1; done; exit 1" ||
    { echo "scene: timed out waiting for: $cond" >&2; return 1; }
}

# The shell answers IPC: three pings in a row (a starting or reloading shell
# answers one, then drops calls while its plugins load). tools/shots waits
# for this before every scene; a scene waits again after anything that makes
# the shell restart or reload its plugins.
shell_ready() {
  vm_sh "n=0; while (( SECONDS < ${1:-60} )); do
      if omarchy-shell shell ping >/dev/null 2>&1; then n=\$((n+1)); (( n >= 3 )) && exit 0; else n=0; fi; sleep 0.1
    done; exit 1" || { echo "scene: the shell did not answer three pings in a row within ${1:-60} s" >&2; return 1; }
}

# Layer-shell namespace present / absent (as upstream's acceptance helpers check).
layer_present() { wait_for "${2:-15}" "hyprctl layers -j | jq -e --arg n '$1' '[.. | objects | select(.namespace? == \$n)] | length > 0'"; }
layer_absent() { wait_for "${2:-15}" "! hyprctl layers -j | jq -e --arg n '$1' '[.. | objects | select(.namespace? == \$n)] | length > 0'"; }

# Empty workspace 1, no windows, no menus, no notifications.
reset_desktop() {
  vm_sh 'omarchy-shell shell hide omarchy.menu >/dev/null 2>&1 || true
    omarchy-shell notifications dismissAll >/dev/null 2>&1 || true
    hyprctl clients -j | jq -r ".[].address" | while read -r a; do hyprctl dispatch "hl.dsp.window.close({ window = \"address:$a\" })" >/dev/null 2>&1; done
    hyprctl dispatch "hl.dsp.focus({ workspace = 1 })" >/dev/null 2>&1 || true
    true'
  # A close is asked for, not done: a window still closing would be counted
  # by the next scene's waits.
  wait_for 15 'hyprctl clients -j | jq -e "length == 0"' ||
    echo "scene: windows still open after reset: $(vm_sh 'hyprctl clients -j | jq -c "[.[] | {class, workspace: .workspace.id}]"')" >&2
}
