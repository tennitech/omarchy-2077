# Sound pack

`default/` is the interface sound pack: original sounds synthesised by `tools/gen-sfx`, part of this repository and under its MIT licence. No recorded or sampled audio is used, from the game or from anywhere else. The character follows DESIGN.md section 7 (short, dry, synthetic) and what the reference walkthrough sounds like: clicks with most of their energy between 4 and 7 kHz, tonal chirps around 1 to 2 kHz, low thumps under 150 Hz.

Every file is 48 kHz, 16-bit, mono WAV (Qt's `SoundEffect` plays it from memory, ADR-008), peak-normalised to -6 dBFS and within its `sound.maxDurationMs` in `design/tokens.json`.

## Regenerating

```sh
tools/gen-sfx            # writes sounds/default/<event>.wav for every event in design/tokens.json
tools/gen-sfx --check    # fails if a file is missing, differs from the generator, or breaks the rules above
tools/gen-sfx --table    # prints the table below
```

The generator needs Python 3 and NumPy, nothing else. Noise comes from fixed per-event seeds, so the output is the same on every run. Change a sound by editing its recipe function in `tools/gen-sfx`, run it, listen, and commit the script and the WAV together.

## The sounds

Parts: *click* is white noise through a high-pass and a two-pole low-pass with a fast exponential decay; *blip* is a sine or band-limited square/saw with an optional exponential pitch glide and an attack/decay envelope; *sweep* is noise through a band-pass whose centre glides.

| Event | Recipe |
|---|---|
| `hover` | click 4 to 9 kHz, 4 ms decay, under a 3.2 to 3.0 kHz sine blip with 6 ms decay |
| `select` | two clicks 38 ms apart (the second brighter) over a 95 to 55 Hz sine thump |
| `back` | click, then a square 1500 to 520 Hz falling glide through a 4 kHz low-pass |
| `open` | noise sweep rising 400 to 5000 Hz with a sine 300 to 1200 Hz under it, a soft click at the top |
| `close` | the open sweep falling and faster: noise 4500 to 350 Hz, sine 1100 to 260 Hz |
| `tab` | two ticks 30 ms apart, at 2.4 and 3.2 kHz |
| `toggle-on` | click and a short square tone at 880 Hz |
| `toggle-off` | the same a major third lower (698 Hz) |
| `slider-tick` | very short bright click 5 to 11 kHz with a 4.2 kHz blip |
| `notify` | three-note square chirp rising 1320, 1760, 2640 Hz, 60 ms apart |
| `notify-urgent` | five notes 1760, 2640, 1760, 2640, 3520 Hz, 50 ms apart |
| `error` | low double buzz: band-limited saw 110 Hz with 8 Hz tremolo, two 110 ms bursts |
| `confirm` | click, square notes 990 then 1480 Hz, soft 90 to 60 Hz thump |
| `boot` | detuned saw drone rising 55 to 110 Hz, noise sweep 200 to 8000 Hz, nine glitch clicks, two-note chime 880 and 1320 Hz |
| `unlock` | rising square arpeggio 660, 990, 1320, 1980 Hz over a rising noise sweep |
| `screenshot` | shutter: two noise clicks 70 ms apart, the second darker, and a faint 2 kHz ping |

| Event | Duration (ms) | Limit (ms) | Peak (dBFS) |
|---|---:|---:|---:|
| `hover` | 45 | 60 | -6.0 |
| `select` | 170 | 180 | -6.0 |
| `back` | 170 | 400 | -6.0 |
| `open` | 320 | 400 | -6.0 |
| `close` | 250 | 400 | -6.0 |
| `tab` | 90 | 400 | -6.0 |
| `toggle-on` | 130 | 400 | -6.0 |
| `toggle-off` | 130 | 400 | -6.0 |
| `slider-tick` | 25 | 400 | -6.0 |
| `notify` | 240 | 400 | -6.0 |
| `notify-urgent` | 310 | 400 | -6.0 |
| `error` | 290 | 400 | -6.0 |
| `confirm` | 240 | 400 | -6.0 |
| `boot` | 3400 | 4000 | -6.0 |
| `unlock` | 360 | 400 | -6.0 |
| `screenshot` | 170 | 400 | -6.0 |

## Playing them

The `nc77.sfx` service plugin preloads the pack and plays an event on request: our plugins call `IpcRegistry.call("nc77.sfx", "play", [event])`, scripts run `omarchy-shell nc77.sfx play <event>`. It is silent while the default output is muted or do-not-disturb is on, plays `hover` at most once per 40 ms, and with sounds off it unloads the player so no audio stream is open.

```sh
omarchy-2077 sfx              # current settings (~/.config/omarchy-2077/sfx.json)
omarchy-2077 sfx on | off
omarchy-2077 sfx volume 35    # 0 to 100
omarchy-2077 sfx pack <name>  # a pack in ~/.local/share/omarchy-2077/sounds/
```

## Importing your own sounds

`omarchy-2077 sfx import <dir> [name]` copies files you own into `~/.local/share/omarchy-2077/sounds/<name>/` (default name `imported`), one per event, picked by file name using `<dir>/import-map.json` or else `import-map.example.json` here. Files that are not WAV are converted with ffmpeg. Events with no match are linked to the default sound. Then `omarchy-2077 sfx pack <name>` switches to it.

Imported packs are local only: they never go into this repository (`sounds/local/` and `sounds/imported/` are ignored should you keep a copy here) and uninstall leaves them in place.
