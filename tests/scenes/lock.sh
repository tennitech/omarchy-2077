# The stock lock screen under our [lock] tokens and the theme's default
# background (docs/SURFACES.md S13, ADR-005), through upstream's preview
# surface: the real LockView on the omarchy-lock-preview layer, without
# engaging the session lock. Nothing here touches the auth path.
# shellcheck shell=bash disable=SC2034
REF=press-to-continue
SETTLE=2

setup() {
  reset_desktop
  vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'
  vm_sh 'omarchy-shell lock preview >/dev/null'
  layer_present omarchy-lock-preview
}
teardown() {
  vm_sh 'omarchy-shell lock hidePreview >/dev/null 2>&1 || true'
  layer_absent omarchy-lock-preview
  # Evidence for S15: the colours omarchy-theme-set handed the boot splash and
  # the login screen (splash_* in colors.toml). Logged, not checked: the write
  # needs wheel and an ESP, which the test image may lack.
  echo "lock scene: login colours: $(vm_sh 'tr "\n" " " </var/lib/omarchy/login/colors 2>/dev/null || echo none')" >&2
}
