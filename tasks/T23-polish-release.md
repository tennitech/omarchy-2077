# T23 Polish, docs, public export, release

**Priority** P0 · **Wave** 4 · **Depends on** T21, T22 · **Owns** `README.md`, `docs/USER-GUIDE.md`, `tools/export-public`, release notes

## Outcome
Version 1.0: consistent across every surface, documented, and ready to be made public if the owner decides to.

## Build
- **Consistency sweep:** run every scene at 1920x1080 scale 1, 2560x1440, 3840x2160 scale 2, FX off/subtle; make one contact sheet per configuration; fix any surface that disagrees with the kit (spacing rhythm, type styles, hint bars, focus visibility). File follow-up issues for anything not fixed, each with a screenshot.
- **Performance:** shell memory and idle CPU with the mod vs stock (same VM), startup time to bar mapped, menu open time; record in `docs/PERF.md`; fix anything more than 25% worse than stock at idle.
- **User guide:** install on a PC, in Try Omarchy on a Mac, in a VM on Windows; keys; the hub; FX and SFX; safe mode; update; uninstall; troubleshooting; how to import your own sounds; the unofficial-fan-work notice.
- **`tools/export-public`:** produces a clean tree without `reference/`, `devin/`, `tasks/`, gate evidence and anything listed in `.exportignore`, with fresh history, and runs `tools/check`'s forbidden-string scan on it. The owner decides whether to publish; the script only prepares.
- **Gate C pack:** `tools/gate C` plus a one-page checklist for the owner to run on the Mac (install, look at each surface, `omarchy update`, uninstall), with a place to note differences.
- Tag `v1.0.0` after Gate C passes; release notes list surfaces, known gaps, and the Omarchy version range.

## Done when
- [ ] Contact sheets for all configurations attached; no P0/P1 scene fails its scorecard.
- [ ] `docs/PERF.md` filled with numbers.
- [ ] `tools/export-public` output passes `tools/check` and contains no file from `reference/`.
- [ ] Gate C recorded as passed in `tasks/README.md`.
