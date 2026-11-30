# FX level off (T14): no screen shader is loaded (Hyprland's option reads
# back empty, also after a reload) and the kit's effects are off; the grid
# of dots shows where it was drawn.
# See fx-helpers.bash for the checks and the captures.
# shellcheck shell=bash
# shellcheck source=fx-helpers.bash
source "$NC77_ROOT/tests/scenes/fx-helpers.bash"

setup() { fx_setup off; }
teardown() { fx_teardown; }
