#!/bin/bash
# Omarchy post-boot hook for the title splash (T12, docs/SURFACES.md S12):
# shows nc77.title once per login, after the desktop has started (so after
# the user signed in; nothing here takes part in that). Meant to be installed
# as ~/.config/omarchy/hooks/post-boot.d/omarchy-2077-title; Omarchy runs
# post-boot hooks when the desktop starts, not on omarchy-restart-shell, and
# the mark below keeps a second run in the same login from showing it again.
# Off when ~/.config/omarchy-2077/title.json has "enabled": false.
set -u

conf=${XDG_CONFIG_HOME:-$HOME/.config}/omarchy-2077/title.json
if [[ -f $conf ]] && jq -e '.enabled == false' "$conf" >/dev/null 2>&1; then exit 0; fi

mark=${XDG_RUNTIME_DIR:-/tmp}/nc77-title-${HYPRLAND_INSTANCE_SIGNATURE:-session}
[[ -e $mark ]] && exit 0
: >"$mark"

# The shell may still be starting.
for _ in {1..50}; do
  omarchy-shell shell ping >/dev/null 2>&1 && break
  sleep 0.2
done
omarchy-shell shell summon nc77.title '{}' >/dev/null 2>&1 || true
