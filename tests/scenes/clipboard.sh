# The stock clipboard manager under our [menu] tokens (S18), with three entries.
# shellcheck shell=bash disable=SC2034
REF=select-difficulty-level
SETTLE=1.5

setup() {
  reset_desktop
  vm_sh 'for t in "first clipboard entry" "https://omarchy.org" "third clipboard entry"; do printf %s "$t" | wl-copy >/dev/null 2>&1; sleep 0.4; done'
  vm_sh 'omarchy-shell shell summon omarchy.clipboard "{}" >/dev/null'
  layer_present omarchy-clipboard
}
teardown() {
  vm_sh 'omarchy-shell shell hide omarchy.clipboard >/dev/null 2>&1 || true'
  layer_absent omarchy-clipboard
}
