# The bar survives (T05): a shell restart, a theme switch away and back, and
# 30 s idle in which the shell may start no process (the idea of upstream's
# shell-idle-spawn-test). Each check prints PASS or FAIL; the scene fails
# after its capture if any did. The capture is the bar after all of it.
# shellcheck shell=bash disable=SC2034
REF=inventory
CROP=0,0,1920,96
REF_CROP=0,25,1920,96
SETTLE=1
# shellcheck source=bar-helpers.bash
source "$NC77_ROOT/tests/scenes/bar-helpers.bash"

bar_in_use() { [[ $(vm_sh 'omarchy-shell shell listShellConfig 2>/dev/null | jq -r ".bar.id // \"\""') == nc77.bar ]]; }

# Children the shell starts in 30 s while nothing happens. Prints them.
idle_spawns() {
  # shellcheck disable=SC2016
  vm_sh 'shell=$(pgrep -u "$USER" -x quickshell -n || pgrep -u "$USER" -f "omarchy-shell" -o)
    [[ -n $shell ]] || { echo "no shell process"; exit 1; }
    before=$(ps -o pid= --ppid "$shell" | tr -d " " | sort)
    seen=""
    for _ in $(seq 150); do
      for p in $(ps -o pid= --ppid "$shell" | tr -d " "); do
        grep -qx "$p" <<<"$before" || seen="$seen $p:$(ps -o comm= -p "$p" 2>/dev/null)"
      done
      sleep 0.2
    done
    echo "shell pid $shell; new children:${seen:- none}"
    [[ -z $seen ]]'
}

setup() {
  reset_desktop
  bar_ready
  park_pointer
  vm_sh 'omarchy-restart-shell >/dev/null 2>&1 || true'
  vm_sh 'for _ in $(seq 100); do omarchy-shell shell ping >/dev/null 2>&1 && break; sleep 0.2; done'
  check "the bar is back after omarchy-restart-shell" layer_present nc77-bar 30
  check "bar.id is still nc77.bar after the restart" bar_in_use
  local other
  other=$(vm_sh 'omarchy-theme-list 2>/dev/null' | grep -v 2077 | head -1 || true)
  bar_log "switching the theme to '$other' and back"
  vm_sh "omarchy-theme-set '$other' >/dev/null 2>&1" || bar_log "omarchy-theme-set '$other' failed"
  sleep 3
  check "the bar stays through a theme switch away" layer_present nc77-bar 30
  vm_sh 'omarchy-theme-set omarchy-2077 >/dev/null 2>&1' || bar_log "omarchy-theme-set omarchy-2077 failed"
  sleep 3
  check "the bar stays through the switch back" layer_present nc77-bar 30
  check "bar.id is still nc77.bar after the theme switches" bar_in_use
  sleep 3
  vm_sh 'omarchy-shell notifications dismissAll >/dev/null 2>&1 || true'
  local spawns ok=true
  spawns=$(idle_spawns) || ok=false
  check "no process started in 30 s idle ($spawns)" "$ok"
  bar_report
  bar_log "$bar_checks_failed check(s) failed"
}
teardown() {
  reset_desktop
  (( bar_checks_failed == 0 )) || exit 1
}
