# Helpers for the nc77.menu scenes (T06), sourced by tests/scenes/menu*.sh
# after lib.sh. Not a scene itself: tools/shots runs only *.sh. The pointer
# and QMP helpers come from bar-helpers.bash.
# shellcheck shell=bash
# shellcheck source=bar-helpers.bash
source "$NC77_ROOT/tests/scenes/bar-helpers.bash"

menu_log() { echo "menu scene: $*" >&2; }

# The menu's own report (Menu.qml state()): mode, route, rows and where they are.
menu_state() { vm_sh 'omarchy-shell nc77.menu state 2>/dev/null'; }
menu_get() { menu_state | jq -r "$1"; }

# Waits until jq <expr> over the state is true.
menu_is() { wait_for "${2:-8}" "omarchy-shell nc77.menu state | jq -e '$1'"; }

menu_failed=0
mcheck() {
  local what=$1
  shift
  if "$@"; then menu_log "PASS $what"; else menu_log "FAIL $what"; menu_failed=$((menu_failed + 1)); fi
}

# Which plugin answers for omarchy.menu, as the shell sees them.
menu_plugins() {
  menu_log "plugins:"
  vm_sh 'omarchy-shell shell listPlugins 2>/dev/null | jq -c ".[] | select(.id == \"nc77.menu\" or .id == \"omarchy.menu\")"' >&2 || true
}

# Opens the menu at a route through the stock IPC id and waits for its rows.
menu_open() {
  vm_sh "omarchy-shell shell summon omarchy.menu '{\"menu\":\"${1:-root}\"}' >/dev/null"
  if ! layer_present omarchy-menu 15 || ! menu_is '.opened and (.rows | length) > 0' 15; then
    menu_log "the menu did not open with rows. State: $(menu_state || echo unavailable)"
    menu_plugins
    menu_shell_log
    return 1
  fi
}

menu_close() {
  vm_sh 'omarchy-shell shell hide omarchy.menu >/dev/null 2>&1 || true'
  layer_absent omarchy-menu 5 || true
}

menu_shell_log() {
  menu_log "shell log lines about nc77.menu:"
  vm_sh "$shell_log_fn"' shell_log | grep -E "nc77\.menu|plugins/nc77\.menu|Menu\.qml" | tail -n 60' >&2 || true
}

menu_report() {
  menu_log "state: $(menu_state | jq -c . 2>/dev/null || echo unavailable)"
  menu_log "layers: $(vm_sh 'hyprctl layers -j | jq -c "[.. | objects | select(.namespace?) | .namespace]"' 2>/dev/null || echo unavailable)"
  menu_shell_log
}

# Index of the row with this id in the current list, or -1.
row_index() { menu_get "[.rows[].id] | index(\"$1\") // -1"; }

# Centre of the row with this id, "x y", or empty.
row_xy() { menu_get "(.rows[] | select(.id == \"$1\") | .rect) // empty | \"\\(.[0] + .[2] / 2 | floor) \\(.[1] + .[3] / 2 | floor)\""; }

# Centre of the footer hint with this label, "x y", or empty.
hint_xy() { menu_get "(.hintRects[] | select(.label == \"$1\") | .rect) // empty | \"\\(.[0] + .[2] / 2 | floor) \\(.[1] + .[3] / 2 | floor)\""; }

# Points at x y and then moves the VM's mouse a few pixels and back: real
# motion events, which a hyprctl warp alone does not deliver. Both relative
# (PS/2 mouse) and absolute (tablet, 0..32767 over a 1920x1080 output) events
# are sent; the device the VM has takes its own.
hover_at() {
  local x=$1 y=$2 step
  point_at "$x" "$y"
  for step in 4 -4; do
    qmp_send "{\"execute\":\"input-send-event\",\"arguments\":{\"events\":[{\"type\":\"rel\",\"data\":{\"axis\":\"x\",\"value\":$step}},{\"type\":\"rel\",\"data\":{\"axis\":\"y\",\"value\":$step}}]}}"
    sleep 0.2
  done
  for step in 6 0; do
    qmp_send "{\"execute\":\"input-send-event\",\"arguments\":{\"events\":[{\"type\":\"abs\",\"data\":{\"axis\":\"x\",\"value\":$(( (x + step) * 32767 / 1920 ))}},{\"type\":\"abs\",\"data\":{\"axis\":\"y\",\"value\":$(( (y + step) * 32767 / 1080 ))}}]}}"
    sleep 0.2
  done
  sleep 0.3
}

# Moves the keyboard cursor to the row with this id (Down from the top).
cursor_to() {
  local want at
  want=$(row_index "$1")
  if (( want < 0 )); then menu_log "no row $1"; return 1; fi
  at=$(menu_get .selected)
  while (( at < want )); do vm key down; at=$((at + 1)); done
  menu_is ".selected == $want" 5
}

# Types a word into the menu through the VM's keyboard.
type_keys() {
  local word=$1 i
  for (( i = 0; i < ${#word}; i++ )); do vm key "${word:i:1}"; done
}

# Times warm opens through the stock IPC id until the layer is mapped, best of
# three; with "stock" it times upstream's menu instead, with our clone
# disabled for the moment (enabling it again restores ours).
menu_timing() {
  if [[ ${1:-} == stock ]]; then
    vm_sh 'omarchy-plugin-disable nc77.menu >/dev/null 2>&1; sleep 2' || true
    menu_log "timing upstream's omarchy.menu (nc77.menu disabled):"
  fi
  # shellcheck disable=SC2016
  vm_sh 'layer() { hyprctl layers -j | jq -e "[.. | objects | select(.namespace? == \"omarchy-menu\")] | length $1 0" >/dev/null; }
    best=""
    for i in 1 2 3; do
      s=$EPOCHREALTIME
      omarchy-shell shell summon omarchy.menu "{\"menu\":\"root\"}" >/dev/null
      for _ in $(seq 500); do layer ">" && break; done
      e=$EPOCHREALTIME
      ms=$(( (${e/./} - ${s/./}) / 1000 ))
      echo "menu scene: warm open $i: ${ms}ms"
      if [[ -z $best ]] || (( ms < best )); then best=$ms; fi
      omarchy-shell shell hide omarchy.menu >/dev/null
      for _ in $(seq 500); do layer "==" && break; done
      sleep 0.3
    done
    echo "menu scene: best warm open ${best}ms (summon to layer mapped, polled through hyprctl)"' >&2 || true
  if [[ ${1:-} == stock ]]; then
    vm_sh 'omarchy-plugin-enable nc77.menu >/dev/null 2>&1; sleep 2' || true
    menu_is '.opened == false' 10 || true
  fi
}

# qmllint inside the VM on the installed plugin against upstream's shell at
# compat/pin (as tools/check's image has it), with its exit status, and on
# copies of Menu.qml with one of this branch's constructs taken out each:
# tools/check's qmllint fails on this branch with no output at all.
menu_lint() {
  local pin
  pin=$(cat "$NC77_ROOT/compat/pin")
  # shellcheck disable=SC2016
  vm_sh 'pin='"$pin"'
    ql=$(command -v qmllint || ls /usr/lib/qt6/bin/qmllint 2>/dev/null)
    [[ -n $ql ]] || { echo "menu scene: no qmllint in the VM"; exit 0; }
    if [[ ! -d /tmp/nc77-qml/qs ]]; then
      mkdir -p /tmp/nc77-qml /tmp/nc77-up
      curl -fsSL --retry 3 "https://codeload.github.com/basecamp/omarchy/tar.gz/$pin" | tar -xz -C /tmp/nc77-up &&
        mv "/tmp/nc77-up/omarchy-$pin/shell" /tmp/nc77-qml/qs || ln -sfn "$OMARCHY_PATH/shell" /tmp/nc77-qml/qs
    fi
    echo "menu scene: qmllint $("$ql" --version 2>&1 | head -n1), qs from $(readlink -f /tmp/nc77-qml/qs)"
    lint() { local out rc; out=$("$ql" -I /tmp/nc77-qml -W 0 "$1" 2>&1); rc=$?
      echo "menu scene: qmllint $2 exit $rc, $(printf "%s" "$out" | grep -c .) lines"
      printf "%s\n" "$out" | grep -v "hoisted to function scope" | head -n 10 | sed "s/^/menu scene:   /"; }
    # A copy: files appearing in the installed plugin would hot-reload it.
    rm -rf /tmp/nc77-lint && cp -r ~/.config/omarchy/plugins/nc77.menu /tmp/nc77-lint && cd /tmp/nc77-lint || exit 0
    for f in Menu.qml BarWidget.qml kit/NcMenuItem.qml kit/NcMicro.qml; do lint "$PWD/$f" "$f"; done
    v() { sed "$1" Menu.qml > "Menu-$2.qml"; lint "$PWD/Menu-$2.qml" "Menu.qml without $2"; rm -f "Menu-$2.qml"; }
    v "s/x: card.x + card.width - width - Nc.px(Tokens.shape.chamfer.lg)/x: listBox.x + listBox.width/" scrollbar-x
    v "/^  Commons.ShellIpc {/,/^  }/d" state-ipc
    v "/^      Keys.onPressed: function(event) {/,/^      }/d" key-handler
    v "s/^          NcMenuItem {/          NcControl {/" menu-item
    v "s/^          NcTile {/          NcControl {/" tile' >&2 || true
}
