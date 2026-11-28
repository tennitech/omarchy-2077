# The OSD (nc77.osd, T11) for the mute key, against the game's Sound settings
# (an OFF toggle). A speaker sink at 62%, unmuted; the mute key is pressed
# through QMP. Checks: the sink is muted and the card shows the toggle on OFF
# under MASTER VOLUME; a second press unmutes and shows the slider again, in
# place. The capture holds the muted payload with no hold.
# shellcheck shell=bash disable=SC2034
REF=sound
CROP=640,890,640,140
REF_CROP=760,600,640,140
SETTLE=1
OSD_SCENE=osd-mute
# shellcheck source=osd-helpers.bash
source "$NC77_ROOT/tests/scenes/osd-helpers.bash"

setup() {
  reset_desktop
  osd_park_pointer
  osd_ready || true
  vm_sh 'omarchy-shell -q osd close >/dev/null 2>&1 || true'
  local before
  if osd_make_sink 0.62; then
    before=$(osd_count)
    vm key audiomute; sleep 0.5
    osd_say "after mute: muted $(osd_muted), report: $(osd_report | jq -c . 2>/dev/null)"
    osd_expect "the sink is muted" "$(osd_muted)" true
    osd_expect "muted shows" "$(osd_get .topic)/$(osd_get .mode)/$(osd_get .shown)" volume/toggle/OFF
    # Bounced mute keys are ignored for 250 ms upstream.
    sleep 0.4
    vm key audiomute; sleep 0.5
    osd_expect "the sink is unmuted" "$(osd_muted)" false
    osd_expect "unmuted shows" "$(osd_get .topic)/$(osd_get .mode)" volume/slider
    osd_expect "both presses, one appearance" "$(( $(osd_count) - before ))" 1
  else
    osd_say "skipped the key checks: no audio sink"
  fi
  vm_sh 'omarchy-osd -i volume-muted -p 62 -d 0'
  layer_present omarchy-osd 5 || { osd_say "FAILED  no omarchy-osd layer for the still"; osd_failures=$((osd_failures + 1)); }
  osd_expect "the still shows" "$(osd_get .mode)/$(osd_get .shown)" toggle/OFF
  osd_finish
}
teardown() {
  vm_sh 'wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 >/dev/null 2>&1 || true'
  osd_teardown
}
