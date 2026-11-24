# The file chooser other apps get through the desktop portal (docs/SURFACES.md
# S21): the open dialog on a folder of folders and files.
# shellcheck shell=bash disable=SC2034
REF=vehicles-database
SETTLE=2

setup() {
  reset_desktop
  vm_sh 'rm -rf /tmp/nc77-files && mkdir -p /tmp/nc77-files/{archive,config,downloads,music,notes,projects} &&
    cd /tmp/nc77-files && touch readme.md todo.txt photo.png build.log'
  vm_sh 'cd /tmp/nc77-files && setsid gdbus call --session --dest org.freedesktop.portal.Desktop \
    --object-path /org/freedesktop/portal/desktop --method org.freedesktop.portal.FileChooser.OpenFile \
    "" "Open file" "{\"current_folder\": <b\"/tmp/nc77-files\">}" >/dev/null 2>&1 &'
  wait_for 20 'hyprctl clients -j | jq -e "any(.[]; .title == \"Open file\")"'
  sleep 1
  vm_sh 'wtype -k Down; sleep 0.2; wtype -k Down'
}
teardown() { vm_sh 'pkill -f xdg-desktop-portal-gtk' || true; reset_desktop; }
