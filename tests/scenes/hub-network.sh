# The settings hub on NETWORK (docs/SURFACES.md S06) against the game's
# Key Bindings list (section bands over rows, one row selected solid). Before
# the capture it checks the tab against the real system and its own keys
# (T08 "Done when"):
#   - wired: the connection the tab shows (name, address) is what
#     NetworkManager (nmcli) and ip report for the VM's NIC;
#   - Enter on the wired row asks through the confirm dialog (focus on
#     CANCEL), Esc answers no and the NIC stays connected (the VM is reached
#     over it, so the scene never disconnects it);
#   - the VM has no Wi-Fi card and no Bluetooth: each section shows its one
#     dim row;
#   - sample networks and devices fed through the test hook
#     (omarchy-shell nc77.hub preview '{...}') show as rows with value, lock
#     and bars; Enter on a secured unknown network asks for a password,
#     F on a saved one asks before forgetting, and the answers reach the tab
#     (info.did). The real Wi-Fi and Bluetooth paths are NOT exercised here.
# The capture is the previewed tab with the cursor on a network row. Every
# check prints "hub-network: ok|FAILED|skipped ..." to stderr; any FAILED
# fails the scene after the capture.
# shellcheck shell=bash disable=SC2034
REF=key-bindings
SETTLE=1.5
# The list, at 200%.
ZOOM=480,150,940,420

failures=0
say() { echo "hub-network: $*" >&2; }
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
  for i in $(seq 16); do key up; done
  for i in $(seq 0 "$1"); do key down; done
}
park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }
shell_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -iE "nc77\.hub|nc77-hub|plugins/nc77\.hub" | tail -40 | sed "s/^/hub-network: log: /" >&2 || true
}
summon() {
  local out
  out=$(vm_sh "omarchy-shell shell summon nc77.hub '{\"tab\":\"$1\"}' 2>&1") || say "summon failed: $out"
  layer_present nc77-hub || { shell_log; return 1; }
  sleep 1
}
preview() { vm_sh "omarchy-shell nc77.hub preview '$1' >/dev/null"; sleep 0.5; }

SAMPLE='{"wifi":[
  {"ssid":"Home Network","signal":82,"secure":true,"known":true,"connected":true},
  {"ssid":"Office 5G","signal":64,"secure":true,"known":false},
  {"ssid":"Studio","signal":48,"secure":true,"known":true},
  {"ssid":"Cafe Guest","signal":30,"secure":false},
  {"ssid":"Library","signal":12,"secure":true}],
 "bluetooth":[
  {"name":"Headphones","address":"00:11:22:33:44:55","paired":true,"connected":true},
  {"name":"Keyboard","address":"00:11:22:33:44:66","paired":true},
  {"name":"Speaker","address":"00:11:22:33:44:77"}]}'

setup() {
  reset_desktop
  park_pointer
  summon network
  say "info: $(hub_state | jq -c .info)"
  expect "opens on the tab asked for" "$(hub_state | jq -r .tab)" network

  # Wired, against NetworkManager and ip.
  local dev con ip
  dev=$(vm_sh "nmcli -t --escape no -f DEVICE,TYPE,STATE device status | awk -F: '\$2==\"ethernet\" && \$3==\"connected\" {print \$1; exit}'")
  if [[ -n $dev ]]; then
    con=$(vm_sh "nmcli -t --escape no -g GENERAL.CONNECTION device show $dev")
    ip=$(vm_sh "ip -4 -o addr show dev $dev | awk '{print \$4; exit}'")
    say "nmcli: $dev '$con' $ip"
    expect "the tab lists the wired device" "$(hub_state | jq -r --arg d "$dev" '.info.wired[] | select(.device == $d) | .device')" "$dev"
    expect "its connection is NetworkManager's" "$(hub_state | jq -r --arg d "$dev" '.info.wired[] | select(.device == $d) | .connection')" "$con"
    expect "its address is ip's" "$(hub_state | jq -r --arg d "$dev" '.info.wired[] | select(.device == $d) | .ip')" "$ip"
    expect "the row shows the address" "$(row "$con" text)" "${ip%/*}"
    expect "the row is live" "$(row "$con" active)" true

    # Enter asks first; Esc keeps the connection.
    to_stop "$(stop_of "$con")"
    expect "hint offers Disconnect" "$(hub_state | jq -r '.hints[0]')" "ENTER Disconnect"
    key ret; sleep 0.5
    expect "Enter on the wired row asks" "$(hub_state | jq -r '.asking.text // "none"')" "Disconnect from $con?"
    expect "the dialog starts on CANCEL" "$(hub_state | jq -r '.asking.focus // "none"')" cancel
    key esc; sleep 0.8
    expect "Esc closes the question" "$(hub_state | jq -r '.asking // "none"')" none
    expect "the NIC stays connected" "$(vm_sh "nmcli -t -g GENERAL.STATE device show $dev | cut -d' ' -f1")" 100
  else
    say "skipped wired checks: no connected ethernet device ($(vm_sh 'nmcli device status 2>&1 | tr "\n" ";"'))"
  fi

  # Missing hardware: one dim row each.
  if [[ $(hub_state | jq -r '.info.wifiDevice') == null ]]; then
    expect "no Wi-Fi card: one dim row" "$(row "No Wi-Fi adapter on this machine" control)" note
  else
    say "skipped: the VM has a Wi-Fi device"
  fi
  if [[ $(hub_state | jq -r '.info.bluetooth') == null ]]; then
    expect "no Bluetooth: one dim row" "$(row "No Bluetooth adapter on this machine" control)" note
  fi
  expect "no VPN set up: one dim row" "$(row "No VPN connection is set up" control)" note

  # Sample rows through the test hook.
  preview "$(jq -c . <<<"$SAMPLE")"
  expect "preview on" "$(hub_state | jq -r .preview)" true
  expect "networks listed, connected first" "$(hub_state | jq -c '.info.networks')" '["Home Network","Studio","Office 5G","Cafe Guest","Library"]'
  expect "connected network says so" "$(row "Home Network" text)" Connected
  expect "its bars" "$(row "Home Network" bars)" 4
  expect "a secured network is locked" "$(row "Office 5G" locked)" true
  expect "an open one is not" "$(row "Cafe Guest" locked)" false
  expect "weak signal, one bar" "$(row "Library" bars)" 1
  expect "devices listed" "$(row Headphones text)" Connected

  to_stop "$(stop_of "Office 5G")"
  key ret; sleep 0.5
  expect "Enter on a secured unknown network asks for a password" "$(hub_state | jq -r '.asking.input // "none"')" password
  key a; key b; key c; key ret; sleep 0.8
  expect "the answer reaches the tab (no secret kept)" "$(hub_state | jq -r .info.did)" "connect Office 5G with a password"
  to_stop "$(stop_of "Studio")"
  expect "a saved network offers Forget" "$(hub_state | jq -r '.hints | join(",")')" "ENTER Connect,F Forget"
  key f; sleep 0.5
  expect "F asks before forgetting" "$(hub_state | jq -r '.asking.text // "none"')" "Forget Studio?"
  key left; key ret; sleep 0.8
  expect "confirmed, the tab forgets it" "$(hub_state | jq -r .info.did)" "forget Studio"

  # The capture: the cursor on a network, so the selected row shows.
  to_stop "$(stop_of "Office 5G")"
  park_pointer
  say "state: $(hub_state | jq -c '{tab, rows: [.rows[] | if .band then .band else "\(.label)=\(.text // .value)" end], hints}')"
  shell_log
  say "$failures check(s) failed"
}

teardown() {
  vm_sh "omarchy-shell nc77.hub preview '{}' >/dev/null 2>&1 || true"
  vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true'
  layer_absent nc77-hub || true
  reset_desktop
  (( failures == 0 )) || exit 1
}
