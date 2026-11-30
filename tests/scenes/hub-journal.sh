# The settings hub on JOURNAL (docs/SURFACES.md S09) against the game's
# messages screen (messages-2; the pane's title and rule follow journal).
# Before the capture it checks the tab against the notification service,
# both ways (T09 "Done when"):
#   - three notifications left on screen are listed, unread and live; Del
#     dismisses the selected one and the toast leaves the stack (notifications
#     count, live.json), G its group, C after the question everything;
#   - twelve notifications from four apps are made: eight shown and closed
#     (read), four held back by Do Not Disturb (unread). The tab lists 12 in
#     4 groups with 4 unread, newest first;
#   - moving off a row marks it read; a body that looks like markup is kept
#     as it was sent (regression: the text is plain, never rendered).
# The capture is the freshly opened tab with the newest group open and its
# newest (unread) notification selected. Every check prints "hub-journal:
# ok|FAILED ..." to stderr; any FAILED fails the scene after the capture.
# shellcheck shell=bash disable=SC2034
REF=messages-2
SETTLE=1.5
# The list and the gold block, at 200%.
ZOOM=100,150,1300,500

failures=0
say() { echo "hub-journal: $*" >&2; }
expect() { # expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then say "ok      $1 ($2)"; else say "FAILED  $1: got '$2', wanted '$3'"; failures=$((failures + 1)); if (( failures == 1 )); then diag; fi; fi
}
diag() {
  say "diag: state $(vm_sh 'omarchy-shell nc77.hub state 2>&1 | head -c 1500')"
  say "diag: live $(vm_sh 'head -c 600 ~/.local/state/omarchy/notifications/live.json 2>&1')"
  say "diag: journal $(vm_sh 'cat ~/.local/state/omarchy-2077/journal.json 2>&1 | tr -d "\n" | head -c 600')"
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null | grep -iE "nc77|journal|qml" | tail -25' | sed "s/^/hub-journal: diag log: /" >&2 || true
}
hub_state() { vm_sh 'omarchy-shell nc77.hub state 2>/dev/null'; }
info() { hub_state | jq -r ".info.$1 | tostring"; }
key() { vm key "$1"; sleep 0.3; }
toasts() { vm_sh 'omarchy-shell notifications count 2>/dev/null'; }
live_rows() { vm_sh 'jq length ~/.local/state/omarchy/notifications/live.json 2>/dev/null || echo missing'; }
park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }
# send <app> <summary> <body> [more omarchy-notification-send flags]
send() {
  local app=$1 summary=$2 body=$3; shift 3
  local cmd
  cmd=$(printf 'omarchy-notification-send --app-name %q -u normal %q %q' "$app" "$summary" "$body")
  (( $# )) && cmd+=" $(printf '%q ' "$@")"
  vm_sh "$cmd >/dev/null" || say "send failed: $app / $summary"
  sleep 0.3
}
summon() {
  vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true'
  layer_absent nc77-hub 5 || true
  vm_sh "omarchy-shell shell summon nc77.hub '{\"tab\":\"journal\"}' >/dev/null 2>&1" || say "summon failed"
  layer_present nc77-hub || { diag; return 1; }
  sleep 0.8
}

MARKUP='Use <b>bold</b> & <i>tags</i> here.'

setup() {
  reset_desktop
  park_pointer
  vm_sh 'omarchy-shell notifications setDnd off >/dev/null 2>&1; omarchy-notification-wait 20 >/dev/null 2>&1 || true'
  vm_sh 'mkdir -p ~/.local/state/omarchy-2077; f=~/.local/state/omarchy-2077/journal.json; if [[ -f $f ]]; then cp "$f" /tmp/nc77-journal.json; else rm -f /tmp/nc77-journal.json; fi
    printf "{\"clearedAt\": %s}\n" "$(date +%s)" >"$f"'
  sleep 1.2

  # The toast stack and the journal agree: three cards on screen.
  send Probe "Probe one" "First card on screen."
  send Batch "Batch one" "Second card on screen."
  send Batch "Batch two" "Third card on screen."
  sleep 0.5
  expect "three toasts on screen" "$(toasts)" 3
  summon
  expect "the tab is JOURNAL" "$(hub_state | jq -r .tab)" journal
  expect "the three are listed" "$(info count)" 3
  expect "newest selected first" "$(info selected.summary)" "Batch two"
  expect "an on-screen card is unread" "$(info selected.unread)" true
  expect "and live" "$(info selected.live)" true
  key delete; sleep 0.6
  expect "Del takes it out of the journal" "$(info count)" 2
  expect "Del takes the toast off the stack" "$(toasts)" 2
  expect "and out of live.json" "$(live_rows)" 2
  expect "the selection moves to the next row" "$(info selected.summary)" "Batch one"
  key g; sleep 0.6
  expect "G dismisses the group" "$(info count)" 1
  expect "and its toasts" "$(toasts)" 1
  key c
  expect "C asks first" "$(hub_state | jq -r '.asking.text // "none"')" "Clear all notifications?"
  expect "the question starts on CANCEL" "$(hub_state | jq -r '.asking.focus // "none"')" cancel
  key left; key ret; sleep 0.6
  expect "confirmed, the journal is empty" "$(info count)" 0
  expect "and so is the stack" "$(toasts)" 0
  expect "and live.json" "$(live_rows)" 0
  key esc
  layer_absent nc77-hub || true
  sleep 1.2

  # Twelve from four apps: eight read (shown, then closed), four unread
  # (held back by Do Not Disturb).
  send Calendar "Dentist moved to Thursday" "The appointment is now at 09:30. Bring the new card."
  send Updates "System update ready" "14 packages can be updated. Restart when convenient."
  send Mail "Invoice for November" "Your monthly statement is ready. The total is the same as last month."
  send Chat "Sam: lunch at noon?" "The noodle place by the station, if the rain stops."
  send Calendar "Team sync in 15 minutes" "Room 4B. Agenda: release notes, the backup plan, open questions."
  send Mail "Weekly garden notes" "Tomatoes are in. Somebody left the greenhouse door open again."
  send Updates "Firmware applied" "The keyboard firmware was updated and needs no restart."
  send Chat "Build channel" "$MARKUP"
  sleep 0.5
  vm_sh 'omarchy-shell notifications dismissAll >/dev/null 2>&1'
  sleep 0.5
  vm_sh 'omarchy-shell notifications setDnd on >/dev/null 2>&1'
  send Mail "Re: Rooftop plans" "Fine by me. I will bring the chairs and the long table."
  send Calendar "Moving day reminder" "The van comes at eight. Boxes go down first, plants last."
  send Chat "Ada: are you around?" "I have the files from the archive. Most of it is notes, but one folder is locked and the dates on it do not make sense. Can you take a look tonight?"
  send Chat "Ada: files sent" "Sending you what I found in the archive. Some of it is old, some of it is recent, and somebody tried hard to keep it out of sight. Read it before you call me back." --action Reply true
  vm_sh 'omarchy-shell notifications setDnd off >/dev/null 2>&1'
  sleep 0.8
  expect "nothing new on screen under Do Not Disturb" "$(toasts)" 0

  summon
  say "info: $(hub_state | jq -c .info)"
  expect "twelve listed" "$(info count)" 12
  expect "in four groups" "$(hub_state | jq -r '.info.groups | length')" 4
  expect "four unread" "$(info unread)" 4
  expect "the newest group first" "$(hub_state | jq -r '.info.groups[0].name')" Chat
  expect "the newest notification selected" "$(info selected.summary)" "Ada: files sent"
  expect "its button is offered" "$(hub_state | jq -c .info.selected.actions)" '["Reply"]'
  expect "the hints name the keys" "$(hub_state | jq -c '.hints')" '["ENTER Open","DEL Dismiss","G Dismiss Group","C Clear All"]'

  # Moving off a row marks it read; the markup-shaped body stays literal.
  key down; key down
  expect "two rows down: an older chat" "$(info selected.summary)" "Build channel"
  expect "the markup-shaped body is kept as sent" "$(info selected.body)" "$MARKUP"
  key up
  expect "back on a row left once" "$(info selected.summary)" "Ada: are you around?"
  expect "it is read now" "$(info selected.unread)" false
  expect "two unread left" "$(info unread)" 2
  key esc
  layer_absent nc77-hub || true

  # The capture: freshly opened, nothing read yet.
  vm_sh 'f=~/.local/state/omarchy-2077/journal.json; jq ".seen = []" "$f" >"$f.tmp" && mv "$f.tmp" "$f"'
  park_pointer
  summon
  say "state: $(hub_state | jq -c '.info | {count, unread, items, current}')"
  say "$failures check(s) failed"
}

teardown() {
  vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true; omarchy-shell notifications setDnd off >/dev/null 2>&1 || true'
  layer_absent nc77-hub || true
  vm_sh 'f=~/.local/state/omarchy-2077/journal.json; if [[ -f /tmp/nc77-journal.json ]]; then cp /tmp/nc77-journal.json "$f"; else rm -f "$f"; fi'
  reset_desktop
  (( failures == 0 )) || exit 1
}
