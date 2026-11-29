# FX level subtle (T14), the default: scanlines, grain, vignette and fringe
# from fx/subtle.frag over the whole output, with no geometric distortion,
# so every dot of the grid, the corner pixels included, shows where it was
# drawn (the pointer lands on what it shows).
# See fx-helpers.bash for the checks and the captures.
# shellcheck shell=bash
# shellcheck source=fx-helpers.bash
source "$NC77_ROOT/tests/scenes/fx-helpers.bash"

setup() { fx_setup subtle; }
teardown() { fx_teardown; }
