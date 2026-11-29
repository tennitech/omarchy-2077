# The settings hub on KEY BINDINGS (docs/SURFACES.md S06, S30) against the
# game's Key Bindings settings. Before the capture it checks the tab against
# Omarchy's own list (T08 "Done when"):
#   - every binding `omarchy-menu-keybindings --print` lists is a row, under a
#     band named for the file that declares it, and a known one carries its
#     keys (Terminal: SUPER + RETURN);
#   - typing in the filter (the cursor on it takes the keys) narrows the rows
#     to the ones the menu's list matches, a filter nothing matches says so,
#     and F1 clears it;
#   - Z opens the user's bindings file in the editor.
# Every check prints "hub-keybindings: ok|FAILED ..." to stderr; any FAILED
# fails the scene after the capture.
# shellcheck shell=bash disable=SC2034
REF=key-bindings
SETTLE=1.5
# The first band and its rows, at 200%.
ZOOM=480,150,940,300

failures=0
say() { echo "hub-keybindings: $*" >&2; }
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
# An IPC failure ("omarchy-shell is not responding") goes to the log.
hub_state() { vm_sh 'omarchy-shell nc77.hub state'; }
row() { hub_state | jq -r --arg l "$1" --arg k "${2:-value}" '[.rows[] | select(.label == $l)] | if length == 0 then "missing" else (.[0][$k] | tostring) end'; }
key() { vm key "$1"; sleep 0.15; }
# Types into the filter one key at a time, each sent once the one before
# shows in the filter: keys sent while the one before is still on its way
# can reach the field out of order (seen as "owrkspace"). The text is
# checked by the caller, as before.
type_text() {
  local c typed
  typed=$(hub_state | jq -r '.info.filter // ""')
  for c in $(grep -o . <<<"$1"); do
    key "$c"
    typed+=$c
    wait_for 10 "omarchy-shell nc77.hub state | jq -e --arg f '$typed' '.info.filter == \$f'" ||
      say "typing: '$c' did not show; the filter is '$(hub_state | jq -r .info.filter)', wanted '$typed'"
  done
}
park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }
shell_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -iE "nc77\.hub|nc77-hub|plugins/nc77\.hub" | tail -40 | sed "s/^/hub-keybindings: log: /" >&2 || true
}
summon() {
  local out
  out=$(vm_sh "omarchy-shell shell summon nc77.hub '{\"tab\":\"$1\"}' 2>&1") || say "summon failed: $out"
  layer_present nc77-hub || { shell_log; return 1; }
  wait_for 30 "omarchy-shell nc77.hub state | jq -e '.opened == true and .info.read == true'" || say "the list was not read in 30 s"
  # Once read, the shell makes a row for each of the ~250 bindings and does
  # not answer until it is done: the checks start once it answers again.
  shell_ready 30 || true
  sleep 0.8
}

setup() {
  reset_desktop
  park_pointer
  local t0=$SECONDS
  summon keybindings
  say "open and read in $(( SECONDS - t0 )) s"
  expect "opens on the tab asked for" "$(hub_state | jq -r .tab)" keybindings
  say "info: $(hub_state | jq -c '.info | {total, matching, groups}')"

  # The rows are Omarchy's list.
  local listed
  listed=$(vm_sh "omarchy-menu-keybindings --print 2>/dev/null | grep -c ' → '")
  expect "one row per binding the keybindings menu lists" "$(hub_state | jq -r .info.total)" "$listed"
  expect "every one is shown" "$(hub_state | jq '[.rows[] | select(.control == "keys")] | length')" "$listed"
  expect "Terminal carries its keys" "$(row Terminal text)" "SUPER + RETURN"
  expect "Terminal is under the Applications band" "$(hub_state | jq -r '[.rows[] | if .band then "#" + .band else .label end] | . as $r | [range(0; index("Terminal"))] | map($r[.] | select(startswith("#"))) | last')" "#Applications"
  expect "Switch to workspace 1 is under Tiling" "$(hub_state | jq -r '[.rows[] | if .band then "#" + .band else .label end] | . as $r | [range(0; index("Switch to workspace 1"))] | map($r[.] | select(startswith("#"))) | last')" "#Tiling"

  # The filter: Down puts the cursor on it, and typing goes to it.
  key down
  expect "cursor on the filter" "$(hub_state | jq -r .cursor)" 0
  type_text workspace
  expect "the filter takes the typing" "$(hub_state | jq -r .info.filter)" workspace
  local wanted
  wanted=$(vm_sh "omarchy-menu-keybindings --print 2>/dev/null | grep ' → ' | grep -ci workspace")
  expect "it narrows the list to the matching bindings" "$(hub_state | jq -r .info.matching)" "$wanted"
  expect "the rows shown are those" "$(hub_state | jq '[.rows[] | select(.control == "keys")] | length')" "$wanted"
  expect "every row shown matches" "$(hub_state | jq '[.rows[] | select(.control == "keys") | select((.label + " " + .text) | test("workspace"; "i") | not)] | length')" 0
  expect "the Applications band is hidden" "$(hub_state | jq '[.rows[] | select(.band == "Applications")] | length')" 0
  key ctrl-a; key backspace; sleep 0.3
  expect "cleared, every binding is back" "$(hub_state | jq -r .info.matching)" "$listed"
  type_text zqzq
  expect "a filter nothing matches says so" "$(row "No binding matches" control)" note
  key f1; sleep 0.3
  expect "F1 clears the filter" "$(hub_state | jq -r .info.filter)" ""
  expect "and every binding is back" "$(hub_state | jq '[.rows[] | select(.control == "keys")] | length')" "$listed"

  # Z opens the bindings file in the editor (from the tab strip: on the
  # filter Z is a letter).
  key up
  key z; sleep 0.5
  layer_absent nc77-hub
  # The editor runs in a terminal titled by the terminal, so the file is
  # looked for among the processes.
  if wait_for 30 "pgrep -af 'hypr/bindings.lua' | grep -v pgrep"; then
    expect "Z opens bindings.lua in the editor" yes yes
  else
    say "windows: $(vm_sh 'hyprctl clients -j | jq -c "[.[] | {class, title}]"')"
    expect "Z opens bindings.lua in the editor" no yes
  fi
  reset_desktop

  # The capture: freshly opened, no cursor.
  park_pointer
  summon keybindings
  say "state: $(hub_state | jq -c '{tab, rows: [.rows[:16][] | if .band then .band else "\(.label)=\(.text // .value)" end], side}')"
  shell_log
  say "$failures check(s) failed"
}

teardown() {
  vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true'
  layer_absent nc77-hub || true
  reset_desktop
  (( failures == 0 )) || exit 1
}
