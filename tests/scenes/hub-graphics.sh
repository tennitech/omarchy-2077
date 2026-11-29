# The settings hub on GRAPHICS (docs/SURFACES.md S06) against the game's
# Graphics settings. Before the capture it checks the tab against the files
# and switches it drives (T07 "Done when"):
#   - fx.json written elsewhere shows in the hub within 100 ms;
#   - keys in the hub write fx.json (level and a switch) and flip Omarchy's
#     background intro switch (its toggle file);
#   - the Title Screen row writes title.json and shows a change made by
#     omarchy-2077 title on|off;
#   - the Animations row follows Omarchy's own switch both ways
#     (omarchy-toggle-animations, read back as Hyprland's animations:enabled);
#     what it changed is put back.
# Every check prints "hub-graphics: ok|FAILED ..." to stderr; any FAILED fails
# the scene after the capture.
# shellcheck shell=bash disable=SC2034
REF=graphics
SETTLE=1.5

failures=0
say() { echo "hub-graphics: $*" >&2; }
expect() { # expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then say "ok      $1 ($2)"; else say "FAILED  $1: got '$2', wanted '$3'"; failures=$((failures + 1)); fi
}
hub_state() { vm_sh 'omarchy-shell nc77.hub state 2>/dev/null'; }
row() { hub_state | jq -r --arg l "$1" --arg k "${2:-value}" '[.rows[] | select(.label == $l)] | if length == 0 then "missing" else (.[0][$k] | tostring) end'; }
fxkey() { vm_sh "jq -r '.$1' ~/.config/omarchy-2077/fx.json 2>/dev/null"; }
key() { vm key "$1"; sleep 0.2; }
park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }
# The shell's log lines about the hub (omarchy-launch-shell keeps them in the
# journal under omarchy-shell): QML errors and warnings.
shell_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -iE "nc77\.hub|nc77-hub|plugins/nc77\.hub" | tail -40 | sed "s/^/hub-graphics: log: /" >&2 || true
}
summon() {
  local out
  out=$(vm_sh "omarchy-shell shell summon nc77.hub '{\"tab\":\"$1\"}' 2>&1") || say "summon failed: $out"
  layer_present nc77-hub || { shell_log; return 1; }
  sleep 0.5
}
# Cursor to the n-th row that takes input (0 first), from the tab strip.
to_row() {
  local i
  for i in 1 2 3 4 5 6 7 8 9 10 11 12; do key up; done
  for i in $(seq 0 "$1"); do key down; done
}

setup() {
  reset_desktop
  park_pointer
  # What we change is put back in teardown.
  vm_sh 'f=~/.config/omarchy-2077/fx.json; if [[ -f $f ]]; then cp "$f" /tmp/nc77-fx.json; else rm -f /tmp/nc77-fx.json; fi
    t=~/.local/state/omarchy/toggles/background-intros-off; if [[ -f $t ]]; then touch /tmp/nc77-intro-off; else rm -f /tmp/nc77-intro-off; fi
    f=~/.config/omarchy-2077/title.json; if [[ -f $f ]]; then cp "$f" /tmp/nc77-title.json; else rm -f /tmp/nc77-title.json; fi
    hyprctl -j getoption animations:enabled | jq -r "if has(\"bool\") then .bool else (.int != 0) end" >/tmp/nc77-anim'
  say "before: fx.json $(vm_sh 'cat ~/.config/omarchy-2077/fx.json 2>/dev/null | tr -d "\n " || echo none'), animations $(vm_sh 'cat /tmp/nc77-anim')"

  vm_sh 'mkdir -p ~/.config/omarchy-2077 && echo "{}" >~/.config/omarchy-2077/fx.json'
  summon graphics
  expect "opens on the tab asked for" "$(hub_state | jq -r .tab)" graphics

  # Elsewhere -> hub.
  vm_sh 'echo "{\"level\":\"full\"}" >~/.config/omarchy-2077/fx.json'; sleep 0.1
  expect "fx.json level full shows" "$(row "Effects Level" text)" Full
  expect "full turns Curvature on" "$(row Curvature)" true
  vm_sh 'echo "{\"level\":\"off\"}" >~/.config/omarchy-2077/fx.json'; sleep 0.1
  expect "fx.json level off shows" "$(row "Effects Level" text)" Off
  expect "off turns Scanlines off" "$(row Scanlines)" false

  # Hub -> files, by keys: level Right (off -> subtle), Film Grain Left.
  to_row 0; key right; sleep 0.3
  expect "Right on Effects Level writes subtle" "$(fxkey level)" subtle
  expect "subtle turns Scanlines on" "$(fxkey scanlines)" true
  to_row 1; key left; sleep 0.3
  expect "Left on Film Grain writes false" "$(fxkey filmGrain)" false

  # Login Intro: Omarchy's toggle file.
  local n
  n=$(hub_state | jq '[.rows[] | select(.band == null and .control != "note" and .enabled != false)] | map(.label) | index("Login Intro")')
  to_row "$n"; key left; sleep 1
  expect "Left on Login Intro disables intros" "$(vm_sh '[[ -f ~/.local/state/omarchy/toggles/background-intros-off ]] && echo off || echo on')" off
  key right; sleep 1
  expect "Right on Login Intro enables them" "$(vm_sh '[[ -f ~/.local/state/omarchy/toggles/background-intros-off ]] && echo off || echo on')" on

  vm_sh 'omarchy-theme-bg-intro disable >/dev/null 2>&1'; sleep 0.5
  expect "intros disabled elsewhere show on Login Intro" "$(row "Login Intro")" false
  vm_sh 'omarchy-theme-bg-intro enable >/dev/null 2>&1'; sleep 0.5
  expect "and enabled again" "$(row "Login Intro")" true

  # Title Screen: our title.json, both ways.
  vm_sh 'rm -f ~/.config/omarchy-2077/title.json'; sleep 0.3
  expect "Title Screen is on without title.json" "$(row "Title Screen")" true
  n=$(hub_state | jq '[.rows[] | select(.band == null and .control != "note" and .enabled != false)] | map(.label) | index("Title Screen")')
  to_row "$n"; key left; sleep 0.5
  expect "Left on Title Screen writes enabled false" "$(vm_sh "jq -r '.enabled' ~/.config/omarchy-2077/title.json 2>/dev/null")" false
  vm_sh '"$HOME"/omarchy-2077/bin/omarchy-2077 title on'; sleep 0.5
  expect "omarchy-2077 title on shows on the row" "$(row "Title Screen")" true
  vm_sh '"$HOME"/omarchy-2077/bin/omarchy-2077 title off'; sleep 0.5
  expect "omarchy-2077 title off shows on the row" "$(row "Title Screen")" false
  vm_sh 'rm -f ~/.config/omarchy-2077/title.json'

  # Animations: Omarchy's switch, both ways.
  local was
  was=$(vm_sh 'cat /tmp/nc77-anim')
  expect "Animations shows Hyprland's state" "$(row Animations)" "$was"
  n=$(hub_state | jq '[.rows[] | select(.band == null and .control != "note" and .enabled != false)] | map(.label) | index("Animations")')
  to_row "$n"
  if [[ $was == true ]]; then key left; else key right; fi
  wait_for 10 "[[ \$(hyprctl -j getoption animations:enabled | jq -r 'if has(\"bool\") then .bool else (.int != 0) end') != $was ]]" || true
  expect "the Animations row switches Hyprland's animations" "$(vm_sh 'hyprctl -j getoption animations:enabled | jq -r "if has(\"bool\") then .bool else (.int != 0) end"')" "$([[ $was == true ]] && echo false || echo true)"
  sleep 1
  expect "the row follows" "$(row Animations)" "$([[ $was == true ]] && echo false || echo true)"
  vm_sh "omarchy-toggle-animations $([[ $was == true ]] && echo on || echo off) >/dev/null 2>&1 || true"
  wait_for 10 "[[ \$(hyprctl -j getoption animations:enabled | jq -r 'if has(\"bool\") then .bool else (.int != 0) end') == $was ]]" || true
  sleep 1
  expect "a change made elsewhere shows on the row" "$(row Animations)" "$was"

  # The capture: freshly opened at the default level, no cursor.
  key esc
  layer_absent nc77-hub
  reset_desktop
  vm_sh 'rm -f ~/.config/omarchy-2077/fx.json'
  park_pointer
  summon graphics
  say "state: $(hub_state | jq -c '{tab, fx, rows: [.rows[] | if .band then .band else "\(.label)=\(.text // .value)" end], side}')"
  shell_log
  say "$failures check(s) failed"
}

teardown() {
  vm_sh 'omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true'
  layer_absent nc77-hub || true
  vm_sh 'f=~/.config/omarchy-2077/fx.json; if [[ -f /tmp/nc77-fx.json ]]; then cp /tmp/nc77-fx.json "$f"; else rm -f "$f"; fi
    t=~/.local/state/omarchy/toggles/background-intros-off; if [[ -f /tmp/nc77-intro-off ]]; then mkdir -p "${t%/*}"; touch "$t"; else rm -f "$t"; fi
    f=~/.config/omarchy-2077/title.json; if [[ -f /tmp/nc77-title.json ]]; then cp /tmp/nc77-title.json "$f"; else rm -f "$f"; fi
    true'
  reset_desktop
  (( failures == 0 )) || exit 1
}
