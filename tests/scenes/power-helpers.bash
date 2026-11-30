# Helpers for the nc77.power scenes (T11), sourced by tests/scenes/power-*.sh
# after lib.sh. Not a scene itself: tools/shots runs only *.sh. The pointer
# and QMP helpers come from bar-helpers.bash (through menu-helpers.bash).
#
# THE TEST HOOK. These scenes must never power off, reboot, suspend, lock or
# log out the VM. While the file $XDG_RUNTIME_DIR/nc77-power-dry-run exists,
# nc77.power appends the command a row would run to it instead of running it
# (Power.qml, "Test hook"). power_hook_on creates it before anything is
# summoned and checks the shell sees the same runtime directory;
# power_hook_off removes it. Every check of an issued command reads it.
# shellcheck shell=bash
# shellcheck source=menu-helpers.bash
source "$NC77_ROOT/tests/scenes/menu-helpers.bash"

power_log() { echo "power scene: $*" >&2; }

power_failed=0
pcheck() {
  local what=$1
  shift
  if "$@"; then power_log "PASS $what"; else power_log "FAIL $what"; power_failed=$((power_failed + 1)); fi
}

power_state() { vm_sh 'omarchy-shell nc77.power state 2>/dev/null'; }
power_get() { power_state | jq -r "$1"; }
# Waits until jq <expr> over the state is true.
power_is() { wait_for "${2:-8}" "omarchy-shell nc77.power state | jq -e '$1'"; }

# The hook file, in the runtime directory of the running shell.
hook_dir() { vm_sh 'pid=$(pgrep -u "$(id -u)" -f "[o]marchy-shell" | head -1); d=$(tr "\0" "\n" < "/proc/$pid/environ" 2>/dev/null | sed -n "s/^XDG_RUNTIME_DIR=//p"); echo "${d:-/run/user/$(id -u)}"'; }
power_hook=""
power_hook_on() {
  local dir
  dir=$(hook_dir)
  power_hook="$dir/nc77-power-dry-run"
  power_log "test hook: $power_hook (commands are recorded there, not run)"
  vm_sh ": > '$power_hook'"
  vm_sh "test -e '$power_hook'" || { power_log "FAIL could not create the test hook; stopping before anything is issued"; exit 1; }
}
power_hook_off() {
  [[ -n $power_hook ]] && vm_sh "rm -f '$power_hook'"
  return 0
}
# The commands recorded since the hook was cleared, one per line.
power_issued() { vm_sh "cat '$power_hook' 2>/dev/null"; }
power_clear_issued() { vm_sh ": > '$power_hook'"; }
# issued <command>: the hook recorded exactly this command, alone.
issued() { wait_for 5 "[ \"\$(cat '$power_hook')\" = \"$1\" ]"; }
nothing_issued() { sleep 0.5; [[ -z $(power_issued) ]]; }

# What Omarchy's System menu runs for an entry: its action from the shipped
# menu, with the user's extension over it, comments and trailing commas
# stripped as the menu strips them.
upstream_action() {
  vm_sh "for f in \"\$OMARCHY_PATH/default/omarchy/omarchy-menu.jsonc\" \"\${OMARCHY_PATH:-/usr/share/omarchy}/default/omarchy/omarchy-menu.jsonc\" \"\$HOME/.config/omarchy/extensions/omarchy-menu.jsonc\"; do
      [ -f \"\$f\" ] && sed '/^[[:space:]]*\/\//d' \"\$f\" | perl -0pe 's/,(\\s*[}\\]])/\$1/g' | jq -r --arg id '$1' '.[\$id].action // empty' 2>/dev/null
    done | tail -1"
}

power_open() {
  vm_sh 'omarchy-shell shell summon nc77.power >/dev/null'
  if ! layer_present nc77-power 15 || ! power_is '.opened and .guards == "done" and (.rows | length) > 0' 15; then
    power_log "the session menu did not open with rows. State: $(power_state || echo unavailable)"
    power_shell_log
    return 1
  fi
  # The window takes the keyboard once its content is revealed.
  power_is '.focus == "menu"' 5 || power_log "note: menu not focused yet: $(power_state | jq -c '{focus, cursor}')"
}

power_close() {
  vm_sh 'omarchy-shell shell hide nc77.power >/dev/null 2>&1 || true'
  layer_absent nc77-power 5 || true
}

power_shell_log() {
  # If the shell does not answer: what its threads are waiting in.
  vm_sh 'omarchy-shell shell ping >/dev/null 2>&1 && exit 0
    pid=$(pgrep -u "$(id -u)" -f "[o]marchy-shell" | head -1)
    echo "shell $pid not answering; state $(sed -n "s/^State:\t//p" /proc/$pid/status)"
    for t in /proc/$pid/task/*; do echo "  thread ${t##*/} $(cat $t/comm) wchan $(cat $t/wchan 2>/dev/null) $(sed -n "s/^State:\t//p" $t/status)"; done' 2>/dev/null | sed 's/^/power scene: /' >&2 || true
  power_log "shell log lines about nc77.power:"
  vm_sh "$shell_log_fn"' shell_log | grep -E "nc77\.power|plugins/nc77\.power|Power\.qml" | tail -n 40' >&2 || true
}

# Index and centre of the row with this id.
power_row() { power_get "[.rows[].id] | index(\"$1\") // -1"; }
power_row_xy() { power_get "(.rows[] | select(.id == \"$1\") | .rect) // empty | \"\\(.[0] + .[2] / 2 | floor) \\(.[1] + .[3] / 2 | floor)\""; }

# Puts the keyboard cursor on the row with this id (Home, then Down).
power_cursor_to() {
  local want i
  want=$(power_row "$1")
  (( want >= 0 )) || { power_log "no row $1"; return 1; }
  vm key down
  vm key home
  for (( i = 0; i < want; i++ )); do vm key down; done
  power_is ".cursor == $want" 5
}
