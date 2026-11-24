#!/bin/bash
# Removes Omarchy 2077 and restores what was there before. See bin/omarchy-2077.
exec "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/bin/omarchy-2077" uninstall "$@"
