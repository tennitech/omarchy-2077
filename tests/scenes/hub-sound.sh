# The settings hub on SOUND (docs/SURFACES.md S06) against the game's Sound
# settings. Before the capture it checks the tab against the real system, both
# ways, and the keys and the mouse (T07 "Done when"):
#   - a speaker sink, a microphone and one playing application are made with
#     PipeWire's own tools (the VM has no sound card), the sink and microphone
#     made the defaults;
#   - volume and mute changed with wpctl show in the hub within 100 ms (the
#     hub's state over IPC: omarchy-shell nc77.hub state);
#   - keys and a click in the hub change what wpctl reports, and the interface
#     sound switch writes ~/.config/omarchy-2077/sfx.json;
#   - 3, 1 and Left change the tab; Esc closes and the window that had focus
#     before still has it.
# Every check prints "hub-sound: ok|FAILED|skipped ..." to stderr; any FAILED
# fails the scene after the capture. Without PipeWire the audio checks are
# skipped and the tab shows its empty state.
# shellcheck shell=bash disable=SC2034
REF=sound
SETTLE=1.5

failures=0
say() { echo "hub-sound: $*" >&2; }
expect() { # expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then say "ok      $1 ($2)"; else say "FAILED  $1: got '$2', wanted '$3'"; failures=$((failures + 1)); fi
}
# An IPC failure ("omarchy-shell is not responding") goes to the log.
hub_state() { vm_sh 'omarchy-shell nc77.hub state'; }
row_value() { hub_state | jq -r --arg l "$1" --arg k "${2:-value}" '[.rows[] | select(.label == $l)] | if length == 0 then "missing" else (.[0][$k] | tostring) end'; }
volume() { vm_sh 'wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null'; }
default_sink() { vm_sh 'wpctl inspect @DEFAULT_AUDIO_SINK@ 2>/dev/null | sed -n "s/.*node.name = \"\(.*\)\"/\1/p" | head -1'; }
key() { vm key "$1"; sleep 0.2; }
# A left click where the pointer is put, through QEMU's PS/2 mouse.
click() {
  local sock=${NC77_VM_STATE:-$HOME/.local/state/omarchy-2077/vm}/qmp.sock
  vm_sh "hyprctl dispatch 'hl.dsp.cursor.move({ x = $1, y = $2 })' >/dev/null"
  { echo '{"execute":"qmp_capabilities"}'
    echo '{"execute":"human-monitor-command","arguments":{"command-line":"mouse_button 1"}}'
    sleep 0.1
    echo '{"execute":"human-monitor-command","arguments":{"command-line":"mouse_button 0"}}'
    sleep 0.3; } | socat - "UNIX-CONNECT:$sock" >/dev/null
  sleep 0.3
}
# Cursor to the n-th row that takes input (0 first), from the tab strip.
to_stop() {
  local i
  for i in 1 2 3 4 5 6 7 8 9 10 11 12; do key up; done
  for i in $(seq 0 "$1"); do key down; done
}
stop_of() { hub_state | jq --arg l "$1" '[.rows[] | select(.band == null and .control != "note" and .enabled != false)] | map(.label) | index($l)'; }
node_id() { vm_sh "pw-dump | jq -r 'first(.[] | select(.info.props[\"$1\"]? == \"$2\") | .id) // empty'"; }
park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }
# The shell's log lines about the hub (omarchy-launch-shell keeps them in the
# journal under omarchy-shell): QML errors and warnings.
shell_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -iE "nc77\.hub|nc77-hub|plugins/nc77\.hub" | tail -40 | sed "s/^/hub-sound: log: /" >&2 || true
}
summon() {
  local out
  out=$(vm_sh "omarchy-shell shell summon nc77.hub '{\"tab\":\"$1\"}' 2>&1") || say "summon failed: $out"
  layer_present nc77-hub || { shell_log; return 1; }
  sleep 0.5
}

# Fixtures: a sink, a source and a stream, as the nodes a sound card and a
# player would make. Prints the PipeWire picture either way.
make_audio() {
  vm_sh '
    log() { echo "hub-sound: $*" >&2; }
    command -v pw-cli >/dev/null || { log "no pw-cli: PipeWire is not installed"; exit 1; }
    pw-cli info 0 >/dev/null 2>&1 || { log "PipeWire is not running"; exit 1; }
    node() { pw-dump 2>/dev/null | jq -r --arg n "$1" "first(.[] | select(.info.props[\"node.name\"]? == \$n) | .id) // empty"; }
    [[ -n $(node nc77-speakers) ]] || pw-cli create-node adapter "{ factory.name=support.null-audio-sink node.name=nc77-speakers node.description=\"Speakers\" media.class=Audio/Sink object.linger=true audio.position=[FL FR] }" >/dev/null
    [[ -n $(node nc77-headphones) ]] || pw-cli create-node adapter "{ factory.name=support.null-audio-sink node.name=nc77-headphones node.description=\"Headphones\" media.class=Audio/Sink object.linger=true audio.position=[FL FR] }" >/dev/null
    until_ok() { for _ in $(seq 100); do "$@" && return 0; sleep 0.1; done; log "timed out waiting for: $*"; return 1; }
    has() { [[ -n $(node "$1") ]]; }
    until_ok has nc77-speakers; until_ok has nc77-headphones
    [[ -n $(node nc77-mic) ]] || pactl load-module module-remap-source master=nc77-speakers.monitor source_name=nc77-mic source_properties=device.description=Microphone >/dev/null
    until_ok has nc77-mic
    sink=$(node nc77-speakers) mic=$(node nc77-mic)
    [[ -n $sink ]] && wpctl set-default "$sink" && wpctl set-volume "$sink" 0.62 && wpctl set-mute "$sink" 0
    [[ -n $mic ]] && { pactl set-default-source nc77-mic || wpctl set-default "$mic"; wpctl set-volume "$mic" 0.80; wpctl set-mute "$mic" 0; }
    # The session manager makes them the defaults after the request: wait for it.
    is_default() { wpctl inspect "$1" 2>/dev/null | grep -q "node.name = \"$2\""; }
    until_ok is_default @DEFAULT_AUDIO_SINK@ nc77-speakers
    [[ -z $mic ]] || until_ok is_default @DEFAULT_AUDIO_SOURCE@ nc77-mic
    log "default source: $(wpctl inspect @DEFAULT_AUDIO_SOURCE@ 2>&1 | grep -m1 node.name)"
    [[ -s /tmp/nc77-silence.wav ]] || ffmpeg -v error -y -f lavfi -i anullsrc=r=8000:cl=mono -t 600 -c:a pcm_s16le /tmp/nc77-silence.wav
    systemctl --user stop nc77-play >/dev/null 2>&1 || true
    systemd-run --user --quiet --collect --unit=nc77-play pw-play --target nc77-speakers \
      -P "{ application.name=\"Media Player\" }" /tmp/nc77-silence.wav
    sleep 1
    log "--- wpctl status"; wpctl status 2>&1 | sed -n "/^Audio/,/^Video/p" | sed "s/^/hub-sound:   /" >&2
    [[ -n $sink ]]'
}

drop_audio() {
  vm_sh '
    systemctl --user stop nc77-play >/dev/null 2>&1 || true
    pactl unload-module module-remap-source >/dev/null 2>&1 || true
    for n in nc77-speakers nc77-headphones nc77-mic; do
      id=$(pw-dump 2>/dev/null | jq -r --arg n "$n" "first(.[] | select(.info.props[\"node.name\"]? == \$n) | .id) // empty")
      [[ -n $id ]] && pw-cli destroy "$id" >/dev/null 2>&1
    done
    true'
}

setup() {
  reset_desktop
  park_pointer
  vm_sh 'f=~/.config/omarchy-2077/sfx.json; if [[ -f $f ]]; then cp "$f" /tmp/nc77-sfx.json; else rm -f /tmp/nc77-sfx.json; fi'
  local audio=1
  make_audio || { audio=0; say "skipped audio checks: no PipeWire sink could be made"; }

  # Focus goes back to the window that had it.
  vm_sh 'setsid uwsm-app -- xdg-terminal-exec >/dev/null 2>&1 &'
  wait_for 20 'hyprctl activewindow -j | jq -e ".class | test(\"foot|ghostty|alacritty|kitty\"; \"i\")"'
  local before after
  before=$(vm_sh 'hyprctl activewindow -j | jq -r .address')
  summon sound
  # The checks read the shell's view of the defaults (Pipewire.defaultAudioSink,
  # .defaultAudioSource): start once it is the one made above.
  if (( audio )) && ! wait_for 20 "omarchy-shell nc77.hub state | jq -e '.info.sink == \"nc77-speakers\" and .info.sinkBound and .info.source == \"nc77-mic\"'"; then
    say "the shell's defaults are not the ones made: $(hub_state | jq -c '.info | {sink, sinkBound, source}')"
    vm_sh 'pw-metadata 0 2>&1 | grep -i default
      echo "nodes named nc77-*: $(pw-dump 2>/dev/null | jq -c "[.[] | select(.type == \"PipeWire:Interface:Node\") | select(.info.props[\"node.name\"]? // \"\" | startswith(\"nc77\")) | {id, name: .info.props[\"node.name\"], class: .info.props[\"media.class\"]}]")"
      journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null | grep -i "default s" | tail -20' | sed 's/^/hub-sound: diag: /' >&2 || true
  fi
  say "info: $(hub_state | jq -c .info)"
  expect "opens on the tab asked for" "$(hub_state | jq -r .tab)" sound

  # Tabs: 3 and 1, and Left/Right on the strip.
  key 3; expect "3 goes to the next tab" "$(hub_state | jq -r .tab)" network
  key 1; expect "1 goes back" "$(hub_state | jq -r .tab)" sound
  key right; expect "Right on the strip" "$(hub_state | jq -r .tab)" network
  key left; expect "Left on the strip" "$(hub_state | jq -r .tab)" sound

  if (( audio )); then
    # Elsewhere -> hub, within 100 ms.
    vm_sh 'wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.37'; sleep 0.1
    expect "wpctl volume shows on Master Volume" "$(row_value "Master Volume")" 37
    vm_sh 'wpctl set-mute @DEFAULT_AUDIO_SINK@ 1'; sleep 0.1
    expect "wpctl mute shows on Mute" "$(row_value Mute)" true
    vm_sh 'wpctl set-mute @DEFAULT_AUDIO_SINK@ 0'; sleep 0.1
    expect "wpctl unmute shows on Mute" "$(row_value Mute)" false
    if vm_sh 'wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 0.55' 2>/dev/null; then
      sleep 0.1
      expect "wpctl input volume shows on Input Volume" "$(row_value "Input Volume")" 55
    else
      say "skipped input volume: no default source ($(vm_sh 'wpctl inspect @DEFAULT_AUDIO_SOURCE@ 2>&1 | head -3 | tr "\n" " "'))"
    fi
    expect "the output device is listed" "$(row_value Device text)" Speakers
    say "stream: $(vm_sh 'id=$(pw-dump | jq -r "first(.[] | select(.info.props[\"application.name\"]? == \"Media Player\") | .id) // empty"); [[ -n $id ]] && wpctl get-volume "$id"')"
    expect "the playing application has a slider" "$(row_value "Media Player")" 100

    # Hub -> system, by keys: Down to Master Volume, Right twice, Down, Right (mute).
    key down; key down
    expect "cursor on Master Volume" "$(hub_state | jq -r .cursor)" 1
    key right; key right
    expect "Right raises the volume" "$(volume)" "Volume: 0.39"
    key down; key right
    expect "Right on Mute mutes" "$(volume)" "Volume: 0.39 [MUTED]"
    key left
    expect "Left on Mute unmutes" "$(volume)" "Volume: 0.39"

    # By mouse: the ON half of Mute (third row, under the Output band).
    click 1274 332
    expect "a click on ON mutes" "$(volume)" "Volume: 0.39 [MUTED]"
    click 1046 332
    expect "a click on OFF unmutes" "$(volume)" "Volume: 0.39"

    # The output selector: Right picks the next device, Left goes back.
    key up; key up
    expect "cursor on the output Device" "$(hub_state | jq -r .cursor)" 0
    key right; sleep 0.5
    expect "Right on Device makes Headphones the default" "$(default_sink)" nc77-headphones
    expect "the selector shows it" "$(row_value Device text)" Headphones
    key left; sleep 0.5
    expect "Left goes back to Speakers" "$(default_sink)" nc77-speakers
    vm_sh "wpctl set-default $(node_id node.name nc77-headphones)"; sleep 0.1
    expect "a default set with wpctl shows on Device" "$(row_value Device text)" Headphones
    vm_sh "wpctl set-default $(node_id node.name nc77-speakers)"; sleep 0.1
    expect "and back" "$(row_value Device text)" Speakers

    # Input mute and an application's volume, by keys.
    if [[ $(row_value "Mute Input" enabled) != false ]]; then
      to_stop "$(stop_of "Mute Input")"; key right
      expect "Right on Mute Input mutes the microphone" "$(vm_sh 'wpctl get-volume @DEFAULT_AUDIO_SOURCE@')" "Volume: 0.55 [MUTED]"
      key left
      expect "Left unmutes it" "$(vm_sh 'wpctl get-volume @DEFAULT_AUDIO_SOURCE@')" "Volume: 0.55"
    fi
    local player
    player=$(node_id application.name "Media Player")
    to_stop "$(stop_of "Media Player")"; key left; key left
    expect "Left on Media Player lowers its stream" "$(vm_sh "wpctl get-volume $player")" "Volume: 0.98"
    vm_sh "wpctl set-volume $player 0.5"; sleep 0.1
    expect "its volume set with wpctl shows" "$(row_value "Media Player")" 50
  fi

  # The interface sound switch writes nc77.sfx's settings.
  local n
  n=$(hub_state | jq '[.rows[] | select(.band == null and .control != "note" and .enabled != false)] | map(.label) | index("Interface Sounds")')
  if [[ $n =~ ^[0-9]+$ ]]; then
    to_stop "$n"
    key left; sleep 0.3
    expect "Left on Interface Sounds writes enabled false" "$(vm_sh 'jq -r .enabled ~/.config/omarchy-2077/sfx.json 2>/dev/null')" false
    key right; sleep 0.5
    say "sfx.json: $(vm_sh 'tr -d "\n " <~/.config/omarchy-2077/sfx.json 2>/dev/null')"
    expect "Right turns it back on" "$(vm_sh 'jq -r .enabled ~/.config/omarchy-2077/sfx.json 2>/dev/null')" true
    key down; key right; sleep 0.5
    expect "Right on Interface Volume writes it" "$(vm_sh 'jq -r .volume ~/.config/omarchy-2077/sfx.json 2>/dev/null')" 36
    key f1; sleep 0.5
    expect "F1 restores the tab's defaults" "$(vm_sh 'jq -r .volume ~/.config/omarchy-2077/sfx.json 2>/dev/null')" 35
  else
    expect "Interface Sounds row" "$n" "a number"
  fi

  key esc
  layer_absent nc77-hub
  after=$(vm_sh 'hyprctl activewindow -j | jq -r .address')
  expect "Esc gives focus back to the window that had it" "$after" "$before"
  reset_desktop

  # The capture: freshly opened, no cursor, the pointer out of the way.
  (( audio )) && vm_sh 'wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.62; wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 0.80; true'
  park_pointer
  summon sound
  say "state: $(hub_state | jq -c '{tab, fx, rows: [.rows[] | if .band then .band else "\(.label)=\(.text // .value)" end], side}')"
  shell_log
  say "$failures check(s) failed"
}

teardown() {
  vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true'
  layer_absent nc77-hub || true
  drop_audio
  vm_sh 'f=~/.config/omarchy-2077/sfx.json; if [[ -f /tmp/nc77-sfx.json ]]; then cp /tmp/nc77-sfx.json "$f"; else rm -f "$f"; fi'
  reset_desktop
  (( failures == 0 )) || exit 1
}
