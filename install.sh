#!/bin/bash
# Installs Omarchy 2077 on this Omarchy. See bin/omarchy-2077.
#
#   ./install.sh [--dev] [--yes]                 from a clone: installs from it
#   curl -fsSL <raw install.sh> | bash [-s -- --yes]
#                                                clones (or updates) the mod into
#                                                ~/.local/share/omarchy-2077/source, then installs from there
#
# OMARCHY_2077_REPO and OMARCHY_2077_BRANCH pick another repository or branch.
set -euo pipefail

here=""
if [[ -n ${BASH_SOURCE[0]:-} && -f ${BASH_SOURCE[0]} ]]; then
  here=$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")
fi
if [[ -n $here && -x $here/bin/omarchy-2077 ]]; then
  exec "$here/bin/omarchy-2077" install "$@"
fi

# Piped into bash: fetch the source first. The checks that need the tree
# (version range, free space) run in omarchy-2077 install.
die() { echo "omarchy-2077: $*" >&2; exit 1; }
repo=${OMARCHY_2077_REPO:-https://github.com/tennitech/omarchy-2077.git}
branch=${OMARCHY_2077_BRANCH:-main}
# Beside, not into, the sounds/ and apps/ that install puts in the data directory.
dest=${XDG_DATA_HOME:-$HOME/.local/share}/omarchy-2077/source

command -v omarchy-theme-set >/dev/null || die "this is not an Omarchy session: omarchy-theme-set is not on PATH"
command -v git >/dev/null || die "git is required"
if [[ -d $dest/.git ]]; then
  git -C "$dest" pull --ff-only || die "could not update $dest"
elif [[ -e $dest ]]; then
  die "$dest exists and is not a clone; move it away first"
else
  mkdir -p "$(dirname "$dest")"
  git clone --depth 1 --branch "$branch" "$repo" "$dest" || die "could not clone $repo"
fi
# The summary and question need a terminal; stdin is this script.
if [[ -t 1 ]] && { : </dev/tty; } 2>/dev/null; then
  exec "$dest/bin/omarchy-2077" install "$@" </dev/tty
fi
exec "$dest/bin/omarchy-2077" install "$@"
