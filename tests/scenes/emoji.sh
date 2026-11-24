# The stock emoji picker under our [menu] tokens (S18).
# shellcheck shell=bash disable=SC2034
REF=select-difficulty-level
SETTLE=1.5

setup() {
  reset_desktop
  vm_sh 'omarchy-shell shell summon omarchy.emojis "{}" >/dev/null'
  layer_present omarchy-emojis
}
teardown() {
  vm_sh 'omarchy-shell shell hide omarchy.emojis >/dev/null 2>&1 || true'
  layer_absent omarchy-emojis
}
