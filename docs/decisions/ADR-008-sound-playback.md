# ADR-008 Sound playback

Status: accepted (T00, upstream `quattro` @ `94a8c3c`)

## Context
- `qt6-multimedia` is in Omarchy's base package list (`install/omarchy-base.packages:130`); PipeWire with `pipewire-pulse` is installed (`install/omarchy-other.packages:36,40`). Plugins run unsandboxed in the shell's QML engine (`default/agents/skills/omarchy-make-plugin/SKILL.md:125`), and the registry has no import allowlist (`shell/services/PluginRegistry.qml` validates only the manifest and entry-point paths), so `import QtMultimedia` is available to a plugin. Upstream itself plays no UI sounds.
- `SoundEffect` decodes an uncompressed WAV once and plays it from memory through Qt's audio output (PulseAudio API on PipeWire). Its latency is the audio quantum plus a buffer, and nothing is spawned.
- `pw-play` (from `pipewire`) spawns a process per sound. Each play pays for fork/exec, file open and decode, and stream setup before the first sample. That makes it slower and less predictable than a preloaded effect, and it costs CPU on hover-rate events.

## Decision
`nc77.sfx` is a `service` that preloads one `SoundEffect` per event (WAV, 48 kHz, 16-bit) and plays from memory. `pw-play` is not used. T19 measures the click-to-sound latency in the VM and records the number. The acceptance bound is 50 ms at the default PipeWire quantum.

## Consequence
The sound pack ships as WAV. No new package is needed. If `QtMultimedia` fails to load on a platform, the service logs once and stays silent; it never falls back to spawning processes.
