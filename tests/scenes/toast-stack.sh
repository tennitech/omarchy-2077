# The stack (nc77.toasts, T10): newest on top, 12 px apart, at most four
# drawn, then a "+N" chip, against the game's HUD messages stacked at the
# left of job-objectives. Checks: six sent give four cards and "+2"; newest
# on top; the gap; markup in a body is shown as the literal characters; a
# long title without spaces stays one card wide; 50 notifications in a
# second are all taken (count) while the shell keeps answering (IPC round
# trips measured against a baseline taken under the same load on the VM
# without the shell's part), and none is left behind after
# dismissAll (upstream's probe and count). The capture holds the six.
# shellcheck shell=bash disable=SC2034
REF=job-objectives
CROP=1340,20,580,700
REF_CROP=0,380,580,700
SETTLE=1
TOAST_SCENE=toast-stack
# shellcheck source=toast-helpers.bash
source "$NC77_ROOT/tests/scenes/toast-helpers.bash"

# Round trips of 15 pings, in ms, sorted; prints the median and the maximum.
toast_pings() {
  vm_sh 'for _ in $(seq 15); do s=$(date +%s%N); omarchy-shell notifications ping >/dev/null 2>&1; echo $(( ($(date +%s%N) - s) / 1000000 )); sleep 0.05; done' |
    sort -n | awk '{ a[NR] = $1 } END { print a[int((NR + 1) / 2)], a[NR] }'
}

setup() {
  reset_desktop
  toast_park_pointer
  toast_ready || true

  # ---- a flood ----
  local quiet control busy
  quiet=$(toast_pings)
  # The baseline: the same fifty bus calls from the same loop, answered by
  # the bus itself instead of the shell. The pings during it pay what the
  # flood costs the VM (two vCPUs, one sender process per call) but not
  # what it costs the shell, so the slowest of them is the bound's zero.
  vm_sh 'for i in $(seq 50); do busctl --user -- call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus GetNameOwner s org.freedesktop.Notifications >/dev/null; done' &
  control=$(toast_pings)
  wait
  # Fifty in about a second, one after another as a chatty sender would.
  vm_sh 's=$(date +%s%N); for i in $(seq 50); do busctl --user -- call org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.Notifications Notify "susssasa{sv}i" Flood 0 "" "Flood $i" "Line $i" 0 1 urgency y 1 0 >/dev/null; done; echo "sent 50 in $(( ($(date +%s%N) - s) / 1000000 )) ms" >&2' &
  busy=$(toast_pings)
  wait
  sleep 1
  toast_say "ping median/max ms: quiet $quiet, under the same load without the shell $control, during the flood $busy"
  toast_expect "all 50 taken" "$(vm_sh 'omarchy-shell notifications count 2>/dev/null')" 50
  toast_true "four drawn of 50, +46" '(.cards | map(select(.hidden | not)) | length) == 4 and .chip.text == "+46"'
  local qmax=${quiet#* } cmax=${control#* } bmax=${busy#* } base=${quiet#* }
  if [[ $cmax =~ ^[0-9]+$ && $qmax =~ ^[0-9]+$ ]] && (( cmax > qmax )); then base=$cmax; fi
  if [[ $base =~ ^[0-9]+$ && $bmax =~ ^[0-9]+$ ]] && (( bmax - base < 200 )); then
    toast_say "ok      the shell kept answering during the flood (slowest round trip ${bmax} ms, ${base} ms under the same load without the shell, ${qmax} ms quiet)"
  else
    toast_fail "the shell stalled during the flood: slowest round trip ${bmax} ms against ${base} ms under the same load without the shell (${qmax} ms quiet)"
  fi
  vm_sh 'omarchy-shell -q notifications dismissAll >/dev/null 2>&1 || true'
  sleep 1
  toast_expect "none left after dismissAll" "$(vm_sh 'omarchy-shell notifications probe 2>/dev/null' | jq -r .toasts)" 0
  toast_expect "no card delegates left" "$(toast_get '.cards | length')" 0

  # ---- markup and long text ----
  toast_send -a Markup -u 1 -t 0 "<b>Head</b>" '<b>bold</b> <img src="x"> &amp; <a href="javascript:alert(1)">link</a>' >/dev/null
  toast_wait_count 1
  toast_expect "markup in a body is literal" "$(toast_get '.cards[0].body')" 'bold <img src="x"> & link'
  toast_expect "a summary is never markup" "$(toast_get '.cards[0].title')" '<b>Head</b>'
  vm_sh 'omarchy-shell -q notifications dismissAll >/dev/null 2>&1 || true'
  toast_wait_count 0
  toast_send -a Build -u 1 -t 0 "averyveryverylongtitlewithnospacesthatcannotwrapanywhereatallreally" "and a body" >/dev/null
  toast_wait_count 1
  toast_true "a long title keeps the card width" '.cards[0].rect[2] == 460'

  # ---- the capture: six, of every kind ----
  vm_sh 'omarchy-shell -q notifications dismissAll >/dev/null 2>&1 || true'
  toast_wait_count 0
  toast_send -a Calendar -u 1 -t 0 "Design review" "Room 4, in ten minutes" >/dev/null
  toast_send -a Downloads -u 1 -t 0 -H value i 48 "Downloading" "wallpapers.tar" >/dev/null
  toast_send -a Messages -u 1 -c im.received -t 0 "Rowan Vale" "Running late, start without me." >/dev/null
  toast_send -a Mail -u 1 -c email.arrived -t 0 "Ada Park" "Notes from yesterday" >/dev/null
  toast_send -a Backup -u 0 -c transfer.complete -t 0 "Backup complete" >/dev/null
  toast_send -a "Package Manager" -u 1 -t 0 "Update ready" "Fourteen packages" >/dev/null
  toast_wait_count 6
  toast_true "four drawn" '(.cards | map(select(.hidden | not)) | length) == 4'
  toast_expect "the chip" "$(toast_get '.chip.text')" "+2"
  toast_expect "newest on top" "$(toast_get '.cards[0].title')" "Update ready"
  toast_true "12 px apart, top to bottom" '[.cards | map(select(.hidden | not)) | sort_by(.rect[1]) as $c | range(1; $c | length) | $c[.].rect[1] - ($c[. - 1].rect[1] + $c[. - 1].rect[3])] | all(. == 12)'
  toast_finish
}
teardown() { toast_teardown; }
