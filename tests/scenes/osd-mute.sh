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
    # Both presses inside one hold (upstream's 1200 ms), the second after the
    # 250 ms bounce window upstream ignores: read the report once per press.
    vm key audiomute; sleep 0.4
    local r1 m1 r2 m2
    r1=$(osd_report); m1=$(osd_muted)
    vm key audiomute; sleep 0.4
    r2=$(osd_report); m2=$(osd_muted)
    osd_say "after mute: $r1"
    osd_say "after unmute: $r2"
    osd_expect "the sink is muted" "$m1" true
    osd_expect "muted shows" "$(jq -r '"\(.topic)/\(.mode)/\(.shown)"' <<<"$r1" 2>/dev/null)" volume/toggle/OFF
    osd_expect "the sink is unmuted" "$m2" false
    osd_expect "unmuted shows" "$(jq -r '"\(.topic)/\(.mode)"' <<<"$r2" 2>/dev/null)" volume/slider
    local n
    n=$(jq -r '.appearances' <<<"$r2" 2>/dev/null || true)
    [[ $n =~ ^[0-9]+$ ]] || n=-1000
    osd_expect "both presses, one appearance" "$(( n - before ))" 1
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
