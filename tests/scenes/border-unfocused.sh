# The unfocused border where nothing blends it. Stock draws inactive terminals
# and the file manager slightly see-through, border included (docs/UPSTREAM.md),
# so this scene makes the file manager opaque for the capture only, the way
# Omarchy's per-window transparency toggle does, and leaves the terminal focused.
# shellcheck shell=bash disable=SC2034
REF=storage
SETTLE=2

setup() {
  reset_desktop
  vm_sh 'setsid uwsm-app -- nautilus --new-window >/dev/null 2>&1 &'
  wait_for 20 'hyprctl clients -j | jq -e "length == 1"'
  vm_sh 'a=$(hyprctl clients -j | jq -r ".[0].address")
    hyprctl dispatch "hl.dsp.window.set_prop({ window = \"address:$a\", prop = \"opaque\", value = \"true\" })"'
  vm_sh 'setsid uwsm-app -- xdg-terminal-exec >/dev/null 2>&1 &'
  wait_for 20 'hyprctl clients -j | jq -e "length == 2"'
  wait_for 10 'hyprctl activewindow -j | jq -e ".class | test(\"foot|ghostty|alacritty|kitty\"; \"i\")"'
}
teardown() { reset_desktop; }
