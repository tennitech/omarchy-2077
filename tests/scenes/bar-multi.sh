# The bar on two outputs (T05): a second, headless output joins at the right;
# each gets its own bar for its own workspaces. The capture is both outputs
# side by side; the crop shows the top of both.
# shellcheck shell=bash disable=SC2034
REF=inventory
CROP=0,0,3840,96
REF_CROP=0,25,1920,96
SETTLE=2
# shellcheck source=bar-helpers.bash
source "$NC77_ROOT/tests/scenes/bar-helpers.bash"

bars_on_outputs() {
  local n
  n=$(vm_sh 'hyprctl layers -j | jq "[to_entries[] | select([.value.levels[][]? | select(.namespace == \"nc77-bar\")] | length > 0)] | length"')
  bar_log "outputs with an nc77-bar layer: $n"
  (( n >= 2 ))
}

setup() {
  reset_desktop
  bar_ready
  vm_sh 'hyprctl output create headless NC77-2 >/dev/null'
  wait_for 15 'hyprctl monitors -j | jq -e "length == 2"' || { bar_log "no second output:"; vm_sh 'hyprctl monitors -j | jq -c "[.[] | {name, width, height, x}]"' >&2; }
  vm_sh "out=\$(hyprctl monitors -j | jq -r '.[] | select(.name | startswith(\"NC77\")) | .name')
    hyprctl eval \"hl.monitor({ output = \\\"\$out\\\", mode = \\\"1920x1080@60\\\", position = \\\"1920x0\\\", scale = 1 })\" >/dev/null 2>&1 || true"
  sleep 1
  vm_sh 'hyprctl monitors -j | jq -c "[.[] | {name, width, height, x, ws: .activeWorkspace.id}]"' >&2
  open_on 1 1 'alacritty|ghostty|kitty|foot' setsid uwsm-app -- xdg-terminal-exec
  vm_sh "hyprctl dispatch 'hl.dsp.focus({ monitor = \"NC77-2\" })' >/dev/null 2>&1 || true"
  check "each output has its bar" bars_on_outputs
  park_pointer
  bar_report
}
teardown() {
  vm_sh 'hyprctl output remove NC77-2 >/dev/null 2>&1 || true'
  reset_desktop
  (( bar_checks_failed == 0 )) || exit 1
}
