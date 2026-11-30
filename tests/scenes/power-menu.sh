# The session menu (T11, docs/SURFACES.md S11) against the game's pause menu.
# Before the capture it checks, through real input (QMP keys and pointer):
#   - Super+Escape (the stock System menu's key, rebound by the installer)
#     opens it, and so does the shell's IPC; Esc closes it and leaves no layer;
#   - the rows are RESUME, LOCK, SUSPEND and HIBERNATE where Omarchy offers
#     them (their `when` guards, run here), LOG OUT, RESTART, SHUT DOWN, and
#     each one's command is exactly the System menu's (system.lock, ...);
#   - Up/Down, Home/End move the cursor; hover selects; a click on RESUME
#     closes; Enter on LOCK, a click on SUSPEND (and Enter on HIBERNATE) issue
#     their commands and close;
#   - the installed bindings: Super+Escape and XF86PowerOff run nc77.power,
#     inside the installer's marked block, which uninstall's cut takes out
#     whole (simulated on copies: uninstall itself is not run here);
#   - the System submenu of the Omarchy menu lists the session menu.
# Nothing is run for real: the test hook (power-helpers.bash) records each
# command instead. The capture is the menu as opened, nothing selected and
# the pointer away, as pause.png has it.
# shellcheck shell=bash disable=SC2034
REF=pause
SETTLE=1.5
# shellcheck source=power-helpers.bash
source "$NC77_ROOT/tests/scenes/power-helpers.bash"

expect_rows() {
  # What Omarchy offers here, by the System menu's own guards.
  vm_sh 'r="resume lock"
    if ! omarchy-toggle-enabled suspend-off && ! omarchy-sleep-disabled; then r="$r suspend"; fi
    if omarchy-hibernation-available && ! omarchy-sleep-disabled; then r="$r hibernate"; fi
    echo "$r logout restart shutdown"' 2>/dev/null
}

setup() {
  local want got id entry act at
  reset_desktop
  park_pointer
  power_hook_on
  power_close

  # By its binding, then Esc.
  pcheck "no question is left over from an earlier open" power_is '.confirm.shown == false and .asking == ""' 5
  vm key meta_l-esc
  pcheck "Super+Escape opens the session menu" layer_present nc77-power 10
  pcheck "it opens with nothing selected" power_is '.opened and .cursor == -1' 10
  power_is '.focus == "menu"' 5 || true
  vm key esc
  pcheck "Esc closes it and leaves no layer" layer_absent nc77-power 5
  pcheck "Esc issued nothing" nothing_issued

  # By IPC: the rows Omarchy offers, each with the System menu's command.
  power_open || power_failed=$((power_failed + 1))
  want=$(expect_rows)
  got=$(power_get '[.rows[].id] | join(" ")')
  power_log "rows: $got (Omarchy offers: $want)"
  pcheck "the rows are what Omarchy's System menu offers" test "$got" = "$want"
  for id in lock suspend hibernate logout restart shutdown; do
    [[ " $got " == *" $id "* ]] || continue
    case $id in restart) entry=system.reboot ;; *) entry=system.$id ;; esac
    act=$(upstream_action "$entry")
    power_log "$id runs '$(power_get ".rows[] | select(.id == \"$id\") | .action")', $entry is '$act'"
    pcheck "$id runs exactly $entry's command" power_is "(.rows[] | select(.id == \"$id\") | .action) == \"$act\" and \"$act\" != \"\"" 2
  done
  pcheck "LOG OUT, RESTART and SHUT DOWN ask first, the rest do not" \
    power_is '[.rows[] | select(.asks) | .id] == ["logout", "restart", "shutdown"]' 2
  power_log "info line: $(power_get .info), version: $(power_get .version)"
  pcheck "the foot shows the hostname" power_is ".info | startswith(\"$(vm_sh 'cat /proc/sys/kernel/hostname')\")" 2

  # Keys.
  vm key down
  pcheck "Down selects the first row" power_is '.cursor == 0'
  vm key down
  vm key down
  pcheck "Down twice more reaches the third" power_is '.cursor == 2'
  vm key up
  pcheck "Up goes back one" power_is '.cursor == 1'
  vm key end
  pcheck "End goes to the last row" power_is '.cursor == ((.rows | length) - 1)'
  vm key home
  pcheck "Home goes to the first row" power_is '.cursor == 0'

  # Pointer: hover selects, a click on RESUME closes.
  at=$(power_row_xy restart)
  # shellcheck disable=SC2086
  [[ -n $at ]] && hover_at $at
  pcheck "hover selects RESTART" power_is ".cursor == $(power_row restart)"
  # Real motion onto the row first (a warp alone may not reach the layer).
  at=$(power_row_xy resume)
  # shellcheck disable=SC2086
  [[ -n $at ]] && hover_at $at
  pcheck "hover selects RESUME" power_is ".cursor == 0"
  # shellcheck disable=SC2086
  [[ -n $at ]] && click_at $at
  layer_absent nc77-power 5 || power_log "after the click: $(power_state | jq -c '{opened, cursor, asking, focus, confirm: .confirm.shown}')"
  pcheck "a click on RESUME closes and leaves no layer" layer_absent nc77-power 1
  pcheck "RESUME issued nothing" nothing_issued
  park_pointer

  # A click outside the column resumes too.
  power_open || true
  click_at 1100 500
  pcheck "a click outside the column closes" layer_absent nc77-power 5
  park_pointer

  # LOCK by Enter: the hook is checked on it before anything else is issued.
  power_open || true
  power_cursor_to lock || true
  vm key ret
  pcheck "Enter on LOCK closes the menu" layer_absent nc77-power 5
  act=$(upstream_action system.lock)
  if ! issued "$act"; then
    power_log "FAIL LOCK did not reach the test hook (recorded: '$(power_issued)'); stopping before SUSPEND"
    power_failed=$((power_failed + 1))
    power_shell_log
    return 0
  fi
  power_log "PASS LOCK issued '$act' (recorded by the test hook, not run)"
  power_clear_issued

  # SUSPEND by a click, HIBERNATE by Enter, where offered.
  if [[ " $got " == *" suspend "* ]]; then
    power_open || true
    at=$(power_row_xy suspend)
    # shellcheck disable=SC2086
    [[ -n $at ]] && click_at $at
    pcheck "a click on SUSPEND closes the menu" layer_absent nc77-power 5
    act=$(upstream_action system.suspend)
    pcheck "SUSPEND issued '$act'" issued "$act"
    power_clear_issued
    park_pointer
  else
    power_log "SUSPEND is not offered here; not checked"
  fi
  if [[ " $got " == *" hibernate "* ]]; then
    power_open || true
    power_cursor_to hibernate || true
    vm key ret
    act=$(upstream_action system.hibernate)
    pcheck "HIBERNATE issued '$act'" issued "$act"
    power_clear_issued
  else
    power_log "HIBERNATE is not offered here (omarchy-hibernation-available fails); not checked"
  fi

  # L locks at once.
  power_open || true
  vm key l
  pcheck "L locks at once" issued "$(upstream_action system.lock)"
  pcheck "and closes the menu" layer_absent nc77-power 5
  power_clear_issued

  # The installed keys and the menu row.
  power_log "binds: $(vm_sh "hyprctl binds -j | jq -c '[.[] | select((.key | ascii_downcase) == \"escape\" and .modmask == 64 or .key == \"XF86PowerOff\") | {key, modmask, arg}]'" 2>/dev/null)"
  # Hyprland reports a Lua bind's dispatcher as a function id, not a command,
  # so what each key runs is read from the marked block; that Super+Escape
  # reaches nc77.power was checked by pressing it above. One bind per key
  # means o.rebind took the stock one off.
  pcheck "Super+Escape has one bind (the stock one is gone)" wait_for 3 "hyprctl binds -j | jq -e '[.[] | select((.key | ascii_downcase) == \"escape\" and .modmask == 64)] | length == 1'"
  pcheck "XF86PowerOff has one bind (the stock one is gone)" wait_for 3 "hyprctl binds -j | jq -e '[.[] | select(.key == \"XF86PowerOff\")] | length == 1'"
  pcheck "the block rebinds Super+Escape to nc77.power" wait_for 3 "grep -qxF 'o.rebind(\"SUPER + ESCAPE\", \"System menu\", \"omarchy-shell shell toggle nc77.power\")' ~/.config/hypr/bindings.lua"
  pcheck "the block rebinds XF86PowerOff to nc77.power, locked as the stock one" wait_for 3 "grep -qxF 'o.rebind(\"XF86PowerOff\", \"Power menu\", \"omarchy-shell shell toggle nc77.power\", { locked = true })' ~/.config/hypr/bindings.lua"
  pcheck "both bindings sit in the installer's marked block" wait_for 3 "sed -n '/omarchy-2077 begin/,/omarchy-2077 end/p' ~/.config/hypr/bindings.lua | grep -c 'nc77.power' | grep -qxF 2"
  pcheck "uninstall's cut leaves no nc77.power binding (on a copy)" wait_for 3 "! sed '/omarchy-2077 begin/,/omarchy-2077 end/d' ~/.config/hypr/bindings.lua | grep -q 'nc77.power'"
  pcheck "uninstall's cut leaves no session menu row (on a copy)" wait_for 3 "! sed '/omarchy-2077 begin/,/omarchy-2077 end/d' ~/.config/omarchy/extensions/omarchy-menu.jsonc | grep -q 'nc77.power'"
  menu_open system || true
  pcheck "the Omarchy menu's System submenu lists the session menu" menu_is '[.rows[].id] | index("system.session") != null'
  menu_close

  # The still: as opened, nothing selected, the pointer away.
  power_open || true
  park_pointer
  power_log "state: $(power_state | jq -c . 2>/dev/null || echo unavailable)"
  power_shell_log
  power_log "$power_failed check(s) failed"
}

teardown() {
  power_close
  power_hook_off
  reset_desktop
  (( power_failed == 0 )) || exit 1
}
