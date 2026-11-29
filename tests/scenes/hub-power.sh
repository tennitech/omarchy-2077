# The settings hub on POWER (docs/SURFACES.md S06) against the game's Video
# settings (a column of selectors and toggles under section bands). Before
# the capture it checks the tab against the real system, both ways (T08
# "Done when"):
#   - power profile: a profile set with powerprofilesctl shows in the hub;
#     Right/Left on the row change what powerprofilesctl reports (through
#     omarchy-powerprofiles-set); without power-profiles-daemon the row says
#     so and these checks are skipped;
#   - battery: the VM has none, so the tab shows the one dim "No battery"
#     row; on a machine with one, the charge matches upower;
#   - idle times: a value committed to shell.json elsewhere shows on the
#     selector; Right/Left write idle.screensaver / idle.lock and the running
#     idle service takes them (omarchy-shell idle status);
#   - Stay Awake: Right sets it (the flag file and the idle service), and
#     omarchy-toggle-idle elsewhere shows on the row.
# Everything changed is put back in teardown. Every check prints
# "hub-power: ok|FAILED|skipped ..." to stderr; any FAILED fails the scene
# after the capture.
# shellcheck shell=bash disable=SC2034
REF=video
SETTLE=1.5
# The selectors and the battery row, at 200%.
ZOOM=480,150,940,420

failures=0
say() { echo "hub-power: $*" >&2; }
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
# Cursor to the n-th row that takes input (0 first), from the tab strip.
to_stop() {
  local i
  for i in 1 2 3 4 5 6 7 8 9 10 11 12; do key up; done
  for i in $(seq 0 "$1"); do key down; done
}
park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }
shell_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -iE "nc77\.hub|nc77-hub|plugins/nc77\.hub" | tail -40 | sed "s/^/hub-power: log: /" >&2 || true
}
# Right after shell.json is put back the shell may briefly see the plugin
# as not enabled and refuse the summon, so it is asked again.
summon() {
  local out i
  for i in 1 2 3; do
    out=$(vm_sh "omarchy-shell shell summon nc77.hub '{\"tab\":\"$1\"}' 2>&1") || say "summon failed: $out"
    layer_present nc77-hub 5 && break
    say "summon $i: the hub did not open; asking again"
    sleep 2
  done
  layer_present nc77-hub 2 || { shell_log; return 1; }
  sleep 0.8
}
idle_key() { vm_sh "jq -r '.idle.$1' ~/.config/omarchy/shell.json 2>/dev/null"; }
idle_live() { vm_sh "omarchy-shell idle status 2>/dev/null | jq -r '.$1'"; }
commit_idle() { vm_sh "bash -c 'source omarchy-shell-config && commit \".idle.$1 = $2\"' >/dev/null 2>&1" || say "commit idle.$1 failed"; }
# Runs a command inside the graphical session (Hyprland starts it).
in_session() { vm_sh "hyprctl dispatch 'hl.dsp.exec_cmd(\"$1\")' >/dev/null" || say "could not run '$1' in the session"; }
# The hub after a change elsewhere closed it: opened again.
reopen() { hub_open || summon power; }
hub_open() { vm_sh 'omarchy-shell nc77.hub state 2>/dev/null | grep -q "\"opened\":true"'; }
# After a change from the hub that reloads the shell's plugins, the hub opens
# itself again on this tab (Hub.runAndReturn).
comes_back() {
  sleep 1.5
  if wait_for 10 "omarchy-shell nc77.hub state 2>/dev/null | grep -q '\"opened\":true'"; then
    expect "the hub is open on the tab after the change" "$(hub_state | jq -r .tab)" power
  else
    expect "the hub is open on the tab after the change" closed power
    summon power
  fi
}
stay_flag() { vm_sh '[[ -f ~/.local/state/omarchy/indicators/stay-awake ]] && echo true || echo false'; }

setup() {
  reset_desktop
  park_pointer
  # What we change is put back in teardown.
  vm_sh 'rm -rf /tmp/nc77-power && mkdir -p /tmp/nc77-power
    f=~/.config/omarchy/shell.json; [[ -f $f ]] && cp "$f" /tmp/nc77-power/shell.json
    [[ -f ~/.local/state/omarchy/indicators/stay-awake ]] && cp ~/.local/state/omarchy/indicators/stay-awake /tmp/nc77-power/stay-awake
    d=~/.local/state/omarchy/powerprofiles; [[ -d $d ]] && cp -r "$d" /tmp/nc77-power/powerprofiles
    powerprofilesctl get >/tmp/nc77-power/profile 2>/dev/null || true
    true'
  say "before: profile '$(vm_sh 'cat /tmp/nc77-power/profile')', idle $(vm_sh 'omarchy-shell idle status 2>/dev/null | jq -c "{screensaver, lock, stayAwake}"')"

  summon power
  expect "opens on the tab asked for" "$(hub_state | jq -r .tab)" power
  say "info: $(hub_state | jq -c .info)"

  # Battery.
  if vm_sh 'omarchy-battery-present'; then
    local pct
    pct=$(vm_sh "upower -i \$(upower -e | grep -m1 /battery_) | awk '/percentage/ { print int(\$2); exit }'")
    expect "the charge reads as upower's" "$(row Charge text)" "$pct%"
  else
    expect "no battery: one dim row says so" "$(row "No battery" control)" note
    expect "and no battery read-outs" "$(row Charge control)" missing
  fi

  # Power profile. powerprofilesctl from ssh is refused (not the active
  # session), so the change made elsewhere runs inside the session.
  local profiles
  profiles=$(vm_sh 'omarchy-powerprofiles-list 2>/dev/null | paste -sd " "')
  say "profiles: '$profiles'"
  if [[ $(wc -w <<<"$profiles") -ge 2 ]]; then
    expect "the hub lists the daemon's profiles" "$(hub_state | jq -r '.info.profiles | join(" ")')" "$profiles"
    local first second
    read -r first second _ <<<"$profiles"
    in_session "powerprofilesctl set $first"; sleep 1.5
    expect "powerprofilesctl set $first (in the session) took" "$(vm_sh 'powerprofilesctl get')" "$first"
    expect "the hub shows it" "$(hub_state | jq -r .info.profile)" "$first"
    to_stop "$(stop_of "Power Profile")"
    key right; sleep 1.5
    expect "Right on Power Profile sets the next profile" "$(vm_sh 'powerprofilesctl get')" "$second"
    expect "the selector shows it" "$(row "Power Profile" text)" "$(sed 's/-/ /g; s/\b\(.\)/\u\1/g' <<<"$second")"
    key left; sleep 1.5
    expect "Left goes back" "$(vm_sh 'powerprofilesctl get')" "$first"
    expect "omarchy-powerprofiles-set remembers it for AC" "$(vm_sh 'cat ~/.local/state/omarchy/powerprofiles/ac 2>/dev/null')" "$first"
  else
    say "skipped profile checks: power-profiles-daemon offers '$profiles'"
    expect "the profile row says profiles are not available" "$(row "Power profiles are not available" control)" note
  fi

  # Idle times: elsewhere -> hub. A shell.json change makes the shell reload
  # its plugins, which closes the hub; it is opened again to read it.
  commit_idle screensaver 600
  commit_idle lock 300; sleep 1
  reopen
  expect "idle.screensaver 600 shows as 10 min" "$(row "Screensaver After" text)" "10 min"
  expect "idle.lock 300 shows as 5 min" "$(row "Lock After" text)" "5 min"

  # Hub -> shell.json and the idle service; the hub comes back by itself.
  to_stop "$(stop_of "Screensaver After")"
  key right; sleep 1
  expect "Right on Screensaver After writes 900" "$(idle_key screensaver)" 900
  expect "the idle service takes it" "$(idle_live screensaver)" 900
  comes_back
  expect "the selector shows it" "$(row "Screensaver After" text)" "15 min"
  to_stop "$(stop_of "Lock After")"
  key left; sleep 1
  expect "Left on Lock After writes 150" "$(idle_key lock)" 150
  expect "the idle service takes it" "$(idle_live lock)" 150
  comes_back
  expect "the selector shows it" "$(row "Lock After" text)" "2.5 min"

  # Stay Awake.
  vm_sh 'omarchy-toggle-idle allow-idle >/dev/null' || say "command failed"; sleep 0.5
  expect "Stay Awake off elsewhere shows" "$(row "Stay Awake")" false
  to_stop "$(stop_of "Stay Awake")"
  key right; sleep 1
  expect "Right on Stay Awake sets the flag" "$(stay_flag)" true
  expect "the idle service stays awake" "$(idle_live stayAwake)" true
  vm_sh 'omarchy-toggle-idle allow-idle >/dev/null' || say "command failed"; sleep 0.5
  expect "allow-idle elsewhere shows on the row" "$(row "Stay Awake")" false

  # F1: the defaults of the idle rows (Omarchy's, in one commit).
  key f1; sleep 1.5
  expect "F1 puts Screensaver After back to Omarchy's default" "$(idle_key screensaver)" "$(vm_sh 'jq -r .idle.screensaver "$OMARCHY_PATH/config/omarchy/shell.json"')"
  expect "and Lock After" "$(idle_key lock)" "$(vm_sh 'jq -r .idle.lock "$OMARCHY_PATH/config/omarchy/shell.json"')"
  comes_back

  key esc
  layer_absent nc77-hub
  reset_desktop
  restore

  # The capture: freshly opened, no cursor.
  park_pointer
  summon power
  say "state: $(hub_state | jq -c '{tab, rows: [.rows[] | if .band then .band else "\(.label)=\(.text // .value)" end], side}')"
  shell_log
  say "$failures check(s) failed"
}

# Puts back what setup changed.
restore() {
  vm_sh 'f=~/.config/omarchy/shell.json
    if [[ -f /tmp/nc77-power/shell.json ]]; then cp /tmp/nc77-power/shell.json "$f.nc77" && mv "$f.nc77" "$f"; else rm -f "$f"; fi
    omarchy-shell shell reloadConfig >/dev/null 2>&1 || true
    if [[ -f /tmp/nc77-power/stay-awake ]]; then mkdir -p ~/.local/state/omarchy/indicators; cp /tmp/nc77-power/stay-awake ~/.local/state/omarchy/indicators/stay-awake
    else omarchy-toggle-idle allow-idle >/dev/null 2>&1 || true; fi
    p=$(cat /tmp/nc77-power/profile 2>/dev/null); [[ -n $p ]] && powerprofilesctl set "$p" >/dev/null 2>&1
    rm -rf ~/.local/state/omarchy/powerprofiles
    [[ -d /tmp/nc77-power/powerprofiles ]] && cp -r /tmp/nc77-power/powerprofiles ~/.local/state/omarchy/powerprofiles
    true'
}

teardown() {
  vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true'
  layer_absent nc77-hub || true
  restore
  reset_desktop
  (( failures == 0 )) || exit 1
}
