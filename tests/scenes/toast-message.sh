# The message toast (nc77.toasts, T10) against the game's incoming call: the
# sender's picture in a portrait frame, the app in red caps over the sender's
# name box, up to three lines of body in paper, and its buttons as dialog
# buttons with number-key chips. Checks: a notification with an im.*
# category and a picture is a message card; the source, the sender and the
# body are what was sent; a body too long for three lines is cut at three;
# the sender's actions are buttons, the first two with key chips 1 and 2.
# shellcheck shell=bash disable=SC2034
REF=incoming-call
CROP=1380,20,540,220
REF_CROP=640,360,540,220
SETTLE=1
TOAST_SCENE=toast-message
# shellcheck source=toast-helpers.bash
source "$NC77_ROOT/tests/scenes/toast-helpers.bash"

setup() {
  reset_desktop
  toast_park_pointer
  toast_ready || true
  # A portrait of our own (the VM has ImageMagick, an Omarchy base package).
  vm_sh 'magick -size 96x96 gradient:"#3a1a1f-#ff6159" -fill "#0e0e17" -draw "circle 48,40 48,22" -draw "rectangle 22,64 74,96" /tmp/nc77-portrait.png 2>/dev/null ||
    convert -size 96x96 gradient:"#3a1a1f-#ff6159" /tmp/nc77-portrait.png'
  toast_send -a Messages -u 1 -c im.received -t 0 -H image-path s /tmp/nc77-portrait.png \
    -A reply Reply -A mute Mute -A later "Remind me" \
    "Rowan Vale" "On my way up. The lift on the east side is out again, so I am taking the stairs and will be about ten minutes late; start without me and keep a seat by the window if you can, I will bring the drawings and the notes from yesterday." >/dev/null
  toast_wait_count 1
  toast_check_card message
  toast_expect "source" "$(toast_get '.cards[0].category')" "Messages"
  toast_expect "sender" "$(toast_get '.cards[0].title')" "Rowan Vale"
  toast_expect "long body cut at three lines" "$(toast_get '.cards[0].bodyLines')" 3
  toast_expect "buttons, the first two with keys" "$(toast_get '.cards[0].buttons | join("|")')" "1 Reply|2 Mute|Remind me"
  # Upstream's keyboard path for button n (Super+comma bindings use it too):
  # pressing Reply runs the sender's action and closes the card.
  toast_expect "button 1 pressed" "$(vm_sh 'omarchy-shell notifications invokeAction 1 2>/dev/null')" ok
  toast_wait_count 0 3
  toast_expect "an action closes the card" "$(toast_get '.cards | length')" 0
  toast_send -a Messages -u 1 -c im.received -t 0 -H image-path s /tmp/nc77-portrait.png \
    -A reply Reply -A mute Mute -A later "Remind me" \
    "Rowan Vale" "On my way up. The lift on the east side is out again, so I am taking the stairs and will be about ten minutes late; start without me and keep a seat by the window if you can, I will bring the drawings and the notes from yesterday." >/dev/null
  toast_wait_count 1
  toast_finish
}
teardown() { toast_teardown; }
