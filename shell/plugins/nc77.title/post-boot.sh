#!/bin/bash
# Omarchy post-boot hook for the title splash (T12, docs/SURFACES.md S12):
# shows nc77.title once per login, after the desktop has started (so after
# the user signed in; nothing here takes part in that). Run from the installed
# plugin by our post-boot hook (omarchy-2077 hook post-boot, after its doctor
# check; not in safe mode). Omarchy runs post-boot hooks when the desktop
# starts, not on omarchy-restart-shell, and the mark below keeps a second run
# in the same login from showing it again. Off when
# ~/.config/omarchy-2077/title.json has "enabled": false (omarchy-2077 title
# off, or the hub's GRAPHICS Title Screen row).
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
