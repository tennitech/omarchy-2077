# The title splash on its boot strip (docs/SURFACES.md S12): SYSTEM / OMARCHY
# over a framed BOOTING... with its progress, ARCH LINUX with the running
# kernel and the Hyprland session, in the title chip's place, against the
# game's BREACHING... screen. Held at 60% for the capture.
# shellcheck shell=bash disable=SC2034
REF='breaching (1)'
SETTLE=1.5
# shellcheck source=tests/scenes/title-helpers.bash
source "$NC77_ROOT/tests/scenes/title-helpers.bash"

setup() {
  reset_desktop
  park_pointer
  title_summon '{"stage":"boot","hold":true,"progress":0.6}'
  wait_for 10 "omarchy-shell nc77.title state | jq -e '.kernel != \"\"'" || title_log "no kernel string: $(title_state)"
  title_expect "stage" "$(title_stage)" boot
}

teardown() {
  title_hide
  (( title_failures == 0 )) || exit 1
}
