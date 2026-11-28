# The kit gallery's Motion page (T20): every kit motion component replaying
# on a loop. Made for recording: MOTION_SECS=6 tools/shots motion gallery-motion
# (the first replay starts about 0.3 s after the page opens and repeats every
# 2.6 s). As a still it is only a smoke test that the page loads: REF is the
# screen the menu-row motion comes from, not a match for the page.
# shellcheck shell=bash disable=SC2034
REF=main-menu
SETTLE=1.5

# The page's number is its line in pages.tsv, so pages added before it
# do not break the scene.
motion_page() { grep -n -x 'motion' "$NC77_ROOT/shell/plugins/nc77.gallery/pages.tsv" | cut -d: -f1; }

summon_motion() {
  vm_sh "omarchy-shell shell summon nc77.gallery '{\"page\":$(motion_page)}' >/dev/null"
  layer_present nc77-gallery
}

setup() {
  reset_desktop
  vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'
  summon_motion
}
# Opened fresh, so the recording starts with the page's first replay.
action() {
  vm_sh 'omarchy-shell shell hide nc77.gallery >/dev/null 2>&1 || true'
  sleep 0.5
  setup
}
teardown() {
  vm_sh 'omarchy-shell shell hide nc77.gallery >/dev/null 2>&1 || true'
}
