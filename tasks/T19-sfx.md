# T19 Sound pack and SFX service

**Priority** P1 · **Wave** 3 · **Depends on** Gate B · **Owns** `sounds/`, `tools/gen-sfx`, `shell/plugins/nc77.sfx/`, `sfx` subcommand of the CLI

## Outcome
The interface makes the right small sounds, from an original sound pack we are free to ship (SURFACES.md S27, DESIGN.md §7).

## Read first
DESIGN.md §7, `tokens.json` `sound`, ADR-008, `docs/RESEARCH.md` (sound section: what may and may not be shipped). Listen to the reference video's audio around menu navigation, tab changes, toggles and notifications (extract short clips with ffmpeg and view their spectrograms) to characterise each sound: length, pitch range, noise vs tone, attack.

## Build
- `tools/gen-sfx`: a deterministic synthesiser script (Python standard library + numpy, or sox/ffmpeg filters) that produces every event in `tokens.json` as 48 kHz 16-bit mono WAV, peak-normalised to -6 dBFS, each within its maximum duration. Document the recipe per sound (oscillators, envelopes, filters). Compare spectrograms with the reference character; these are new sounds with the same character, not copies of the game's audio.
- `sounds/default/` with the generated files and `sounds/README.md` (licence: ours, MIT). CC0 samples may be mixed in only with source and licence recorded.
- `nc77.sfx` service: preloads the pack, exposes `Sfx.play(event)` to our plugins and an IPC target (`omarchy-shell nc77.sfx play <event>`), global volume and mute from `~/.config/omarchy-2077/sfx.json`, rate limit (hover at most every 40ms), silent when the session is muted or do-not-disturb is on, zero work when disabled.
- Wire events in the kit (hover, select, back, tab, toggles, slider tick) and in surfaces (open/close, notify, notify-urgent, error, confirm, screenshot, unlock, boot with the title splash). Typing sounds are out.
- `omarchy-2077 sfx on|off|volume <0-100>|import <dir>|pack <name>`: `import` copies a user's own files into `~/.local/share/omarchy-2077/sounds/<name>/` using a filename map (`sounds/import-map.example.json` maps our event names to file names; it lists the game's UI event names from RESEARCH.md as a convenience for owners extracting from their own copy). Imported packs are never committed; `.gitignore` covers them.

## Done when
- [ ] Every event has a sound; a table in the PR lists duration and peak.
- [ ] Latency from key press to sound under 30ms measured on a recording (or documented if the VM cannot show it).
- [ ] With SFX off no audio stream is opened (checked with `pw-top`/`wpctl status`).
- [ ] No audio file in the repo comes from the game.
