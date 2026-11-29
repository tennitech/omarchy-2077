# Shared by the fx-off, fx-subtle and fx-full scenes (T14), host side.
#
# The same desktop at each FX level: the settings hub on GRAPHICS, against
# the game's Graphics screen. Newer Hyprland leaves its screen shader out of
# screencopy, so grim (what tools/shots captures) may not show it: these
# scenes capture through QEMU's own screendump instead, which reads the
# output the guest scans out, and put that in place of the grim capture
# (out/scenes/<name>.png, out/sxs/<name>.png). The grim capture is kept as
# out/fx/<name>-grim.png: next to the screendump it shows whether
# screenshots carry the shader (the Omarchy 4.5 image's Hyprland: they do).
#
# Before the capture each scene checks and prints, as "<name>: ok|FAILED ...":
#   - the level is set by `omarchy-2077 fx <level>` and read back from
#     Hyprland (decoration:screen_shader), and again after `hyprctl reload`;
#   - where each dot of tests/fixtures/fx-grid.qml shows on screen against
#     where it was drawn: the pointer offset (out/fx/<name>-grid*.png);
#   - Hyprland's debug overlay, for the frame time at the level (out/fx/<name>-overlay.png);
#   - 300% crops of ours next to the reference (out/fx/<name>-zoom-*.png) and
#     the row brightness folded by the scanline period.
# The test VM renders on the CPU, where Omarchy turns animations off and with
# them our effects: the scenes turn animations on for their run and put the
# switch back afterwards.
# shellcheck shell=bash disable=SC2034

REF=graphics
SETTLE=1

fx_name=""
fx_failures=0
fx_dir=${out:-$NC77_ROOT/out}/fx
fx_vm_state=${NC77_VM_STATE:-$HOME/.local/state/omarchy-2077/vm}
# Run in the guest, where the tree sits in the home directory.
fx_cli='"$HOME/omarchy-2077/bin/omarchy-2077" fx'

say() { echo "$fx_name: [$(date +%T)] $*" >&2; }
expect() { # expect <what> <got> <wanted>
  if [[ $2 == "$3" ]]; then say "ok      $1 ($2)"; else say "FAILED  $1: got '$2', wanted '$3'"; fx_failures=$((fx_failures + 1)); fi
}
park_pointer() { vm_sh 'hyprctl dispatch "hl.dsp.cursor.move({ x = 100000, y = 100000 })" >/dev/null 2>&1 || true'; }
# Every guest command is bounded, so a stuck one shows in the log as a gap
# and a timeout instead of eating the scenes job's time limit.
vm_sh() { timeout "${FX_TIMEOUT:-90}" "$NC77_ROOT/tools/vm" sh "$@"; }
# Hyprland's animations:enabled, "true" or "false" (Omarchy's toggle and a
# CPU-rendered session both clear it).
animations() { vm_sh 'hyprctl -j getoption animations:enabled | jq -r "if has(\"bool\") then .bool else (.int != 0) end"'; }
measure() { python3 "$NC77_ROOT/tests/scenes/fx-measure.py" "$@"; }

# The screen shader Hyprland has, as a file name ("none" for none).
readback() {
  local s
  s=$(vm_sh 'hyprctl -j getoption decoration:screen_shader | jq -r ".str // empty"')
  [[ -z $s || $s == "[[EMPTY]]" ]] && s=none
  echo "${s##*/}"
}

# screendump <out.png>: the output as QEMU shows it, screen shader included.
screendump() {
  local dest=$1 tmp
  tmp=$fx_vm_state/dump-$RANDOM.png
  { echo '{"execute":"qmp_capabilities"}'
    jq -cn --arg f "$tmp" '{execute: "screendump", arguments: {filename: $f, format: "png"}}'
    sleep 1; } | timeout 20 socat - "UNIX-CONNECT:$fx_vm_state/qmp.sock" >/dev/null
  for _ in $(seq 50); do [[ -s $tmp ]] && break; sleep 0.1; done
  [[ -s $tmp ]] || { say "FAILED  screendump"; fx_failures=$((fx_failures + 1)); return 1; }
  mkdir -p "$(dirname "$dest")"
  mv "$tmp" "$dest"
}

# Hyprland's and the shell's lines about shaders, for the record.
shader_log() {
  vm_sh 'grep -iE "screen.?shader|shader.*(error|fail)" "$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/hyprland.log" 2>/dev/null | tail -8' |
    sed "s/^/$fx_name: hyprland log: /" >&2 || true
  vm_sh 'journalctl --user -b -t omarchy-shell --no-pager -o cat 2>/dev/null | grep -iE "shader|qsb" | tail -8' |
    sed "s/^/$fx_name: shell log: /" >&2 || true
}

fx_setup() {
  local level=$1 want
  fx_name=fx-$level
  mkdir -p "$fx_dir"
  reset_desktop
  park_pointer
  # Put back in teardown: fx.json, and Omarchy's animations switch.
  vm_sh 'f=~/.config/omarchy-2077/fx.json; if [[ -f $f ]]; then cp "$f" /tmp/nc77-fx-saved.json; else rm -f /tmp/nc77-fx-saved.json; fi
    true'
  [[ $(animations) == true ]] && vm_sh 'echo on >/tmp/nc77-fx-anim' || vm_sh 'echo off >/tmp/nc77-fx-anim'
  # Level off needs no animations; the others are held off without them.
  if [[ $level != off ]]; then
    if [[ $(animations) != true ]]; then
      say "turning animations on"
      vm_sh 'timeout 60 omarchy-toggle-animations on >/dev/null 2>&1 || true'
      sleep 2
    fi
    expect "animations on for the run" "$(animations)" true
  fi
  vm_sh 'omarchy-shell notifications dismissAll >/dev/null 2>&1 || true'

  vm_sh "$fx_cli $level"
  say "omarchy-2077 fx: $(vm_sh "$fx_cli" | tr '\n' ';')"
  want=none
  [[ $level == off ]] || want=screen-$level.frag
  expect "Hyprland's screen shader at level $level" "$(readback)" "$want"
  vm_sh 'hyprctl reload >/dev/null'; sleep 2
  expect "after hyprctl reload" "$(readback)" "$want"
  expect "damage tracking" "$(vm_sh 'hyprctl -j getoption debug:damage_tracking | jq -r .int')" "$([[ $level == full ]] && echo 1 || echo 2)"
  say "$(vm_sh 'hyprctl version | head -1')"
  shader_log

  # A switch turned off in fx.json reaches the shader; safe mode loads none.
  if [[ $level == full ]]; then
    vm_sh 'f=~/.config/omarchy-2077/fx.json; jq ".scanlines = false" "$f" >/tmp/nc77-fx.json && cp /tmp/nc77-fx.json "$f"'
    vm_sh "$fx_cli apply"
    expect "Scanlines off in fx.json defines NC_SCANLINES 0.0" \
      "$(vm_sh 'grep -c "^#define NC_SCANLINES 0.0" ~/.local/state/omarchy-2077/fx/screen-*.frag')" 1
    vm_sh "$fx_cli $level"
  fi
  if [[ $level == subtle ]]; then
    vm_sh 'mkdir -p ~/.config/omarchy-2077; [[ -f ~/.config/omarchy-2077/safe-mode.json ]] && cp ~/.config/omarchy-2077/safe-mode.json /tmp/nc77-safe.json
      echo "{\"enabled\": true}" >~/.config/omarchy-2077/safe-mode.json'
    vm_sh "$fx_cli apply"
    expect "safe mode loads no shader" "$(readback)" none
    vm_sh 'if [[ -f /tmp/nc77-safe.json ]]; then mv /tmp/nc77-safe.json ~/.config/omarchy-2077/safe-mode.json; else rm -f ~/.config/omarchy-2077/safe-mode.json; fi'
    vm_sh "$fx_cli $level"
    expect "level $level again" "$(readback)" "$want"
  fi

  say "pattern"
  # Pointer mapping: the test pattern, captured both ways.
  vm_sh 'systemctl --user stop nc77-fx-grid >/dev/null 2>&1; systemd-run --user --quiet --collect --unit nc77-fx-grid quickshell -p ~/omarchy-2077/tests/fixtures/fx-grid.qml'
  if layer_present fx-grid-test 20; then
    sleep 2
    vm shot "$fx_dir/$fx_name-grid-grim.png"
    screendump "$fx_dir/$fx_name-grid.png"
    measure dots "$fx_dir/$fx_name-grid-grim.png" "$fx_name: grim" >&2
    measure dots "$fx_dir/$fx_name-grid.png" "$fx_name: screen" >&2
    measure crop "$fx_dir/$fx_name-grid.png" "$fx_dir/$fx_name-grid-corner.png" 0,0,240,160 4
    say "pattern measured"
  else
    say "FAILED  the test pattern did not show"; fx_failures=$((fx_failures + 1))
  fi
  vm_sh 'systemctl --user stop nc77-fx-grid >/dev/null 2>&1 || true'
  layer_absent fx-grid-test 10 || true

  say "hub"
  # The surface, as it is captured.
  vm_sh "omarchy-shell shell summon nc77.hub '{\"tab\":\"graphics\"}' >/dev/null 2>&1"
  layer_present nc77-hub || { say "FAILED  the hub did not open"; fx_failures=$((fx_failures + 1)); }
  park_pointer
  sleep 2

  say "overlay"
  # Frame time: Hyprland's overlay for a few seconds. Run inside the guest,
  # since at level full on the CPU renderer Hyprland answers slowly.
  vm_sh 'systemctl --user stop nc77-fx-overlay >/dev/null 2>&1
    systemd-run --user --quiet --collect --unit nc77-fx-overlay bash -c "hyprctl eval \"hl.config({ debug = { overlay = true } })\"; sleep 7; hyprctl eval \"hl.config({ debug = { overlay = false } })\""'
  sleep 6
  screendump "$fx_dir/$fx_name-overlay-full.png" &&
    measure crop "$fx_dir/$fx_name-overlay-full.png" "$fx_dir/$fx_name-overlay.png" 0,0,400,160 3
  FX_TIMEOUT=200 wait_for 180 '! systemctl --user is-active -q nc77-fx-overlay' || say "the overlay is still on"
  say "applying again"
  FX_TIMEOUT=200 vm_sh "$fx_cli apply"
  sleep 2

  say "capture"
  screendump "$fx_dir/$fx_name-screen.png"
  measure rows "$fx_dir/$fx_name-screen.png" 1150,560,560,40 3 | sed "s/^/$fx_name: ours, /" >&2
  measure rows "$NC77_ROOT/reference/screenshots/graphics.png" 1150,560,560,40 3 | sed "s/^/$fx_name: reference, /" >&2
  measure zoom "$NC77_ROOT/reference/screenshots/graphics.png" "$fx_dir/$fx_name-screen.png" "$fx_dir/$fx_name-zoom-toggle.png" 1150,495,200,80 3
  measure zoom "$NC77_ROOT/reference/screenshots/graphics.png" "$fx_dir/$fx_name-screen.png" "$fx_dir/$fx_name-zoom-edge.png" 1484,460,200,80 3
  measure zoom "$NC77_ROOT/reference/screenshots/graphics.png" "$fx_dir/$fx_name-screen.png" "$fx_dir/$fx_name-zoom-corner.png" 0,0,240,160 3
  say "$fx_failures check(s) failed"
}

fx_teardown() {
  # The grim capture tools/shots took is kept; the screendump takes its place.
  if [[ -s ${out:-}/scenes/$fx_name.png && -s $fx_dir/$fx_name-screen.png ]]; then
    cp "$out/scenes/$fx_name.png" "$fx_dir/$fx_name-grim.png"
    cp "$fx_dir/$fx_name-screen.png" "$out/scenes/$fx_name.png"
    "$NC77_ROOT/tools/sxs" "$NC77_ROOT/reference/screenshots/$REF.png" "$out/scenes/$fx_name.png" "$out/sxs/$fx_name.png" \
      --zoom 1150,495,400,120 --labels "REFERENCE  $REF" "OURS  $fx_name (screendump)" || true
  fi
  vm_sh 'systemctl --user stop nc77-fx-grid >/dev/null 2>&1 || true
    omarchy-shell shell hide nc77.hub >/dev/null 2>&1 || true'
  layer_absent nc77-hub || true
  vm_sh 'f=~/.config/omarchy-2077/fx.json; if [[ -f /tmp/nc77-fx-saved.json ]]; then cp /tmp/nc77-fx-saved.json "$f"; else rm -f "$f"; fi
    ~/omarchy-2077/bin/omarchy-2077 fx apply >/dev/null 2>&1 || true
    if [[ $(cat /tmp/nc77-fx-anim 2>/dev/null) == off ]]; then timeout 60 omarchy-toggle-animations off >/dev/null 2>&1 || true; fi
    true'
  sleep 2
  vm_sh 'omarchy-shell notifications dismissAll >/dev/null 2>&1 || true'
  reset_desktop
  (( fx_failures == 0 )) || exit 1
}
