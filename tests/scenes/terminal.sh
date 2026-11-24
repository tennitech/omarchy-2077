# The terminal alone (docs/SURFACES.md S20): the Starship prompt in a git
# repository, ls --color, a failing command (red prompt and exit status), then a
# 256-colour chart.
# shellcheck shell=bash disable=SC2034
REF=messages
SETTLE=2

setup() {
  reset_desktop
  vm_sh 'rm -rf /tmp/nc77-term && mkdir -p /tmp/nc77-term/{docs,src} && cd /tmp/nc77-term &&
    git init -q -b main && touch README.md notes.txt &&
    printf "%s\n" "#!/bin/bash" "for i in {0..255}; do" "  printf \"\\e[48;5;%sm %3s \\e[0m\" \$i \$i" "  (( (i + 1) % 16 )) || echo" "done" >colors.sh && chmod +x colors.sh &&
    ln -s README.md link.md && git add README.md && git -c user.name=scene -c user.email=scene@localhost commit -qm init && echo x >>notes.txt'
  vm_sh 'setsid uwsm-app -- xdg-terminal-exec --dir=/tmp/nc77-term >/dev/null 2>&1 &'
  wait_for 20 'hyprctl activewindow -j | jq -e ".class | test(\"foot|ghostty|alacritty|kitty\"; \"i\")"'
  sleep 1
  vm_sh 'wtype "cd /tmp/nc77-term; clear"; wtype -k Return; sleep 0.5
    wtype "ls --color -la"; wtype -k Return; sleep 0.5
    wtype "cat missing.txt"; wtype -k Return; sleep 0.5
    wtype "./colors.sh"; wtype -k Return'
}
teardown() { reset_desktop; }
