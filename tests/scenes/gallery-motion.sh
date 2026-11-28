# The kit gallery's Motion page (T20): every kit motion component replaying
# on a loop (first replay 0.3 s after the page is shown, then every 2.6 s).
# Made for recording: MOTION_SECS=8 tools/shots motion gallery-motion.
#
# The VM renders on the CPU, so Omarchy turns Hyprland's animations off for
# the session (bin/omarchy-hyprland-software-rendering; a VM install also sets
# the no-animations toggle), and the shell's Style.duration() then returns 0:
# the page sits in its end states. For the recording, action turns them on
# the way Appearance does (omarchy-toggle-animations on) and teardown puts the
# two toggle files back as they were (omarchy-hyprland-toggle reloads). The still (setup) leaves
# animations as they are, so it shows the end states.
#
# As a still it is only a smoke test that the page loads: REF is the screen
# the menu-row motion comes from, not a match for the page.
# shellcheck shell=bash disable=SC2034
REF=main-menu
SETTLE=1.5

# Guest-side record of the toggles before action changed them.
SAVED=/tmp/nc77-motion-toggles

# The page's number is its line in pages.tsv, so pages added before it
# do not break the scene.
motion_page() { grep -n -x 'motion' "$NC77_ROOT/shell/plugins/nc77.gallery/pages.tsv" | cut -d: -f1; }

summon_motion() {
  vm_sh "omarchy-shell shell summon nc77.gallery '{\"page\":$(motion_page)}' >/dev/null"
  layer_present nc77-gallery
}

park_pointer() {
  vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'
}

animations_on() {
  vm_sh "if omarchy-hyprland-animations-off; then
      t=\$HOME/.local/state/omarchy/toggles
      { [[ -e \$t/animations-without-gpu ]] && echo gpu; [[ -e \$t/hypr/no-animations.lua ]] && echo flag; true; } >$SAVED.tmp
      mv $SAVED.tmp $SAVED
      omarchy-toggle-animations on >/dev/null 2>&1
    fi"
  wait_for 15 "hyprctl -j getoption animations:enabled | jq -e '.bool == true'"
  # The toggle announces itself; keep the toast out of the recording.
  sleep 1
  vm_sh 'omarchy-shell notifications dismissAll >/dev/null 2>&1 || true'
}

animations_restore() {
  vm_sh "[[ -e $SAVED ]] || exit 0
    t=\$HOME/.local/state/omarchy/toggles
    if grep -qx gpu $SAVED; then mkdir -p \$t && touch \$t/animations-without-gpu; else rm -f \$t/animations-without-gpu; fi
    if grep -qx flag $SAVED; then omarchy-hyprland-toggle no-animations on; else omarchy-hyprland-toggle no-animations off; fi
    rm -f $SAVED
    sleep 1
    omarchy-shell notifications dismissAll >/dev/null 2>&1 || true"
}

setup() {
  reset_desktop
  park_pointer
  summon_motion
}
# The page's own loop does the replaying, so the recording only needs the
# page up: no hide and re-summon. With animations on before the page is
# shown, the loop starts as soon as it is.
action() {
  animations_on
  park_pointer
  summon_motion
  # The page is mapped before it is first painted; the recording's
  # MOTION_SECS start after this.
  sleep 1
}
teardown() {
  vm_sh 'omarchy-shell shell hide nc77.gallery >/dev/null 2>&1 || true'
  animations_restore
}
