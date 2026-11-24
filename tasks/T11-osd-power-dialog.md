# T11 OSD, session menu, confirm dialog

**Priority** P0 · **Wave** 2 · **Depends on** Gate A · **Owns** `shell/plugins/nc77.osd/`, `shell/plugins/nc77.power/`, `shell/kit/NcConfirm.qml`

## Outcome
Volume/brightness feedback, the session menu and the shared confirm dialog (SURFACES.md S10, S11).

## Read first
Screenshots `sound`, `pause`, `confirm-save`, `save-game`, `uploading-combat-basics`. Upstream `shell/plugins/osd/`, the system/power entries in `default/omarchy/omarchy-menu.jsonc`, `shell/Ui/ConfirmDialog.qml` (behaviour only).

## Build
- **OSD** (panel; clone `omarchy.osd` so its IPC and triggers stay): card bottom-centre 520x84, caps label left (`MASTER VOLUME`, `BRIGHTNESS`, `MICROPHONE`, `KEYBOARD`), `NcSlider` with centred number; mute shows the OFF half of an `NcToggle` instead; Caps Lock and similar binary states show a toggle. Appears instantly, leaves after 1.2s with the collapse exit; repeated key presses update in place without re-animating.
- **Confirm dialog** (`NcConfirm`, in the kit so the hub can use it): layout of `confirm-save`: red glass card with icon and two lines; below it, right-aligned, `CONFIRM` and `CANCEL` buttons with key chips (Enter, Esc); default focus on CANCEL for destructive actions; background dimmed and blurred.
- **Session menu** (overlay): the `pause` layout. Items RESUME, LOCK, SUSPEND, LOG OUT, RESTART, SHUT DOWN (and HIBERNATE where Omarchy offers it), each calling the same command the stock menu calls. RESTART, SHUT DOWN and LOG OUT go through `NcConfirm`. Uptime and hostname in microtext at the bottom of the column. The installer binds it wherever the stock system menu was bound and adds it to our menu's System entry.

## Done when
- [ ] Scenes `osd-volume`, `osd-mute`, `osd-brightness`, `power-menu`, `power-confirm` vs `sound`, `pause`, `confirm-save`.
- [ ] Every session action verified in the VM (suspend may be verified by the command issued); cancel paths leave no overlay behind.
- [ ] OSD works on the monitor with focus; holding the volume key is smooth.
- [ ] Common acceptance checks pass; scorecard attached.
