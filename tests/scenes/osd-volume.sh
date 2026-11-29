# The OSD (nc77.osd, T11, docs/SURFACES.md S10) for the volume keys, against a
# slider row of the game's Sound settings. A speaker sink is made with
# PipeWire's tools (the VM has no sound card) at 62%; then the volume-up key
# is pressed three times through QMP, as a keyboard would, so the whole path
# runs: Hyprland's binding, the shell's media service or
# omarchy-audio-output-volume, and the "osd" target. Checks: our OSD answers
# that target in place of the built-in; it comes up once and the three
# presses update it in place; it shows the sink's volume; it goes after its
# hold and leaves no layer. The capture holds the same payload with no hold
# (omarchy-osd -d 0). Our card is at the bottom of the screen; the side by
# side puts it beside the reference's Master Volume row.
# shellcheck shell=bash disable=SC2034
REF=sound
CROP=640,890,640,140
REF_CROP=760,290,640,140
SETTLE=1
OSD_SCENE=osd-volume
# shellcheck source=osd-helpers.bash
source "$NC77_ROOT/tests/scenes/osd-helpers.bash"

setup() {
  reset_desktop
  osd_park_pointer
  osd_ready || true
  vm_sh 'omarchy-shell -q osd close >/dev/null 2>&1 || true'
  local before after shows
  if osd_make_sink 0.62; then
    before=$(osd_count)
    vm key volumeup; sleep 0.15
    vm key volumeup; sleep 0.15
    vm key volumeup; sleep 0.4
    after=$(osd_count)
    osd_say "volume after three presses: $(osd_volume)%, report: $(osd_report | jq -c . 2>/dev/null)"
    if [[ $(osd_get .opened) != true ]]; then
      osd_say "FAILED  the volume key did not bring the OSD up; trying the binding's command"
      osd_failures=$((osd_failures + 1))
      vm_sh 'omarchy-audio-output-volume raise' >&2 || true
      sleep 0.4
    fi
    osd_expect "comes up as" "$(osd_get .topic)/$(osd_get .mode)" volume/slider
    osd_expect "label" "$(osd_get .label)" "Master Volume"
    osd_expect "shows the sink's volume" "$(osd_get .value)" "$(osd_volume)"
    osd_expect "three presses, one appearance" "$(( after - before ))" 1
    osd_closed_after_hold
  else
    osd_say "skipped the key checks: no audio sink"
  fi
  shows=$(osd_volume)
  [[ $shows =~ ^[0-9]+$ ]] || shows=77
  vm_sh "omarchy-osd -i volume-high -p $shows -d 0"
  layer_present omarchy-osd 5 || { osd_say "FAILED  no omarchy-osd layer for the still"; osd_failures=$((osd_failures + 1)); }
  osd_finish
}
teardown() { osd_teardown; }
