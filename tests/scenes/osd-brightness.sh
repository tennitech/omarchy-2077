# The OSD (nc77.osd, T11) for brightness, against a slider row of the game's
# Sound settings. The VM has no backlight, so the brightness key's command
# (omarchy-brightness-display +5%) has nothing to change; it is run and its
# answer logged, then the OSD gets exactly what that command sends at its end
# (omarchy-osd -i brightness -p N), five times in quick succession, as a held
# key does. Checks: it comes up once and updates in place to the last value;
# the microphone states show a toggle (ON, then OFF); it goes after its hold.
# The capture holds brightness at 60 with no hold.
# shellcheck shell=bash disable=SC2034
REF=sound
CROP=640,890,640,140
REF_CROP=760,290,640,140
SETTLE=1
OSD_SCENE=osd-brightness
# shellcheck source=osd-helpers.bash
source "$NC77_ROOT/tests/scenes/osd-helpers.bash"

setup() {
  reset_desktop
  osd_park_pointer
  osd_ready || true
  vm_sh 'omarchy-shell -q osd close >/dev/null 2>&1 || true'
  osd_say "omarchy-brightness-display +5%: $(vm_sh 'omarchy-brightness-display +5% 2>&1; echo "exit $?"' | tr '\n' ' ')"
  sleep 1.5
  vm_sh 'omarchy-shell -q osd close >/dev/null 2>&1 || true'
  local before n
  before=$(osd_count)
  for n in 40 45 50 55 60; do vm_sh "omarchy-osd -i brightness -p $n"; done
  osd_expect "comes up as" "$(osd_get .topic)/$(osd_get .mode)" brightness/slider
  osd_expect "label" "$(osd_get .label)" Brightness
  osd_expect "ends on the last value" "$(osd_get .shown)" 60
  osd_expect "five updates, one appearance" "$(( $(osd_count) - before ))" 1
  vm_sh 'omarchy-osd -i microphone -m "Microphone on"'
  osd_expect "microphone on shows" "$(osd_get .topic)/$(osd_get .mode)/$(osd_get .shown)" microphone/toggle/ON
  vm_sh 'omarchy-osd -i microphone-muted -m "Microphone muted"'
  osd_expect "microphone muted shows" "$(osd_get .topic)/$(osd_get .mode)/$(osd_get .shown)" microphone/toggle/OFF
  osd_closed_after_hold
  vm_sh 'omarchy-osd -i brightness -p 60 -d 0'
  layer_present omarchy-osd 5 || { osd_say "FAILED  no omarchy-osd layer for the still"; osd_failures=$((osd_failures + 1)); }
  osd_finish
}
teardown() { osd_teardown; }
