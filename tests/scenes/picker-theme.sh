# The stock theme picker under our [image-picker] tokens (S18).
# shellcheck shell=bash disable=SC2034
REF=select-difficulty-level
SETTLE=3

setup() {
  reset_desktop
  vm_sh 'systemd-run --user --quiet --collect --unit=nc77-picker-scene omarchy-theme-switcher >/dev/null 2>&1'
  layer_present omarchy-image-selector 30
}
teardown() {
  vm key esc
  vm_sh 'systemctl --user stop nc77-picker-scene >/dev/null 2>&1 || true'
  layer_absent omarchy-image-selector
}
