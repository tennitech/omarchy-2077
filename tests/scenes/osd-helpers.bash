# Helpers for the nc77.osd scenes (T11), sourced by tests/scenes/osd-*.sh after
# lib.sh. Not a scene itself: tools/shots runs only *.sh.
#
# The OSD keeps upstream's IPC target "osd" (show, close, state, ping) and adds
# report(), which says what the card shows. Every check prints
# "<scene>: ok|FAILED ..." to stderr; osd_finish fails the scene after its
# capture if any did.
# shellcheck shell=bash

osd_failures=0
osd_say() { echo "${OSD_SCENE:-osd}: $*" >&2; }
osd_expect() { # osd_expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then osd_say "ok      $1 ($2)"; else osd_say "FAILED  $1: got '$2', wanted '$3'"; osd_failures=$((osd_failures + 1)); fi
}
osd_report() { vm_sh 'omarchy-shell osd report 2>/dev/null'; }
osd_get() { osd_report | jq -r "$1" 2>/dev/null || echo unavailable; }
# Times the OSD has come up, or -1000 when it does not say (so a difference
# of two readings cannot pass by accident).
osd_count() { local v; v=$(osd_get .appearances); [[ $v =~ ^[0-9]+$ ]] && echo "$v" || echo -1000; }
osd_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -E "nc77\.osd|plugins/nc77\.osd|omarchy-osd|osd" | tail -n 30 | sed "s/^/${OSD_SCENE:-osd}: log: /" >&2 || true
}

# Fails, with what would explain it, unless nc77.osd answers the "osd" target
# in place of the built-in.
osd_ready() {
  osd_say "plugins: $(vm_sh 'omarchy-shell shell listPlugins 2>/dev/null | jq -c "[.[] | select(.id == \"nc77.osd\" or .id == \"omarchy.osd\") | {id, enabled}]"' || echo unavailable)"
  osd_say "disabledPlugins: $(vm_sh 'omarchy-shell shell listShellConfig 2>/dev/null | jq -c ".disabledPlugins // []"' || echo unavailable)"
  if wait_for 15 'omarchy-shell osd report 2>/dev/null | jq -e ".plugin == \"nc77.osd\""'; then
    osd_say "ok      the osd target is nc77.osd"
  else
    osd_say "FAILED  the osd target is not nc77.osd (state: $(vm_sh 'omarchy-shell osd state 2>&1' || true))"
    osd_log
    osd_failures=$((osd_failures + 1))
    return 1
  fi
}

osd_park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }

# A speaker sink made with PipeWire's own tools (the VM has no sound card),
# made the default, at the given volume (0..1) and unmuted. Prints why not.
osd_make_sink() {
  vm_sh "
    log() { echo '${OSD_SCENE:-osd}: '\"\$*\" >&2; }
    command -v pw-cli >/dev/null || { log 'no pw-cli: PipeWire is not installed'; exit 1; }
    pw-cli info 0 >/dev/null 2>&1 || { log 'PipeWire is not running'; exit 1; }
    node() { pw-dump 2>/dev/null | jq -r --arg n \"\$1\" 'first(.[] | select(.info.props[\"node.name\"]? == \$n) | .id) // empty'; }
    [[ -n \$(node nc77-speakers) ]] || pw-cli create-node adapter '{ factory.name=support.null-audio-sink node.name=nc77-speakers node.description=\"Speakers\" media.class=Audio/Sink object.linger=true audio.position=[FL FR] }' >/dev/null
    for _ in \$(seq 20); do [[ -n \$(node nc77-speakers) ]] && break; sleep 0.1; done
    sink=\$(node nc77-speakers)
    [[ -n \$sink ]] || { log 'no null sink came up'; exit 1; }
    wpctl set-default \"\$sink\"; pactl set-default-sink nc77-speakers 2>/dev/null || true
    wpctl set-volume \"\$sink\" $1; wpctl set-mute \"\$sink\" 0
    sleep 0.3
    log \"default sink: \$(pactl get-default-sink 2>&1), volume: \$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>&1)\"
  "
}

# The default sink's volume as a whole percent, and whether it is muted.
osd_volume() { vm_sh 'wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null' | awk '{printf "%d\n", $2 * 100 + 0.5}'; }
osd_muted() { vm_sh 'wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null' | grep -q MUTED && echo true || echo false; }

osd_closed_after_hold() {
  # Upstream's default hold is 1200 ms; with animations off it then goes at once.
  sleep 2
  osd_expect "gone after its hold" "$(osd_get .opened)" false
  if layer_absent omarchy-osd 3; then osd_say "ok      no omarchy-osd layer left"; else osd_say "FAILED  the omarchy-osd layer is still up"; osd_failures=$((osd_failures + 1)); fi
}

osd_finish() {
  osd_say "report: $(osd_report | jq -c . 2>/dev/null || echo unavailable)"
  osd_log
  osd_say "$osd_failures check(s) failed"
}

osd_teardown() {
  vm_sh 'omarchy-shell -q osd close >/dev/null 2>&1 || true'
  (( osd_failures == 0 )) || exit 1
}
