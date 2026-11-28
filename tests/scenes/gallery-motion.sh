# The kit gallery's Motion page (T20): every kit motion component replaying
# on a loop (first replay 0.3 s after the page is shown, then every 2.6 s).
# Made for recording: MOTION_SECS=8 tools/shots motion gallery-motion.
#
# The VM renders on the CPU, so Omarchy turns Hyprland's animations off for
# the session, and the shell's Style.duration() then returns 0 (upstream
# shell/Commons/Style.qml: reduceMotion is `hyprctl getoption
# animations:enabled` being false, read at start and again on Hyprland's
# `configreloaded` event). The page then sits in its end states. For the
# recording, action turns animations on (see anim_script for the order of
# attempts) and teardown puts back exactly what it changed. The still
# (setup) leaves animations as they are, so it shows the end states.
#
# As a still it is only a smoke test that the page loads: REF is the screen
# the menu-row motion comes from, not a match for the page.
# shellcheck shell=bash disable=SC2034
REF=main-menu
SETTLE=1.5

# Runs in the guest with `mode` set to on, off or diag. Prints its log and
# diagnostics to stderr; with on, exits 1 if nothing turned animations on.
#
# on: records the state first (/tmp/nc77-motion-anim*), then tries, stopping
#   at the first that makes getoption report true within 6 s:
#   a. omarchy-toggle-animations on (Appearance's switch; it reloads, so
#      Style re-reads),
#   b. the files that switch works through, by hand: create
#      toggles/animations-without-gpu (lifts default/hypr/software-rendering.lua),
#      remove toggles/hypr/no-animations.lua, then hyprctl reload,
#   c. at run time: hyprctl eval 'hl.config(...)', or hyprctl keyword on a
#      Hyprland without Lua. A reload would undo it and nothing else makes
#      Style re-read, so the shell is restarted (omarchy-restart-shell) and
#      reads the value at start.
# off: puts the two toggle files back byte for byte as recorded (created,
#   removed or restored from the saved copy) and reloads Hyprland, which also
#   undoes (c) and makes Style re-read. Never fails.
# shellcheck disable=SC2016
anim_script='
state=/tmp/nc77-motion-anim
t=$HOME/.local/state/omarchy/toggles
log() { echo "gallery-motion: $*" >&2; }
for d in "${OMARCHY_PATH:-}/bin" /usr/share/omarchy/bin "$HOME/.local/share/omarchy/bin"; do
  [[ -n $d && -d $d && ":$PATH:" != *":$d:"* ]] && PATH=$PATH:$d
done
anim_json() { hyprctl -j getoption animations:enabled 2>&1; }
# true, false or unknown, from either JSON shape getoption has had.
anim() {
  anim_json | jq -r "if has(\"bool\") then (.bool | tostring) elif has(\"int\") then ((.int != 0) | tostring) else \"unknown\" end" 2>/dev/null || echo unknown
}
wait_on() {
  local i
  for i in $(seq 30); do [[ $(anim) == true ]] && return 0; sleep 0.2; done
  return 1
}
diag() {
  log "--- diagnostics ($1)"
  log "getoption animations:enabled: $(anim_json | tr -d "\n")"
  log "hyprland: $(hyprctl version 2>/dev/null | head -1)"
  log "omarchy: $(omarchy-version 2>/dev/null || cat "${OMARCHY_PATH:-/nonexistent}/version" 2>/dev/null || echo unknown)"
  log "OMARCHY_PATH=${OMARCHY_PATH:-unset}"
  log "commands: $(compgen -c | grep -E "omarchy.*(anim|toggle|software)" | sort -u | tr "\n" " ")"
  log "in \$OMARCHY_PATH/bin: $(ls "${OMARCHY_PATH:-/nonexistent}/bin" 2>/dev/null | grep -iE "anim|toggle|software" | tr "\n" " ")"
  log "software-rendering marker: $(ls "${XDG_RUNTIME_DIR:-/nonexistent}/hypr/${HYPRLAND_INSTANCE_SIGNATURE:-none}/omarchy-software-rendering" 2>&1)"
  ls -la "$t" "$t/hypr" "$HOME/.config/omarchy/toggles" 2>&1 | sed "s/^/gallery-motion:   /" >&2
  grep -rn animations "${OMARCHY_PATH:-/nonexistent}/default/hypr" 2>/dev/null | head -12 | sed "s/^/gallery-motion:   /" >&2
  log "---"
}

case $mode in
diag) diag "now" ;;
on)
  diag "before"
  if [[ $(anim) == true ]]; then
    log "animations already on; nothing to change"
    echo none >$state
    exit 0
  fi
  rm -f $state.gpu $state.flag $state.flag-copy
  [[ -e $t/animations-without-gpu ]] && touch $state.gpu
  if [[ -e $t/hypr/no-animations.lua ]]; then touch $state.flag; cp "$t/hypr/no-animations.lua" $state.flag-copy; fi
  echo changed >$state
  if command -v omarchy-toggle-animations >/dev/null; then
    omarchy-toggle-animations on >/dev/null 2>&1
    if wait_on; then log "on via (a) omarchy-toggle-animations"; exit 0; fi
    log "(a) omarchy-toggle-animations ran, animations still $(anim)"
  else
    log "(a) no omarchy-toggle-animations"
  fi
  mkdir -p "$t/hypr"
  touch "$t/animations-without-gpu"
  rm -f "$t/hypr/no-animations.lua"
  hyprctl reload >/dev/null 2>&1
  if wait_on; then log "on via (b) toggle files and hyprctl reload"; exit 0; fi
  log "(b) toggle files and reload: animations still $(anim)"
  hyprctl eval "hl.config({ animations = { enabled = true } })" >/dev/null 2>&1 ||
    hyprctl keyword animations:enabled true >/dev/null 2>&1
  if wait_on; then
    if command -v omarchy-restart-shell >/dev/null; then
      omarchy-restart-shell >/dev/null 2>&1
      for _ in $(seq 75); do omarchy-shell shell list >/dev/null 2>&1 && break; sleep 0.2; done
      log "on via (c) runtime config; shell restarted so Style reads it"
    else
      log "on via (c) runtime config, but no omarchy-restart-shell: Style may still read animations as off"
    fi
    exit 0
  fi
  log "(c) runtime config: animations still $(anim)"
  log "FAILED: no way turned animations on"
  diag "after"
  exit 1
  ;;
off)
  [[ -e $state ]] || exit 0
  if [[ $(cat $state) == changed ]]; then
    mkdir -p "$t/hypr"
    if [[ -e $state.gpu ]]; then touch "$t/animations-without-gpu"; else rm -f "$t/animations-without-gpu"; fi
    if [[ -e $state.flag ]]; then cp $state.flag-copy "$t/hypr/no-animations.lua"; else rm -f "$t/hypr/no-animations.lua"; fi
    hyprctl reload >/dev/null 2>&1
    log "restored the animation toggles; animations now $(anim)"
  fi
  rm -f $state $state.gpu $state.flag $state.flag-copy
  exit 0
  ;;
esac
'

anim_mode() { vm_sh "mode=$1; $anim_script"; }

# The page's number is its line in pages.tsv, so pages added before it
# do not break the scene.
motion_page() { grep -n -x 'motion' "$NC77_ROOT/shell/plugins/nc77.gallery/pages.tsv" | cut -d: -f1; }

summon_motion() {
  vm_sh "omarchy-shell shell summon nc77.gallery '{\"page\":$(motion_page)}' >/dev/null"
  layer_present nc77-gallery
}

park_pointer() {
  vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'
}

setup() {
  reset_desktop
  park_pointer
  summon_motion
}
# The page's own loop does the replaying, so the recording only needs the
# page up: no hide and re-summon. With animations on before the page is
# shown, the loop starts as soon as it is.
action() {
  anim_mode on
  # A toggle may announce itself; keep the toast out of the recording.
  sleep 1
  vm_sh 'omarchy-shell notifications dismissAll >/dev/null 2>&1 || true'
  park_pointer
  summon_motion
  # The page is mapped before it is first painted; the recording's
  # MOTION_SECS start after this.
  sleep 1
}
teardown() {
  vm_sh 'omarchy-shell shell hide nc77.gallery >/dev/null 2>&1 || true'
  anim_mode off || true
  vm_sh 'omarchy-shell notifications dismissAll >/dev/null 2>&1 || true'
}
