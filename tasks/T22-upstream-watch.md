# T22 Upstream watch

**Priority** P0 · **Wave** 4 · **Depends on** T21 · **Owns** `tools/upstream-watch`, `.github/workflows/upstream-watch.yml`, `compat/`, `docs/MAINTAINING.md`

## Outcome
When Omarchy changes something we depend on, an issue appears with everything needed to fix it, without anyone watching (ARCHITECTURE.md "Staying current").

## Build
- `tools/upstream-watch`: fetch upstream `quattro`; diff each path in `compat/watch.txt` between `compat/pin` and HEAD; for cloned plugins, diff our copy's recorded source against upstream's current source and attempt a three-way merge into a scratch branch; output a markdown report (changed files with short diffs, new/removed manifest fields, new `shell.toml` keys we do not set, removed keys we do set, new built-in plugins or surfaces we do not style).
- Workflow nightly + manual: run the watch; boot the current stable image (and `edge` when a VM image exists), install the mod, run `doctor` and all scenes. If the report is empty and everything passes: open a PR bumping `compat/pin`. Otherwise create or update a single issue `Upstream drift` with the report, failing scenes' side-by-sides, and a checklist of files to touch. Label `drift`.
- `docs/MAINTAINING.md`: how to handle a drift issue by hand or with an agent (the issue text is written to be a complete prompt), how to re-clone a built-in plugin and reapply our view, how to cut a release, how to add a surface.
- Devin automation recipe in `devin/automation-drift.md`: trigger on issues labelled `drift`, session prompt, spend cap. Mark clearly that it only works while a Devin plan is active.

## Done when
- [ ] Simulated drift (pin moved back 200 commits) produces a correct, readable issue in a test run.
- [ ] A clean run produces the pin-bump PR.
- [ ] Workflow stays under 15 minutes.
