# Stock Omarchy menu (Super+Space), root list.
# shellcheck shell=bash disable=SC2034
REF=main-menu
SETTLE=1.5

setup() {
  reset_desktop
  vm_sh 'omarchy-shell shell summon omarchy.menu "{\"menu\":\"root\"}" >/dev/null'
  layer_present omarchy-menu
}
action() { vm key meta_l-spc; layer_present omarchy-menu; }
teardown() {
  vm_sh 'omarchy-shell shell hide omarchy.menu >/dev/null 2>&1 || true'
  layer_absent omarchy-menu
}
