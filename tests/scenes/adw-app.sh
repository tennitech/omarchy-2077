# A libadwaita app (docs/SURFACES.md S21): the file manager's preferences
# dialog, which has switch rows, combo rows and section headings.
# shellcheck shell=bash disable=SC2034
REF=character-database
SETTLE=2

setup() {
  reset_desktop
  vm_sh 'mkdir -p /tmp/nc77-files && gsettings set org.gtk.gtk4.Settings.FileChooser sort-directories-first true'
  vm_sh 'setsid uwsm-app -- nautilus --new-window /tmp/nc77-files >/dev/null 2>&1 &'
  wait_for 20 'hyprctl activewindow -j | jq -e ".class == \"org.gnome.Nautilus\""'
  sleep 1
  vm_sh 'wtype -M ctrl -k comma -m ctrl'
  sleep 1
}
teardown() { vm_sh 'pkill -x nautilus' || true; reset_desktop; }
