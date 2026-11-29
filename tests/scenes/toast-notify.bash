#!/bin/bash
# Sends one notification over D-Bus, as any sender would, and prints its id.
# Run inside the VM by the toast scenes (tests/scenes/toast-helpers.bash);
# not a scene itself. Calls Notify directly, as omarchy-notification-send
# does, so every hint a scene needs can be set (the VM has no notify-send).
#
#   toast-notify.bash [-a app] [-u 0|1|2] [-c category] [-i icon] [-r id] [-t ms]
#                     [-A id label]... [-H key type value]... summary [body]
set -euo pipefail

app=Fixture urgency=1 category="" icon="" replaces=0 timeout=-1
actions=() hints=()
while (( $# )); do
  case $1 in
    -a) app=$2; shift 2 ;;
    -u) urgency=$2; shift 2 ;;
    -c) category=$2; shift 2 ;;
    -i) icon=$2; shift 2 ;;
    -r) replaces=$2; shift 2 ;;
    -t) timeout=$2; shift 2 ;;
    -A) actions+=("$2" "$3"); shift 3 ;;
    -H) hints+=("$2" "$3" "$4"); shift 4 ;;
    --) shift; break ;;
    *) break ;;
  esac
done
summary=${1:-}
body=${2:-}
hints=(urgency y "$urgency" "${hints[@]}")
[[ -n $category ]] && hints+=(category s "$category")
out=$(busctl --user -- call org.freedesktop.Notifications /org/freedesktop/Notifications \
  org.freedesktop.Notifications Notify 'susssasa{sv}i' \
  "$app" "$replaces" "$icon" "$summary" "$body" \
  "${#actions[@]}" "${actions[@]}" \
  "$(( ${#hints[@]} / 3 ))" "${hints[@]}" \
  "$timeout")
echo "${out##* }"
