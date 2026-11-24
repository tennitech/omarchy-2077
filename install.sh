#!/bin/bash
# Installs Omarchy 2077 on this Omarchy. See bin/omarchy-2077.
exec "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/bin/omarchy-2077" install "$@"
