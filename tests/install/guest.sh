#!/bin/bash
# Install tests (T21), run inside the test VM against the synced tree
# (tools/vm sync), from the desktop session's environment:
#
#   tools/vm sh 'bash ~/omarchy-2077/tests/install/guest.sh'
#
# Starts from the mod as tools/vm sync installed it and ends with it installed
# again. Each check prints PASS or FAIL; the exit status is the number of
# failed checks. Covers: doctor on a good install; uninstall to stock; fresh
# install over a user's own starship.toml, GTK CSS, menu extension and bar
# setting; install twice; safe mode on and off by hand; the post-update hook;
# the post-boot hook showing the title screen once, and not when it is off;
# a plugin that does not load (doctor reports and changes nothing, doctor
# --fix turns safe mode on, install takes it off); uninstall leaving the home
# as it was; installs killed part way, then run again or uninstalled; no
# write under /usr or /etc.
set -uo pipefail

src=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
bin=$src/bin/omarchy-2077
state=$HOME/.local/state/omarchy-2077
plugins_dir=$HOME/.config/omarchy/plugins
failed=0
marker=/tmp/nc77-install-marker

pass() { echo "PASS  $*"; }
fail() { echo "FAIL  $*"; failed=$((failed + 1)); }
check() {
  local what=$1
  shift
  if "$@"; then pass "$what"; else fail "$what"; fi
}
step() { printf '\n== %s\n' "$*"; doing "test: $*"; }

# Who has shell.json at each moment: doing <label> names what runs now (one
# of our commands, or the test's own checks between them). A watcher logs
# every change of the file with that label, so a change made while none of
# ours runs is told apart from one made by ours (#85).
doing() { printf '%s\n' "$*" >/tmp/nc77-doing; }
config_log=/tmp/nc77-shell-json.log
watch_config() {
  local f=$HOME/.config/omarchy/shell.json last="" cur
  while :; do
    cur=$(stat -c '%y %s' "$f" 2>/dev/null || echo none)
    if [[ $cur != "$last" ]]; then
      last=$cur
      printf '%s [%s] mtime %s sha %s tray %s plugins %s; superwhisper usage mtime %s; running: %s\n' \
        "$(date +%T.%N | cut -c1-12)" "$(cat /tmp/nc77-doing 2>/dev/null)" "$cur" \
        "$(sha256sum <"$f" 2>/dev/null | cut -c1-16)" "$(jq -c '.bar.layout.tray // null' "$f" 2>/dev/null)" \
        "$(jq -c '[.plugins[]?.id]' "$f" 2>/dev/null)" \
        "$(stat -c %y ~/.config/superwhisper/cloud-usage.json 2>/dev/null | cut -c12-23 || echo none)" \
        "$(pgrep -a -f 'superwhisper|omarchy-bar|omarchy-plugin|omarchy-dictation' 2>/dev/null | grep -v pgrep | cut -c1-80 | tr '\n' ';' | cut -c1-240)" >>"$config_log"
    fi
    sleep 0.2
  done
}
# What the log says about the tray, and the last changes.
config_changes() {
  echo "  | each change of the tray, with the line before it:"
  awk '{ t = $0; sub(/^.* tray /, "", t); sub(/ plugins .*$/, "", t); if (NR > 1 && t != prev) { print "  |   " last; print "  | > " $0 } prev = t; last = $0 }' "$config_log" | head -n 40
  echo "  | the last changes ($(wc -l <"$config_log") in all):"
  tail -n 12 "$config_log" | sed 's/^/  |   /'
}

bar_id() { omarchy-shell shell listShellConfig 2>/dev/null | jq -r '.bar.id // ""'; }
bar_is_ours() { [[ $(bar_id) == nc77.bar ]]; }
bar_is_stock() { [[ $(bar_id) == "" || $(bar_id) == omarchy.bar ]]; }
listed() { omarchy-shell shell listPlugins 2>/dev/null | jq -e --arg id "$1" 'any(.[]; .id == $id)' >/dev/null; }
none_listed() { ! omarchy-shell shell listPlugins 2>/dev/null | jq -e 'any(.[]; .id | startswith("nc77."))' >/dev/null; }
layer() { hyprctl layers -j | jq -e --arg n "$1" '[.. | objects | select(.namespace? == $n)] | length > 0' >/dev/null; }
# waits up to <secs> for "<command...>" to succeed
eventually() {
  local secs=$1
  shift
  for _ in $(seq $((secs * 4))); do "$@" && return 0; sleep 0.25; done
  return 1
}
# The shell answers three pings in a row: right after a restart it answers
# one, then drops calls while its plugins load.
pings3() { omarchy-shell shell ping >/dev/null 2>&1 && sleep 0.2 && omarchy-shell shell ping >/dev/null 2>&1 && sleep 0.2 && omarchy-shell shell ping >/dev/null 2>&1; }
shell_ready() { eventually 60 pings3 || echo "  (the shell did not answer three pings in a row within 60 s)"; }
# The shell holds what shell.json says (a change through Omarchy's commands
# reaches the shell when it reloads the file, a moment later).
config_held() { [[ $(omarchy-shell shell listShellConfig 2>/dev/null | jq -S -c . 2>/dev/null) == "$(jq -S -c . ~/.config/omarchy/shell.json 2>/dev/null)" ]]; }
not_installed() { [[ ! -e $state/manifest.json ]]; }
no_safe_file() { [[ ! -e $state/safe.json ]]; }
title_up() { layer nc77-title; }
title_hide() {
  omarchy-shell shell hide nc77.title >/dev/null 2>&1 || true
  eventually 15 eval '! title_up' || true
}
# The post-boot script's once-per-login marks (shell/plugins/nc77.title/post-boot.sh).
title_marks_clear() { rm -f "${XDG_RUNTIME_DIR:-/tmp}"/nc77-title-*; }
theme_is() { [[ $(cat ~/.local/state/omarchy/current/theme.name 2>/dev/null) == "$1" ]]; }

# Runs the installer, prints its output, and checks the exit status.
run() {
  local what=$1 code
  shift
  doing "ours: omarchy-2077 $*"
  "$bin" "$@" 2>&1 | sed 's/^/  | /'
  code=${PIPESTATUS[0]}
  doing "test: checks"
  check "$what (exit $code)" test "$code" -eq 0
}

# doctor <expected exit codes, e.g. "0 1"> [args]: prints the report.
doctor_out=""
doctor() {
  local want=$1 code
  shift
  doing "ours: omarchy-2077 doctor $*"
  doctor_out=$("$bin" doctor "$@" 2>&1)
  code=$?
  doing "test: checks"
  sed 's/^/  | /' <<<"$doctor_out"
  check "doctor $* exits with one of: $want (got $code)" grep -qw "$code" <<<"$want"
}

# The home directory as a listing: type, path, link target or content hash.
# Left out: caches, the synced tree, our state directory (which uninstall
# removes), and files that Omarchy and the session keep rewriting whatever we
# do: the agent usage the stock bar polls (agents/usage), the live
# notification list, and theme.generation, which every omarchy theme set
# bumps (switching to our theme and back must change it). Also gvfsd-metadata's
# journal (~/.local/share/gvfs-metadata), which that daemon rewrites on its
# own (nothing of ours sets file metadata), and the dictation usage file the
# stock session fetches into ~/.config/superwhisper some time after login.
snapshot() {
  (
    cd ~ || exit 1
    skip=(\( -path ./.cache -o -path ./omarchy-2077 -o -path ./.local/state/omarchy-2077
      -o -path ./.local/state/wireplumber -o -path ./.local/share/recently-used.xbel
      -o -path ./.config/pulse -o -path ./.local/state/lesshst -o -path ./.bash_history
      -o -path ./.local/state/omarchy/agents/usage -o -path ./.local/state/omarchy/notifications/live.json
      -o -path ./.local/state/omarchy/current/theme.generation
      -o -path ./.local/share/gvfs-metadata -o -path ./.config/superwhisper/cloud-usage.json \) -prune)
    {
      find . -xdev "${skip[@]}" -o -type d -printf 'd %p\n' -o -type l -printf 'l %p -> %l\n'
      find . -xdev "${skip[@]}" -o -path ./.config/omarchy/shell.json -prune -o -type f -print0 | xargs -0 -r sha256sum |
        sed 's/^\([0-9a-f]\{16\}\)[0-9a-f]*  \(.*\)$/f \2 \1/'
      # shell.json by its content: the shell writes it back in its own key
      # order (JSON.stringify of what it holds) when the stock bar loads, with
      # nothing changed; omarchy's commands write it sorted (jq -S). Every
      # key and value still counts, and the file must still parse.
      [[ -e .config/omarchy/shell.json ]] &&
        echo "f ./.config/omarchy/shell.json $( { jq -S -c . .config/omarchy/shell.json 2>/dev/null || echo unparsable; } | sha256sum | cut -c1-16)"
    } | LC_ALL=C sort
  ) 2>/dev/null
}

# Copies of the home's small text files at the "before" snapshot, so a file
# that differs afterwards can be shown line by line (a diagnostic only).
keep_before_files() {
  rm -rf /tmp/nc77-before-files
  mkdir -p /tmp/nc77-before-files
  (cd ~ && find .config/omarchy .config/omarchy-2077 .local/state/omarchy -xdev -maxdepth 3 -type f -size -64k \
    \( -name '*.json' -o -name '*.jsonc' -o -name '*.toml' -o -name '*.lua' -o -name '*.conf' -o ! -name '*.*' \) \
    -print0 2>/dev/null | xargs -0 -r cp --parents -t /tmp/nc77-before-files 2>/dev/null) || true
}

same_home() {
  local d path shown=0
  snapshot >/tmp/nc77-after
  if d=$(diff /tmp/nc77-before /tmp/nc77-after); then return 0; fi
  sed 's/^/  | /' <<<"$d" | head -n 60
  # What changed inside each differing file, for the first few.
  while read -r path; do
    (( shown < 5 )) || break
    path=${path#./}
    [[ -f /tmp/nc77-before-files/$path && -f ~/$path ]] || continue
    shown=$((shown + 1))
    echo "  | --- $path before / after:"
    if [[ $path == *.json ]] && jq -e . "/tmp/nc77-before-files/$path" ~/"$path" >/dev/null 2>&1; then
      diff <(jq -S . "/tmp/nc77-before-files/$path") <(jq -S . ~/"$path") | head -n 20 | sed 's/^/  |   /'
    else
      diff "/tmp/nc77-before-files/$path" ~/"$path" | head -n 20 | sed 's/^/  |   /'
    fi
  done < <(sed -n 's/^[<>] f \(.*\) [0-9a-f]\{16\}$/\1/p' <<<"$d" | sort -u)
  if grep -q 'shell\.json' <<<"$d"; then
    echo "  | shell.json changes so far (tray or plugins), with what ran at the time:"
    config_changes
  fi
  return 1
}

touch "$marker"
doing "test: start"
: >"$config_log"
watch_config &
watcher=$!
trap 'kill "$watcher" 2>/dev/null' EXIT
shell_ready

step "the synced install"
doctor "0 1"
check "doctor reports no failure" eval '! grep -q "^FAIL" <<<"$doctor_out"'
check "doctor turned nothing on" no_safe_file

step "uninstall to stock"
run "uninstall" uninstall --yes
check "no manifest left" not_installed
check "the stock bar is in use" eventually 20 bar_is_stock
check "our state directory is gone" test ! -e "$state"

step "a user's own files"
printf '# mine\n' >~/.config/starship.toml
mkdir -p ~/.config/gtk-3.0
printf '/* mine */\n' >>~/.config/gtk-3.0/gtk.css
mkdir -p ~/.config/omarchy/extensions
printf '{\n  "mine": {"label":"Mine","action":"true"},\n}\n' >~/.config/omarchy/extensions/omarchy-menu.jsonc
doing "test: omarchy-bar background opaque"
if command -v omarchy-bar >/dev/null && omarchy-bar background opaque >/dev/null 2>&1; then
  pass "set the stock bar opaque with omarchy bar background"
  check "the shell holds the change before the snapshot" eventually 10 config_held
else
  echo "  (omarchy bar background is not available; shell.json left as it is)"
fi
snapshot >/tmp/nc77-before
keep_before_files
echo "  $(wc -l </tmp/nc77-before) entries in the home snapshot"

step "fresh install"
run "install" install --dev --yes
shell_ready
check "the theme is ours" theme_is omarchy-2077
check "our bar is in use" eventually 20 bar_is_ours
check "the bar is on screen" eventually 30 layer nc77-bar
check "the user's menu entry is still there" grep -q '"mine"' ~/.config/omarchy/extensions/omarchy-menu.jsonc
check "the Omarchy 2077 submenu is in the menu extension" grep -q '"setup.omarchy-2077"' ~/.config/omarchy/extensions/omarchy-menu.jsonc
check "the menu extension still parses" eval "grep -v '^[[:space:]]*//' ~/.config/omarchy/extensions/omarchy-menu.jsonc | tr '\n' ' ' | sed -E 's/,[[:space:]]*}/}/g' | jq -e . >/dev/null"
for type in post-update post-boot theme-set; do
  check "the $type hook is installed" test -x ~/.config/omarchy/hooks/$type.d/omarchy-2077
done
check "the user's starship.toml is kept in the backup" eval "grep -rqx '# mine' '$state/backup'"
doctor "0 1"
check "doctor reports no failure" eval '! grep -q "^FAIL" <<<"$doctor_out"'

step "install twice"
run "install again" install --dev --yes
shell_ready
check "the user's starship.toml is still in the backup" eval "grep -rqx '# mine' '$state/backup'"
check "one submenu block in the menu extension" test "$(grep -c '"setup.omarchy-2077"' ~/.config/omarchy/extensions/omarchy-menu.jsonc)" -eq 1
doctor "0 1"
check "doctor reports no failure" eval '! grep -q "^FAIL" <<<"$doctor_out"'

step "safe mode by hand"
run "safe on" safe on
check "safe mode is recorded" test -f "$state/safe.json"
check "the stock bar is in use" eventually 20 bar_is_stock
check "our bar is off the screen" eventually 30 eval '! layer nc77-bar'
check "the shell lists none of our plugins" eventually 20 none_listed
check "the theme is still ours" theme_is omarchy-2077
doctor "1"
run "safe off" safe off
shell_ready
check "our bar is in use again" eventually 20 bar_is_ours
check "the bar is on screen again" eventually 30 layer nc77-bar
check "the shell lists our menu again" eventually 20 listed nc77.menu
doctor "0 1"
check "doctor reports no failure" eval '! grep -q "^FAIL" <<<"$doctor_out"'

step "the post-update hook on a good install"
doing "ours: omarchy-hook post-update"
omarchy-hook post-update 2>&1 | sed 's/^/  | /'
doing "test: checks"
check "the hook left safe mode off" no_safe_file
check "our bar is still in use" bar_is_ours

step "the post-boot hook and the title screen"
check "the title plugin's post-boot script is installed" test -f "$plugins_dir/nc77.title/post-boot.sh"
title_marks_clear
doing "ours: omarchy-hook post-boot"
omarchy-hook post-boot 2>&1 | sed 's/^/  | /'
doing "test: checks"
check "the post-boot hook shows the title screen" eventually 20 title_up
title_hide
doing "ours: omarchy-hook post-boot"
omarchy-hook post-boot 2>&1 | sed 's/^/  | /'
doing "test: checks"
check "a second post-boot in the same login does not show it again" eval '! eventually 5 title_up'
title_hide
title_marks_clear
run "title off" title off
check "title off writes enabled false" eval "jq -e '.enabled == false' ~/.config/omarchy-2077/title.json >/dev/null"
doing "ours: omarchy-hook post-boot"
omarchy-hook post-boot 2>&1 | sed 's/^/  | /'
doing "test: checks"
check "with the title off the post-boot hook does not show it" eval '! eventually 5 title_up'
title_hide
run "title on" title on
check "title on writes enabled true" eval "jq -e '.enabled == true' ~/.config/omarchy-2077/title.json >/dev/null"
title_marks_clear

step "a plugin that does not load"
printf '}\n' >>"$plugins_dir/nc77.bar/Bar.qml"
doing "test: omarchy-restart-shell"
omarchy-restart-shell 2>&1 | sed 's/^/  | /'
doing "test: checks"
shell_ready
doctor "2"
check "doctor names the bar" grep -q "nc77.bar did not load" <<<"$doctor_out"
check "doctor without --fix changed nothing" no_safe_file
check "doctor without --fix left the plugin in place" test -d "$plugins_dir/nc77.bar"
doctor "2" --fix --quiet
check "doctor --fix turned safe mode on" test -f "$state/safe.json"
check "the reason names the bar" eval "jq -e '.reason | test(\"nc77.bar\")' '$state/safe.json' >/dev/null"
check "the stock bar is in use" eventually 20 bar_is_stock
check "the shell lists none of our plugins" eventually 20 none_listed
check "the theme is still ours" theme_is omarchy-2077
run "install again (the way back after an update)" install --dev --yes
shell_ready
check "safe mode is off" no_safe_file
check "our bar is in use" eventually 20 bar_is_ours
check "the bar is on screen" eventually 30 layer nc77-bar
doctor "0 1"
check "doctor reports no failure" eval '! grep -q "^FAIL" <<<"$doctor_out"'

step "uninstall leaves the home as it was"
run "uninstall" uninstall --yes
shell_ready
check "no manifest left" not_installed
check "uninstall removed the title switch" test ! -e ~/.config/omarchy-2077/title.json
check "uninstall removed the title plugin and its post-boot script" test ! -e "$plugins_dir/nc77.title"
check "the home is as it was before install" same_home

step "installs killed part way"
# After each step of install (NC77_TEST_KILL_AFTER), then at a few moments in
# the middle of one. Every other one is finished by running install again,
# the rest by uninstall; each ends uninstalled with the home as it was.
n=0
for at in unpark theme background fonts sounds plugins apps hub hooks theme-set 2s 5s; do
  n=$((n + 1))
  doing "ours: omarchy-2077 install, killed after $at"
  if [[ $at == *s ]]; then
    timeout -s KILL "${at%s}" "$bin" install --dev --yes >/dev/null 2>&1
  else
    NC77_TEST_KILL_AFTER=$at "$bin" install --dev --yes >/dev/null 2>&1
  fi
  doing "test: checks"
  echo "  install killed after: $at"
  [[ $at == *s ]] || check "the kill after $at left a manifest to undo from" test -f "$state/manifest.json"
  if (( n % 2 )); then
    run "install after the kill ($at)" install --dev --yes
    shell_ready
    check "our bar is in use (killed after $at, installed again)" eventually 20 bar_is_ours
    doctor "0 1"
    check "doctor reports no failure (killed after $at, installed again)" eval '! grep -q "^FAIL" <<<"$doctor_out"'
  fi
  run "uninstall (killed after $at)" uninstall --yes
  shell_ready
  check "the home is as it was (killed after $at)" same_home
done
doing "ours: omarchy-2077 install, then uninstall killed after 3 s"
"$bin" install --dev --yes >/dev/null 2>&1
timeout -s KILL 3 "$bin" uninstall --yes >/dev/null 2>&1
doing "test: checks"
echo "  uninstall killed after 3 s"
run "uninstall after a killed uninstall" uninstall --yes
shell_ready
check "the home is as it was (uninstall killed, then run again)" same_home

step "no write outside the home"
# omarchy theme set itself writes the browsers' colour policy
# (omarchy-theme-set-browser-policy); that is Omarchy's own command at work.
outside=$(find /usr /etc -xdev -newer "$marker" 2>/dev/null |
  grep -vE '^/etc/(chromium|opt/chrome|opt/edge|brave)/policies/managed(/color\.json)?$' | head -n 20)
[[ -z $outside ]] || sed 's/^/  | /' <<<"$outside"
check "nothing under /usr or /etc changed during the tests" test -z "$outside"

step "back to the synced install"
run "install" install --dev --yes

printf '\n%d check(s) failed\n' "$failed"
exit "$((failed > 100 ? 100 : failed))"
