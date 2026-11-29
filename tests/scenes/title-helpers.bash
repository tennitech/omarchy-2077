# Helpers for the title splash scenes (T12), sourced by title*.sh.
# shellcheck shell=bash
# shellcheck source=tests/scenes/bar-helpers.bash
source "$NC77_ROOT/tests/scenes/bar-helpers.bash"

title_log() { echo "title scene: $*" >&2; }
title_state() { vm_sh 'omarchy-shell nc77.title state 2>/dev/null'; }
title_stage() { title_state | jq -r '.stage // "none"' 2>/dev/null || echo none; }
title_failures=0
title_expect() { # title_expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then title_log "ok      $1 ($2)"; else title_log "FAILED  $1: got '$2', wanted '$3'"; title_failures=$((title_failures + 1)); fi
}
title_shell_log() {
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null || journalctl -b -t omarchy-shell --no-pager -o cat 2>/dev/null' |
    grep -iE "nc77\.title|nc77-title|plugins/nc77\.title" | tail -40 | sed "s/^/title scene: log: /" >&2 || true
}
# title_summon '<payload json>': up, with its art decoded.
title_summon() {
  local out
  out=$(vm_sh "omarchy-shell shell summon nc77.title '$1' 2>&1") || title_log "summon failed: $out"
  layer_present nc77-title 20 || { title_shell_log; return 1; }
  wait_for 20 "omarchy-shell nc77.title state | jq -e '.ready'" || { title_log "art not decoded: $(title_state)"; title_shell_log; return 1; }
}
title_hide() {
  vm_sh 'omarchy-shell shell hide nc77.title >/dev/null 2>&1 || true'
  layer_absent nc77-title || true
}
title_gone() { if layer_absent nc77-title "${1:-15}" 2>/dev/null; then echo gone; else echo "still up ($(title_stage))"; fi; }
