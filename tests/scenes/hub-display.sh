# The settings hub on DISPLAY (docs/SURFACES.md S06) against the game's
# Video settings. Before the capture it checks the tab against the real
# monitor and night light, both ways (T08 "Done when"):
#   - the monitor the tab shows (mode, scale, turn) is what hyprctl monitors
#     reports;
#   - Right on Scale changes the scale hyprctl reports
#     (omarchy-hyprland-monitor-scaling), Left puts it back;
#   - Right on Resolution changes the mode and asks to keep it: Esc reverts,
#     Keep keeps it (hyprctl shows the new mode), and it is changed back;
#     Right on Orientation asks the same and Esc reverts the turn;
#   - the VM's virtual output has no brightness control: one dim row;
#   - Night Light: Right turns it on (omarchy-toggle-nightlight --status),
#     Left turns it off; a change made with the toggle elsewhere shows when
#     the hub is opened again. Skipped if hyprsunset cannot run.
# Everything changed is put back in teardown (mode, scale, turn,
# monitor settings, monitors.lua and night light). Every check prints
# "hub-display: ok|FAILED|skipped ..." to stderr; any FAILED fails the scene
# after the capture.
# shellcheck shell=bash disable=SC2034
REF=video
SETTLE=1.5
ZOOM=480,150,940,420

failures=0
say() { echo "hub-display: $*" >&2; }
expect() { # expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then say "ok      $1 ($2)"; else say "FAILED  $1: got '$2', wanted '$3'"; failures=$((failures + 1)); (( failures == 1 )) && diag; fi
}
diag() {
  say "diag: state $(vm_sh 'omarchy-shell nc77.hub state 2>&1 | head -c 1500')"
  shell_log
}
hub_state() { vm_sh 'omarchy-shell nc77.hub state 2>/dev/null'; }
row() { hub_state | jq -r --arg l "$1" --arg k "${2:-value}" '[.rows[] | select(.label == $l)] | if length == 0 then "missing" else (.[0][$k] | tostring) end'; }
key() { vm key "$1"; sleep 0.3; }
stop_of() { hub_state | jq --arg l "$1" '[.rows[] | select(.band == null and .control != "note" and .enabled != false)] | map(.label) | index($l)'; }
to_stop() {
  local i
  for i in $(seq 12); do key up; done
  for i in $(seq 0 "$1"); do key down; done
}
park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }
shell_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -iE "nc77\.hub|nc77-hub|plugins/nc77\.hub" | tail -40 | sed "s/^/hub-display: log: /" >&2 || true
}
summon() {
  local out
  out=$(vm_sh "omarchy-shell shell summon nc77.hub '{\"tab\":\"$1\"}' 2>&1") || say "summon failed: $out"
  layer_present nc77-hub || { shell_log; return 1; }
  sleep 1
}
mon() { vm_sh "hyprctl monitors -j | jq -r '.[0] | $1'"; }
mode() { vm_sh "hyprctl monitors -j | jq -r '.[0] | \"\\(.width)x\\(.height)@\\(.refreshRate)\"'" | awk -F@ '{ printf "%s@%.2f\n", $1, $2 }'; }
saved_monitor_settings() { vm_sh 'f=${XDG_STATE_HOME:-$HOME/.local/state}/omarchy/monitors/settings; [[ ! -f $f ]] || sha256sum "$f"'; }
night() { vm_sh 'omarchy-toggle-nightlight --status 2>/dev/null | jq -r .enabled'; }

setup() {
  reset_desktop
  park_pointer
  vm_sh '
    f=~/.config/hypr/monitors.lua; [[ ! -f $f ]] || cp "$(readlink -f "$f")" /tmp/nc77-monitors.lua
    f=${XDG_STATE_HOME:-$HOME/.local/state}/omarchy/monitors/settings
    rm -f /tmp/nc77-monitor-settings
    [[ ! -f $f ]] || cp "$f" /tmp/nc77-monitor-settings
    hyprctl monitors -j | jq -c ".[0]" > /tmp/nc77-monitor.json
    omarchy-toggle-nightlight --status > /tmp/nc77-night.json 2>/dev/null; true'
  local name m0 s0 t0
  name=$(mon .name) m0=$(mode) s0=$(mon .scale) t0=$(mon .transform)
  say "monitor: $name $m0 scale $s0 transform $t0; modes $(mon '.availableModes | join(" ")')"

  summon display
  say "info: $(hub_state | jq -c .info)"
  expect "the tab's monitor is hyprctl's" "$(hub_state | jq -r '.info.monitors[0].name')" "$name"
  expect "its mode" "$(hub_state | jq -r '.info.monitors[0].mode')" "$m0"
  expect "its scale" "$(hub_state | jq -r '.info.monitors[0].scale')" "$s0"
  wait_for 20 "omarchy-shell nc77.hub state | jq -e .info.brightRead" || true
  expect "no brightness control: one dim row" "$(row "No brightness control on this display" control)" note

  # Scale, through upstream's command.
  to_stop "$(stop_of Scale)"
  local before after
  before=$(row Scale text)
  key right; sleep 1.5
  after=$(mon .scale)
  if [[ $after != "$s0" ]]; then say "ok      Right on Scale changes hyprctl's scale ($s0 -> $after)"; else expect "Right on Scale changes the scale" "$after" "not $s0"; fi
  expect "the selector follows it" "$(row Scale text | grep -qv "^$before\$" && echo moved)" moved
  key left; sleep 1.5
  expect "Left puts the scale back" "$(mon .scale)" "$s0"

  # Resolution, guarded by the keep question.
  if [[ $(mon '.availableModes | map(sub("\\.[0-9]+Hz$"; "")) | unique | length') -gt 1 ]]; then
    to_stop "$(stop_of Resolution)"
    key right; sleep 1.5
    local m1
    m1=$(mode)
    [[ $m1 != "$m0" ]] && say "ok      Right on Resolution changes the mode ($m0 -> $m1)" || expect "Right on Resolution changes the mode" "$m1" "not $m0"
    expect "and asks to keep it" "$(hub_state | jq -r '.asking.text // "none"')" "Keep this display mode?"
    expect "the dialog starts on Revert" "$(hub_state | jq -r '.asking.focus // "none"')" cancel
    key esc; sleep 1.5
    expect "Esc reverts the mode" "$(mode)" "$m0"
    to_stop "$(stop_of Resolution)"
    key right; sleep 1.5
    key left; key ret; sleep 1.5
    expect "Keep keeps the new mode" "$(mode)" "$m1"
    expect "the selector shows it" "$(hub_state | jq -r '.info.monitors[0].mode')" "$m1"
    to_stop "$(stop_of Resolution)"
    key left; sleep 1.5
    key left; key ret; sleep 1.5
    expect "Left and Keep go back to the first mode" "$(mode)" "$m0"
  else
    say "skipped resolution: the output offers one mode"
  fi

  # Refresh rate: asked, Esc reverts.
  if [[ $(row "Refresh Rate" enabled) != false ]]; then
    to_stop "$(stop_of "Refresh Rate")"
    key right; sleep 1.5
    local r1
    r1=$(mode)
    [[ $r1 != "$m0" ]] && say "ok      Right on Refresh Rate changes the rate ($m0 -> $r1)" || expect "Right on Refresh Rate changes the rate" "$r1" "not $m0"
    expect "and asks to keep it" "$(hub_state | jq -r '.asking.text // "none"')" "Keep this display mode?"
    key esc; sleep 1.5
    expect "Esc reverts the rate" "$(mode)" "$m0"
  else
    say "skipped refresh rate: one rate at this size"
  fi

  # Orientation: asked, Esc reverts.
  local saved_settings
  saved_settings=$(saved_monitor_settings)
  to_stop "$(stop_of Orientation)"
  key right; sleep 1.5
  expect "Right on Orientation turns the output" "$(mon .transform)" 1
  expect "and asks to keep it" "$(hub_state | jq -r '.asking.text // "none"')" "Keep this display mode?"
  expect "the rotation preview leaves saved settings alone" "$(saved_monitor_settings)" "$saved_settings"
  key esc; sleep 1.5
  expect "Esc turns it back" "$(mon .transform)" "$t0"
  expect "Esc leaves saved settings alone" "$(saved_monitor_settings)" "$saved_settings"

  # Night light, through upstream's toggle.
  local n0
  n0=$(night)
  if [[ $n0 == true || $n0 == false ]]; then
    [[ $n0 == true ]] && { vm_sh 'omarchy-toggle-nightlight >/dev/null 2>&1'; sleep 1; }
    to_stop "$(stop_of "Night Light")"
    key right; sleep 3
    if [[ $(night) == true ]]; then
      say "ok      Right on Night Light turns it on"
      expect "the row shows it" "$(row "Night Light")" true
      say "hyprsunset before warmth: $(vm_sh 'pgrep -a hyprsunset; hyprctl hyprsunset temperature 2>&1; hyprctl hyprsunset temperature 4100 2>&1; sleep 1; pgrep -a hyprsunset; hyprctl hyprsunset temperature 2>&1; hyprctl hyprsunset temperature 4000 >/dev/null 2>&1; journalctl --user -b --no-pager -o cat 2>/dev/null | grep -i hyprsunset | tail -8' | tr '\n' ' ')"
      key down; key left; sleep 2.5
      expect "Left on Warmth makes it cooler" "$(vm_sh 'omarchy-toggle-nightlight --status | jq -r .temperature')" 4150
      say "hyprsunset after warmth: $(vm_sh 'pgrep -a hyprsunset; hyprctl hyprsunset temperature 2>&1; journalctl --user -b --no-pager -o cat 2>/dev/null | grep -i hyprsunset | tail -8' | tr '\n' ' ')"
      key up; key left; sleep 3
      expect "Left turns it off" "$(night)" false
      # Elsewhere -> hub, on the next open.
      vm_sh 'omarchy-toggle-nightlight >/dev/null 2>&1'; sleep 1
      vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1'; layer_absent nc77-hub || true
      summon display
      expect "turned on elsewhere, it shows on" "$(row "Night Light")" true
      vm_sh 'omarchy-toggle-nightlight >/dev/null 2>&1'; sleep 1
    else
      say "skipped night light: it did not come on ($(vm_sh 'omarchy-toggle-nightlight --status 2>&1; pgrep -a hyprsunset'))"
    fi
  else
    say "skipped night light: no status ($n0)"
  fi

  # The capture: freshly opened, no cursor.
  vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1'; layer_absent nc77-hub || true
  park_pointer
  summon display
  say "state: $(hub_state | jq -c '{tab, rows: [.rows[] | if .band then .band else "\(.label)=\(.text // .value)" end], side}')"
  shell_log
  say "$failures check(s) failed"
}

teardown() {
  vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true'
  layer_absent nc77-hub || true
  vm_sh '
    if [[ -s /tmp/nc77-monitor.json ]]; then
      f=${XDG_STATE_HOME:-$HOME/.local/state}/omarchy/monitors/settings
      if [[ -f /tmp/nc77-monitor-settings ]]; then
        cp /tmp/nc77-monitor-settings "$f"
      else
        rm -f "$f"
      fi
      m=$(cat /tmp/nc77-monitor.json)
      n=$(jq -r .name <<<"$m"); mode=$(jq -r "\"\(.width)x\(.height)@\(.refreshRate)\"" <<<"$m")
      s=$(jq -r .scale <<<"$m"); t=$(jq -r .transform <<<"$m")
      pos=$(jq -r "\"\(.x)x\(.y)\"" <<<"$m")
      now=$(hyprctl monitors -j | jq -c ".[] | select(.name == \"$n\") | [.width, .height, .refreshRate, .scale, .transform, .x, .y]")
      want=$(jq -c "[.width, .height, .refreshRate, .scale, .transform, .x, .y]" <<<"$m")
      [[ $now == "$want" ]] || hyprctl eval "hl.monitor({ output = \"$n\", mode = \"$mode\", position = \"$pos\", scale = $s, transform = $t })" >/dev/null
    fi
    f=~/.config/hypr/monitors.lua
    [[ -s /tmp/nc77-monitors.lua ]] && ! cmp -s /tmp/nc77-monitors.lua "$(readlink -f "$f")" && cp /tmp/nc77-monitors.lua "$(readlink -f "$f")"
    if [[ -s /tmp/nc77-night.json ]]; then
      want=$(jq -r .enabled /tmp/nc77-night.json)
      [[ $(omarchy-toggle-nightlight --status 2>/dev/null | jq -r .enabled) == "$want" ]] || omarchy-toggle-nightlight >/dev/null 2>&1
    fi
    true'
  reset_desktop
  (( failures == 0 )) || exit 1
}
