#!/bin/bash
# Idempotent setup for an agent or CI machine: everything tools/vm, tools/shots,
# tools/sxs and tools/check need. Ubuntu/Debian (apt) or Arch (pacman).
#
#   tools/bootstrap.sh [--fetch]    --fetch also downloads the stable VM image
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
sudo=""; (( EUID == 0 )) || sudo=sudo

have() { command -v "$1" >/dev/null 2>&1; }

if have apt-get; then
  pkgs=(qemu-system-x86 qemu-utils openssh-client curl jq rsync socat aria2 zstd bc
    shellcheck glslang-tools imagemagick ffmpeg python3 python3-pil python3-tomli
    qt6-declarative-dev-tools qt6-declarative-dev qml6-module-qtquick qml6-module-qtquick-controls
    qml6-module-qtquick-layouts qml6-module-qtquick-shapes qml6-module-qtqml-workerscript)
  missing=()
  for p in "${pkgs[@]}"; do dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "install ok installed" || missing+=("$p"); done
  if (( ${#missing[@]} )); then
    $sudo env DEBIAN_FRONTEND=noninteractive apt-get update -qq
    $sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends "${missing[@]}"
  fi
  # /usr/bin/qmllint on Ubuntu is the Qt5 qtchooser stub.
  if [[ -x /usr/lib/qt6/bin/qmllint && $(readlink -f "$(command -v qmllint || true)") != /usr/lib/qt6/bin/qmllint ]]; then
    $sudo ln -sf /usr/lib/qt6/bin/qmllint /usr/local/bin/qmllint
  fi
  if ! have gh; then
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | $sudo tee /usr/share/keyrings/githubcli-archive-keyring.gpg >/dev/null
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" |
      $sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
    $sudo apt-get update -qq && $sudo apt-get install -y -qq gh
  fi
elif have pacman; then
  $sudo pacman -S --needed --noconfirm qemu-base openssh curl jq rsync socat aria2 zstd bc shellcheck glslang \
    imagemagick ffmpeg python python-pillow qt6-declarative github-cli
  [[ -x /usr/lib/qt6/bin/qmllint ]] && ! have qmllint && $sudo ln -sf /usr/lib/qt6/bin/qmllint /usr/local/bin/qmllint
else
  echo "tools/bootstrap.sh: no apt-get or pacman; install the packages listed in this script by hand" >&2
  exit 1
fi

if [[ -e /dev/kvm && ! -w /dev/kvm ]]; then
  echo "tools/bootstrap.sh: /dev/kvm is not writable; add yourself to the kvm group (sudo usermod -aG kvm $USER) and log in again" >&2
fi

if [[ ${1:-} == --fetch ]]; then
  "$root/tools/vm" fetch --channel stable >/dev/null
fi

for t in qemu-system-x86_64 qemu-img ssh jq rsync socat magick ffmpeg shellcheck glslangValidator qmllint gh; do
  have "$t" || { [[ $t == magick ]] && have convert; } || echo "tools/bootstrap.sh: warning: $t not found" >&2
done
python3 -c 'import PIL' || echo "tools/bootstrap.sh: warning: Pillow is missing" >&2
echo "tools/bootstrap.sh: ok"
