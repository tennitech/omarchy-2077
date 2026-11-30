# The settings hub on INTERFACE (docs/SURFACES.md S06) against the game's
# Interface settings. Before the capture it checks the tab against the real
# system, both ways (T08 "Done when"):
#   - bar position: `omarchy bar position bottom` elsewhere shows on the
#     selector; keys on it write shell.json's bar.position and our bar moves
#     (omarchy-shell nc77.bar state);
#   - text size: omarchy-display-text-size elsewhere shows; Right on the row
#     changes the size omarchy-display-text-size reports; F1 puts back the
#     default (12, the command's reset);
#   - HUD widgets, cursor style and safe mode write hud.json, cursor.json and
#     safe-mode.json in ~/.config/omarchy-2077/, and a file written
#     elsewhere shows on the row.
# Everything changed is put back in teardown. Every check prints
# "hub-interface: ok|FAILED ..." to stderr; any FAILED fails the scene after
# the capture.
# shellcheck shell=bash disable=SC2034
REF=interface
SETTLE=1.5
# Selectors and the first toggles of the HUD band, at 200%.
ZOOM=480,150,940,420

failures=0
say() { echo "hub-interface: $*" >&2; }
expect() { # expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then say "ok      $1 ($2)"; else say "FAILED  $1: got '$2', wanted '$3'"; failures=$((failures + 1)); if (( failures == 1 )); then diag; fi; fi
}
# On the first failure: is the hub there, what does it answer, what did the
# shell log.
diag() {
  say "diag: layer $(vm_sh "hyprctl layers -j | jq -c '[.. | objects | select(.namespace? == \"nc77-hub\")] | length'")"
  say "diag: state $(vm_sh 'omarchy-shell nc77.hub state 2>&1 | head -c 300')"
  say "diag: plugins $(vm_sh 'jq -c "[.plugins[]?.id]" ~/.config/omarchy/shell.json 2>&1')"
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null | tail -25' | sed "s/^/$(basename "${BASH_SOURCE[0]}" .sh): diag log: /" >&2 || true
}
hub_state() { vm_sh 'omarchy-shell nc77.hub state 2>/dev/null'; }
row() { hub_state | jq -r --arg l "$1" --arg k "${2:-value}" '[.rows[] | select(.label == $l)] | if length == 0 then "missing" else (.[0][$k] | tostring) end'; }
key() { vm key "$1"; sleep 0.2; }
stop_of() { hub_state | jq --arg l "$1" '[.rows[] | select(.band == null and .control != "note" and .control != "stat" and .control != "keys" and .enabled != false)] | map(.label) | index($l)'; }
to_stop() {
  local i
  for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14; do key up; done
  for i in $(seq 0 "$1"); do key down; done
}
park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }
shell_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -iE "nc77\.hub|nc77-hub|plugins/nc77\.hub" | tail -40 | sed "s/^/hub-interface: log: /" >&2 || true
}
# Right after shell.json is put back the shell may briefly see the plugin
# as not enabled and refuse the summon, so it is asked again.
summon() {
  local out i
  # A shell.json change makes the shell reload its plugins: ask once it
  # answers again and counts the hub as enabled.
  shell_ready 30 || true
  wait_for 30 "omarchy-shell shell listPlugins | jq -e '.[] | select(.id == \"nc77.hub\") | .enabled == true'" ||
    say "the shell does not count nc77.hub as enabled: $(vm_sh 'omarchy-shell shell listPlugins 2>&1 | jq -c ".[] | select(.id == \"nc77.hub\") | {id, enabled}"'), shell.json plugins $(vm_sh 'jq -c "[.plugins[]?.id]" ~/.config/omarchy/shell.json 2>&1')"
  for i in 1 2 3; do
    out=$(vm_sh "omarchy-shell shell summon nc77.hub '{\"tab\":\"$1\"}' 2>&1") || say "summon failed: $out"
    layer_present nc77-hub 5 && break
    say "summon $i: the hub did not open; asking again"
    sleep 2
  done
  layer_present nc77-hub 2 || { shell_log; return 1; }
  sleep 0.8
}
ours() { vm_sh "jq -r '.$2' ~/.config/omarchy-2077/$1.json 2>/dev/null"; }
text_size() { vm_sh "omarchy-display-text-size 2>/dev/null | sed -n 's/^text size: \([0-9]*\).*/\1/p'"; }
reopen() { hub_open || summon interface; }
hub_open() { vm_sh 'omarchy-shell nc77.hub state 2>/dev/null | grep -q "\"opened\":true"'; }
# After a change from the hub that reloads the shell's plugins, the hub opens
# itself again on this tab (Hub.runAndReturn).
comes_back() {
  sleep 1.5
  if wait_for 10 "omarchy-shell nc77.hub state 2>/dev/null | grep -q '\"opened\":true'"; then
    expect "the hub is open on the tab after the change" "$(hub_state | jq -r .tab)" interface
  else
    expect "the hub is open on the tab after the change" closed interface
    summon interface
  fi
}
bar_position() { vm_sh "jq -r '.bar.position // \"top\"' ~/.config/omarchy/shell.json 2>/dev/null"; }

setup() {
  reset_desktop
  park_pointer
  # What we change is put back in teardown.
  vm_sh 'rm -rf /tmp/nc77-iface && mkdir -p /tmp/nc77-iface
    for f in ~/.config/omarchy/shell.json ~/.config/omarchy/shell.toml ~/.config/omarchy-2077/hud.json ~/.config/omarchy-2077/cursor.json ~/.config/omarchy-2077/safe-mode.json; do
      [[ -f $f ]] && cp "$f" "/tmp/nc77-iface/${f##*/}"
    done
    omarchy-display-text-size | sed -n "s/^text size: \([0-9]*\) px$/\1/p" >/tmp/nc77-iface/size
    jq -r ".bar.position // \"top\"" ~/.config/omarchy/shell.json >/tmp/nc77-iface/position 2>/dev/null || echo top >/tmp/nc77-iface/position
    rm -f ~/.config/omarchy-2077/hud.json ~/.config/omarchy-2077/cursor.json ~/.config/omarchy-2077/safe-mode.json
    true'
  say "before: $(vm_sh 'omarchy-display-text-size | tr "\n" " "'), bar $(vm_sh 'cat /tmp/nc77-iface/position')"

  summon interface
  expect "opens on the tab asked for" "$(hub_state | jq -r .tab)" interface

  # Bar position, elsewhere -> hub, then hub -> shell.json and the bar. A
  # shell.json change makes the shell reload its plugins, which closes the
  # hub: after one made elsewhere it is opened again to read it; after one
  # from the hub it opens itself again (Hub.runAndReturn).
  vm_sh 'omarchy-bar position bottom >/dev/null 2>&1' || say "command failed"; sleep 1
  reopen
  expect "omarchy bar position bottom shows" "$(row "Bar Position" text)" Bottom
  to_stop "$(stop_of "Bar Position")"
  key left; sleep 1
  expect "Left on Bar Position writes top" "$(bar_position)" top
  expect "our bar is at the top" "$(vm_sh 'omarchy-shell nc77.bar state 2>/dev/null | jq -r .position')" top
  comes_back
  expect "the selector shows it" "$(row "Bar Position" text)" Top
  to_stop "$(stop_of "Bar Position")"
  key right; sleep 1
  expect "Right writes bottom" "$(bar_position)" bottom
  expect "our bar moves to the bottom" "$(vm_sh 'omarchy-shell nc77.bar state 2>/dev/null | jq -r .position')" bottom
  comes_back
  vm_sh 'omarchy-bar position top >/dev/null 2>&1' || say "command failed"; sleep 1
  reopen
  expect "and back to the top elsewhere shows" "$(row "Bar Position" text)" Top

  # Text size.
  vm_sh 'omarchy-display-text-size 14 >/dev/null 2>&1' || say "command failed"; sleep 1
  reopen
  expect "text size 14 set elsewhere shows" "$(row "Text Size" text)" 14
  to_stop "$(stop_of "Text Size")"
  key right; sleep 2
  expect "Right on Text Size makes text 15 px" "$(text_size)" 15
  comes_back
  expect "the selector shows it" "$(row "Text Size" text)" 15

  # HUD widgets: hub -> hud.json, and hud.json -> hub.
  to_stop "$(stop_of "Minimap")"
  key left; sleep 0.5
  expect "Left on Minimap writes minimap false" "$(ours hud minimap)" false
  to_stop "$(stop_of "Show HUD")"
  key right; sleep 0.5
  expect "Right on Show HUD writes always" "$(ours hud show)" always
  vm_sh 'echo "{\"show\":\"off\",\"tickers\":false}" >~/.config/omarchy-2077/hud.json' || say "command failed"; sleep 0.5
  expect "hud.json show off shows" "$(row "Show HUD" text)" Off
  expect "and dims the widget rows" "$(row "System Tickers" enabled)" false
  expect "hud.json tickers false shows" "$(row "System Tickers")" false

  # Cursor style.
  to_stop "$(stop_of "Cursor Style")"
  key right; sleep 0.5
  expect "Right on Cursor Style writes square" "$(ours cursor variant)" square
  vm_sh 'echo "{\"variant\":\"arrow\"}" >~/.config/omarchy-2077/cursor.json' || say "command failed"; sleep 0.5
  expect "cursor.json arrow shows" "$(row "Cursor Style" text)" Arrow

  # Safe mode: the side button stores the wish.
  expect "the side button reads Safe Mode" "$(hub_state | jq -r '.side[0]')" "Safe Mode"
  key z; sleep 0.5
  expect "Z stores safe mode on" "$(ours safe-mode enabled)" true
  expect "the side button now offers to leave it" "$(hub_state | jq -r '.side[0]')" "Leave Safe Mode"
  key z; sleep 0.5
  expect "Z again stores it off" "$(ours safe-mode enabled)" false

  # F1: every row of the tab back to its default.
  key f1; sleep 2.5
  comes_back
  expect "F1 puts the text size back to 12" "$(text_size)" 12
  expect "F1 shows HUD on empty workspaces" "$(ours hud show)" empty
  expect "F1 puts the bar at the top" "$(bar_position)" top

  key esc
  layer_absent nc77-hub
  reset_desktop
  restore

  # The capture: freshly opened, no cursor.
  park_pointer
  summon interface
  say "state: $(hub_state | jq -c '{tab, rows: [.rows[] | if .band then .band else "\(.label)=\(.text // .value)" end], side}')"
  shell_log
  say "$failures check(s) failed"
}

# Puts back what setup changed.
restore() {
  vm_sh 'size=$(cat /tmp/nc77-iface/size 2>/dev/null)
    if [[ -n $size ]]; then omarchy-display-text-size "$size" >/dev/null 2>&1; else omarchy-display-text-size reset >/dev/null 2>&1; fi
    omarchy-bar position "$(cat /tmp/nc77-iface/position 2>/dev/null || echo top)" >/dev/null 2>&1 || true
    for f in ~/.config/omarchy/shell.json ~/.config/omarchy/shell.toml ~/.config/omarchy-2077/hud.json ~/.config/omarchy-2077/cursor.json ~/.config/omarchy-2077/safe-mode.json; do
      if [[ -f /tmp/nc77-iface/${f##*/} ]]; then cp "/tmp/nc77-iface/${f##*/}" "$f.nc77" && mv "$f.nc77" "$f"; else rm -f "$f"; fi
    done
    omarchy-shell shell reloadConfig >/dev/null 2>&1 || true
    true'
}

teardown() {
  vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true'
  layer_absent nc77-hub || true
  restore
  reset_desktop
  (( failures == 0 )) || exit 1
}
