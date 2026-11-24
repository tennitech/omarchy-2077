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
}
