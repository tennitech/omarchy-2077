import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.Commons

// Interface sounds (DESIGN.md section 7, ADR-008). Our plugins call
// IpcRegistry.call("nc77.sfx", "play", [event]) in process; scripts call
// `omarchy-shell nc77.sfx play <event>`. Settings come from
// ~/.config/omarchy-2077/sfx.json ({ "enabled", "volume" 0-100, "pack" }),
// written by `omarchy-2077 sfx`; the event list, default volume and hover gap
// from the default pack's pack.json, which tools/gen-sfx writes from
// design/tokens.json. While disabled the only thing alive is the watch on the
// settings file: the player, and with it every audio stream, is unloaded.
Item {
  id: root

  // Injected by omarchy-shell.
  property var shell: null

  readonly property string home: Quickshell.env("HOME")
  readonly property string dataHome: Quickshell.env("XDG_DATA_HOME") || home + "/.local/share"
  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"
  readonly property string soundsDir: dataHome + "/omarchy-2077/sounds"

  property var events: []
  property real defaultVolume: 0
  property int hoverGapMs: 0
  property bool configured: false
  property bool wanted: true
  property real volumeSetting: -1
  readonly property real volume: volumeSetting < 0 ? defaultVolume : volumeSetting
  property string pack: "default"
  property double lastHover: 0
  property bool playerReady: false
  property bool loggedFailure: false

  readonly property bool sinkMuted: !!(Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio
                                       && Pipewire.defaultAudioSink.audio.muted)
  property bool doNotDisturb: false
  readonly property bool active: configured && wanted && events.length > 0
  readonly property bool silent: sinkMuted || doNotDisturb

  signal playRequested(string event)

  function parse(text, what) {
    try {
      return JSON.parse(String(text || "{}")) || {}
    } catch (e) {
      console.warn("nc77.sfx: ignoring unreadable " + what + ": " + e)
      return {}
    }
  }

  function applyConfig(text) {
    const read = parse(text, "sfx.json")
    root.wanted = read.enabled !== false
    const v = Number(read.volume)
    root.volumeSetting = typeof read.volume === "number" && isFinite(v) ? Math.max(0, Math.min(100, v)) / 100 : -1
    const name = String(read.pack || "default")
    root.pack = /^[A-Za-z0-9._-]+$/.test(name) && name !== "." && name !== ".." ? name : "default"
    root.configured = true
  }

  function applyPack(text) {
    const read = parse(text, "pack.json")
    root.events = Array.isArray(read.events) ? read.events.map(String) : []
    root.defaultVolume = Number(read.defaultVolume) || 0
    root.hoverGapMs = Number(read.hoverGapMs) || 0
  }

  function packUrl(name, event) {
    return "file://" + root.soundsDir + "/" + name + "/" + event + ".wav"
  }

  // "ok", or why nothing played: unknown, off, silent, limited, loading.
  function play(event) {
    const name = String(event || "")
    if (root.events.indexOf(name) === -1) return "unknown"
    if (!root.active) return "off"
    if (root.silent) return "silent"
    if (!root.playerReady) return "loading"
    if (name === "hover") {
      const now = Date.now()
      if (now - root.lastHover < root.hoverGapMs) return "limited"
      root.lastHover = now
    }
    root.playRequested(name)
    return "ok"
  }

  function syncPlayer() {
    if (root.active && playerLoader.status === Loader.Null) {
      playerLoader.setSource(Qt.resolvedUrl("Player.qml"), { service: root })
    } else if (!root.active && playerLoader.status !== Loader.Null) {
      playerLoader.source = ""
      root.playerReady = false
    }
  }

  onActiveChanged: syncPlayer()

  // Rebuilds the player so it decodes the pack's files again.
  function reloadPack() {
    if (playerLoader.status === Loader.Null) return
    playerLoader.source = ""
    root.playerReady = false
    syncPlayer()
  }

  FileView {
    id: config
    path: root.configHome + "/omarchy-2077/sfx.json"
    watchChanges: true
    printErrors: false
    onLoaded: root.applyConfig(config.text())
    onLoadFailed: root.applyConfig("{}")
    onFileChanged: config.reload()
  }

  FileView {
    id: packInfo
    path: root.soundsDir + "/default/pack.json"
    watchChanges: true
    onLoaded: root.applyPack(packInfo.text())
    onLoadFailed: root.applyPack("{}")
    onFileChanged: packInfo.reload()
  }

  // Omarchy's notification service keeps do-not-disturb here
  // (shell/plugins/notifications/Service.qml, quiet.json); a third-party
  // plugin cannot reach the service itself.
  FileView {
    id: quiet
    path: root.active ? root.home + "/.local/state/omarchy/notifications/quiet.json" : ""
    watchChanges: true
    printErrors: false
    onLoaded: root.doNotDisturb = root.parse(quiet.text(), "quiet.json").dnd === true
    onLoadFailed: root.doNotDisturb = false
    onFileChanged: quiet.reload()
  }

  PwObjectTracker {
    objects: root.active && Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
  }

  // A separate file, so a system without QtMultimedia logs once and stays
  // silent instead of failing the whole service (ADR-008).
  Loader {
    id: playerLoader
    onStatusChanged: {
      if (playerLoader.status === Loader.Error && !root.loggedFailure) {
        root.loggedFailure = true
        console.warn("nc77.sfx: the sound player did not load (QtMultimedia missing?); staying silent")
      }
    }
  }

  ShellIpc {
    target: "nc77.sfx"

    function play(event: string): string {
      return root.play(event)
    }

    function status(): string {
      return JSON.stringify({
        enabled: root.wanted, volume: Math.round(root.volume * 100), pack: root.pack,
        loaded: root.playerReady, muted: root.sinkMuted, doNotDisturb: root.doNotDisturb
      })
    }

    function reload(): string {
      config.reload()
      return "ok"
    }

    function reloadPack(): string {
      root.reloadPack()
      return "ok"
    }
  }
}
