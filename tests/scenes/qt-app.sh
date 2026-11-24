# A Qt 6 widgets app (docs/SURFACES.md S22), coloured by qtengine from the
# theme's qtengine.colors: the OpenAL configuration tool, which has tabs,
# combo boxes, check boxes, fields and buttons.
# shellcheck shell=bash disable=SC2034
REF=character-database
SETTLE=2

setup() {
  reset_desktop
  vm_sh 'setsid uwsm-app -- alsoft-config >/dev/null 2>&1 &'
  wait_for 20 'hyprctl activewindow -j | jq -e ".class | test(\"alsoft\"; \"i\")"'
  sleep 1
}
teardown() { vm_sh 'pkill -x alsoft-config' || true; reset_desktop; }
