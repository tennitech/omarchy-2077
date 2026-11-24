# T09 Hub JOURNAL: notification history

**Priority** P1 · **Wave** 2 · **Depends on** T07, T10 · **Owns** `shell/plugins/nc77.hub/tabs/Journal.qml`

## Outcome
A JOURNAL tab that shows past notifications the way the game shows jobs and messages (SURFACES.md S09).

## Read first
Screenshots `journal`, `messages-2`, `character-database`, `vehicles-database`. Upstream `docs/notifications.md`, `shell/plugins/notifications/Store.js`. ADR-003.

## Build
Left column: collapsible groups per app (`NcListRow` header with count and chevron, gold NEW tag on unread), rows = notification titles, selected row solid. Right pane: title in caps, app and time in microtext, body in a bordered text block (gold outline for unread, cyan for read, as the two message bubbles in `messages-2`), actions as `NcButton`s. Hint keys: open, dismiss, dismiss group, clear all (confirm). Reads the same store the toasts use; no second store.

## Done when
- [ ] Scene `hub-journal` with 12 seeded notifications from 4 apps vs `journal` and `messages-2`.
- [ ] Dismiss and clear change the store and the toast stack consistently; body text is plain text (markup-shaped input is shown literally; add the regression test the make-plugin skill asks for).
- [ ] Common acceptance checks pass; scorecard attached.
