# The file manager Omarchy ships (docs/SURFACES.md S21), GTK 4 and libadwaita:
# a folder of folders and files in list view, one row selected.
# shellcheck shell=bash disable=SC2034
REF=vehicles-database
SETTLE=2

setup() {
  reset_desktop
  vm_sh 'rm -rf /tmp/nc77-files && mkdir -p /tmp/nc77-files/{archive,config,downloads,music,notes,projects} &&
    cd /tmp/nc77-files && touch readme.md todo.txt photo.png build.log &&
    gsettings set org.gnome.nautilus.preferences default-folder-viewer list-view'
  vm_sh 'setsid uwsm-app -- nautilus --new-window /tmp/nc77-files >/dev/null 2>&1 &'
  wait_for 20 'hyprctl activewindow -j | jq -e ".class == \"org.gnome.Nautilus\""'
  sleep 1
  vm_sh 'wtype -k Down; sleep 0.2; wtype -k Down'
}
teardown() { vm_sh 'pkill -x nautilus' || true; reset_desktop; }
