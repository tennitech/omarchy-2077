# The stock Omarchy menu under our [menu] tokens, third item selected (S04's
# safe-mode look; T06 replaces the menu itself).
# shellcheck shell=bash disable=SC2034
REF=main-menu
SETTLE=1.5

setup() {
  reset_desktop
  vm_sh 'omarchy-shell shell summon omarchy.menu "{\"menu\":\"root\"}" >/dev/null'
  layer_present omarchy-menu
  vm key down; vm key down; vm key down
}
teardown() {
  vm_sh 'omarchy-shell shell hide omarchy.menu >/dev/null 2>&1 || true'
  layer_absent omarchy-menu
}
