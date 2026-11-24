# T10 Notification toasts

**Priority** P0 · **Wave** 2 · **Depends on** Gate A · **Owns** `shell/plugins/nc77.toasts/`

## Outcome
Notifications look like the game's HUD messages (SURFACES.md S08) and keep all of Omarchy's notification behaviour.

## Read first
SURFACES.md S08, DESIGN.md §5 "Toast", ADR-003. Screenshots `level-up`, `entering-a-new-area`, `incoming-call`, `new-messages`, `attention`, `street-cred`, `job-objectives`, `militech-datashard`. Upstream `docs/notifications.md` and `shell/plugins/notifications/`.

## Build
- Follow ADR-003. Delivery, security filtering, markup handling, actions, do-not-disturb and history must remain upstream's logic; only `Toast.qml`'s view and layout are ours.
- Templates: `info` (icon box with bracket corners, gold caps category = app name, title typed on, optional one-line body in red), `message` (48px portrait frame with app icon or image hint, sender in caps, up to three lines of body in paper), `success` (solid `cyanSoft` banner, dark caps text, small chevron icon; used for low-urgency "done" notifications that carry a success hint), `critical` (red glass card with `ATTENTION` strip and hazard stripes, stays until dismissed), `progress` (when a value hint is present: `NcProgress` with percent).
- Template choice is a pure function of urgency, category and hints, unit-tested in JS.
- Placement top-right below the bar (uses `barSizeFor`), 12px gaps, max 4 visible then a `+N` chip; each tilts 2 degrees toward centre (geometry curvature); enter = glitch-in from the right, exit = collapse to a line.
- Action buttons as `NcButton` with key chips for the first two; click body = default action; right-click dismiss.

## Done when
- [ ] Scenes `toast-info`, `toast-message`, `toast-success`, `toast-critical`, `toast-progress`, `toast-stack` vs the references above.
- [ ] Upstream's notification tests (those that apply to the view-independent logic) pass with our plugin active; a markup-injection test shows literal text.
- [ ] Sending 50 notifications in a second does not drop frames into the hundreds of ms or leak items; long text wraps and truncates cleanly.
- [ ] Common acceptance checks pass; scorecard attached.
