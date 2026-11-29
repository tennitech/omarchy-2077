# The title splash (docs/SURFACES.md S12) on its title stage: the OMARCHY
# title art with the SYSTEM INIT tag and the framed PRESS ␣ TO CONTINUE.
# chip, against the game's title screen. Held, so it does not go on by
# itself before the capture.
# After the capture it checks that it goes on and away (T12 "Done when"):
#   - Space goes on to the boot strip, Esc then closes it;
#   - a click goes on to the boot strip, which closes by itself;
#   - any other key goes on, and Esc closes;
#   - untouched, it goes on by itself and closes.
# Every check prints "title scene: ok|FAILED ..."; any FAILED fails the scene.
# shellcheck shell=bash disable=SC2034
REF=press-to-continue
SETTLE=1.5
# shellcheck source=tests/scenes/title-helpers.bash
source "$NC77_ROOT/tests/scenes/title-helpers.bash"

setup() {
  reset_desktop
  park_pointer
  title_summon '{"hold":true}'
}

teardown() {
  title_hide
  title_summon '{"hold":true}' && {
    vm key spc; sleep 0.5
    title_expect "space goes on" "$(title_stage)" boot
    vm key esc
    title_expect "esc closes" "$(title_gone)" gone
  }
  title_summon '{}' && {
    click_at 960 540
    title_expect "a click goes on" "$(title_stage)" boot
    title_expect "the boot strip closes by itself" "$(title_gone 10)" gone
  }
  title_summon '{}' && {
    vm key a; sleep 0.5
    title_expect "any key goes on" "$(title_stage)" boot
    vm key esc
    title_expect "esc closes the boot strip" "$(title_gone)" gone
  }
  title_summon '{}' && title_expect "untouched it goes on and closes" "$(title_gone 20)" gone
  title_hide
  park_pointer
  (( title_failures == 0 )) || exit 1
}
