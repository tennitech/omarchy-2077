# FX level full (T14): fx/full.frag adds the bulged tube with black rounded
# corners. The grid shows how far the picture moves from the pointer; the
# largest offset is the figure in the hub's note under Curvature.
# See fx-helpers.bash for the checks and the captures.
# shellcheck shell=bash
# shellcheck source=fx-helpers.bash
source "$NC77_ROOT/tests/scenes/fx-helpers.bash"

setup() { fx_setup full; }
teardown() { fx_teardown; }
