# The stock polkit prompt under our [polkit] tokens (S14). The prompt is
# cancelled in teardown; nothing is authorised.
# shellcheck shell=bash disable=SC2034
REF=confirm-save
SETTLE=1.5

setup() {
  reset_desktop
  vm_sh 'systemd-run --user --quiet --collect --unit=nc77-polkit-scene pkexec true >/dev/null 2>&1'
  layer_present omarchy-polkit
}
teardown() {
  vm key esc
  vm_sh 'systemctl --user stop nc77-polkit-scene >/dev/null 2>&1 || true'
  layer_absent omarchy-polkit
}
