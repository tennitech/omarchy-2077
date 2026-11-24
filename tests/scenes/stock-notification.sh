# Stock Omarchy notification toast, top-right.
# shellcheck shell=bash disable=SC2034
REF=entering-a-new-area
CROP=1280,0,640,360
SETTLE=1

setup() {
  reset_desktop
  vm_sh 'omarchy-notification-send "Harness check" "Scene runner notification from tools/shots."'
}
teardown() { reset_desktop; }
