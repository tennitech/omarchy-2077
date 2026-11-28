// SOUND: the default output and input with their volume and mute, one slider
// per application playing, and the interface sounds (nc77.sfx). Everything is
// read from and written to PipeWire as upstream's audio panel does
// (shell/plugins/panels/audio), so the volume keys, the bar and this tab
// always agree. The interface sound settings are nc77.sfx's own file,
// ~/.config/omarchy-2077/sfx.json ({ "enabled", "volume" 0-100 }).
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.Commons as Commons
import ".."
import "../kit"

Tab {
  id: tab

  readonly property var nodes: Pipewire.nodes ? Pipewire.nodes.values : []
  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource

  // The devices and playing applications, as plain rows ({ id, name }):
  // PipeWire deletes nodes outright, and a list built from the nodes
  // themselves can be read while one is being torn down (upstream's audio
  // panel, Model.rowSnapshot). Each row finds its node again through nodeFor.
  property var sinkRows: []
  property var sourceRows: []
  property var streamRows: []

  readonly property var liveSinks: pick(function(n) { return n.isSink && !n.isStream })
  readonly property var liveSources: pick(function(n) { return !n.isSink && !n.isStream && String(n.name || "") !== "quickshell" })
  // Playback streams; ours (the interface sounds) have their own rows below.
  readonly property var liveStreams: pick(function(n) { return n.isStream && n.isSink && !tab.isShell(n) })

  readonly property bool hasSink: !!(sink && sink.audio)
  readonly property bool hasSource: !!(source && source.audio)

  readonly property string sfxPath: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/omarchy-2077/sfx.json"
  property bool sfxEnabled: true
  // 0..100; -1 while the file does not set it.
  property int sfxVolume: -1
  readonly property int sfxDefault: Math.round(Tokens.sound.defaultVolume * 100)
  property var sfxPending: null

  function pick(test) {
    var out = []
    for (var i = 0; i < nodes.length; i++) {
      var n = nodes[i]
      if (n && n.audio && test(n)) out.push(n)
    }
    return out
  }

  function rowsOf(list) {
    var out = []
    for (var i = 0; i < list.length; i++)
      if (list[i] && list[i].id !== undefined) out.push({ id: list[i].id, name: String(list[i].name || "") })
    return out
  }

  function snapshot() {
    sinkRows = rowsOf(liveSinks)
    sourceRows = rowsOf(liveSources)
    streamRows = rowsOf(liveStreams)
  }

  function nodeFor(row) {
    if (!row) return null
    for (var i = 0; i < nodes.length; i++) {
      var n = nodes[i]
      if (n && n.id === row.id && String(n.name || "") === row.name) return n
    }
    return null
  }

  function props(node) {
    return node && node.ready && node.properties ? node.properties : {}
  }

  function isShell(node) {
    var p = props(node)
    return /quickshell/i.test(String(p["application.process.binary"] || p["application.name"] || ""))
  }

  function deviceLabel(row) {
    var n = nodeFor(row), p = props(n)
    if (!n) return row.name
    return String(n.nickname || p["node.nick"] || n.description || p["node.description"] || n.name || "")
  }

  function streamLabel(row) {
    var n = nodeFor(row), p = props(n)
    if (!n) return row.name
    return String(p["application.name"] || n.description || p["media.name"] || n.name || "")
  }

  function indexOfNode(rows, node) {
    if (!node) return 0
    for (var i = 0; i < rows.length; i++)
      if (rows[i].id === node.id) return i
    return 0
  }

  function level(node) {
    return node && node.audio ? Math.round(node.audio.volume * 100) : 0
  }

  function setLevel(node, value) {
    if (node && node.audio) node.audio.volume = Math.max(0, Math.min(100, value)) / 100
  }

  function setMuted(node, muted) {
    if (node && node.audio) node.audio.muted = muted
  }

  function setSink(index) {
    var row = sinkRows[index], node = nodeFor(row)
    if (!node) return
    Pipewire.preferredDefaultAudioSink = node
    if (hub) hub.run(["omarchy-audio-output-set-default", String(row.id), row.name])
  }

  function setSource(index) {
    var row = sourceRows[index], node = nodeFor(row)
    if (!node) return
    Pipewire.preferredDefaultAudioSource = node
    if (hub) hub.run(["omarchy-audio-input-set-default", String(row.id), row.name])
  }

  // Writes the interface sound settings and tells nc77.sfx to read them.
  function writeSfx(change) {
    if (change.enabled !== undefined) sfxEnabled = change.enabled
    if (change.volume !== undefined) sfxVolume = Math.round(change.volume)
    var settings = {}
    try {
      settings = JSON.parse(sfxFile.text() || "{}") || {}
    } catch (e) {
      settings = {}
    }
    settings.enabled = sfxEnabled
    if (sfxVolume >= 0) settings.volume = sfxVolume
    sfxPending = JSON.stringify(settings, null, 2) + "\n"
    if (!writer.running) flushSfx()
  }

  function flushSfx() {
    if (sfxPending === null) return
    writer.command = ["sh", "-c", "mkdir -p \"$(dirname \"$2\")\" && printf %s \"$1\" > \"$2.tmp\" && mv \"$2.tmp\" \"$2\"", "sh", sfxPending, sfxPath]
    sfxPending = null
    writer.running = true
  }

  onLiveSinksChanged: Qt.callLater(snapshot)
  onLiveSourcesChanged: Qt.callLater(snapshot)
  onLiveStreamsChanged: Qt.callLater(snapshot)
  Component.onCompleted: snapshot()

  PwObjectTracker { objects: tab.liveSinks }
  PwObjectTracker { objects: tab.liveSources }
  PwObjectTracker { objects: tab.liveStreams }

  FileView {
    id: sfxFile

    path: tab.sfxPath
    watchChanges: true
    printErrors: false
    onLoaded: {
      var read = {}
      try {
        read = JSON.parse(sfxFile.text() || "{}") || {}
      } catch (e) {
        read = {}
      }
      tab.sfxEnabled = read.enabled !== false
      tab.sfxVolume = typeof read.volume === "number" ? Math.max(0, Math.min(100, Math.round(read.volume))) : -1
    }
    onLoadFailed: {
      tab.sfxEnabled = true
      tab.sfxVolume = -1
    }
    onFileChanged: sfxFile.reload()
  }

  Process {
    id: writer

    onExited: {
      Commons.IpcRegistry.call("nc77.sfx", "reload", [])
      tab.flushSfx()
    }
  }

  rows: {
    var none = [t("sound.none", "None")]
    var out = [
      { band: t("sound.output", "Output") },
      {
        label: t("sound.output.device", "Device"), control: "selector",
        options: function() { return tab.sinkRows.length ? tab.sinkRows.map(tab.deviceLabel) : none },
        get: function() { return tab.indexOfNode(tab.sinkRows, tab.sink) },
        set: tab.setSink,
        enabled: function() { return tab.sinkRows.length > 0 }
      },
      {
        label: t("sound.output.volume", "Master Volume"), control: "slider",
        get: function() { return tab.level(tab.sink) },
        set: function(v) { tab.setLevel(tab.sink, v) },
        enabled: function() { return tab.hasSink }
      },
      {
        label: t("sound.output.mute", "Mute"), control: "toggle", reset: false,
        get: function() { return tab.hasSink && tab.sink.audio.muted },
        set: function(on) { tab.setMuted(tab.sink, on) },
        enabled: function() { return tab.hasSink }
      },
      { band: t("sound.input", "Input") },
      {
        label: t("sound.input.device", "Device"), control: "selector",
        options: function() { return tab.sourceRows.length ? tab.sourceRows.map(tab.deviceLabel) : none },
        get: function() { return tab.indexOfNode(tab.sourceRows, tab.source) },
        set: tab.setSource,
        enabled: function() { return tab.sourceRows.length > 0 }
      },
      {
        label: t("sound.input.volume", "Input Volume"), control: "slider",
        get: function() { return tab.level(tab.source) },
        set: function(v) { tab.setLevel(tab.source, v) },
        enabled: function() { return tab.hasSource }
      },
      {
        label: t("sound.input.mute", "Mute Input"), control: "toggle", reset: false,
        get: function() { return tab.hasSource && tab.source.audio.muted },
        set: function(on) { tab.setMuted(tab.source, on) },
        enabled: function() { return tab.hasSource }
      },
      { band: t("sound.apps", "Applications") }
    ]
    if (streamRows.length === 0)
      out.push({ label: t("sound.apps.none", "No application is playing sound"), control: "note" })
    streamRows.forEach(function(row) {
      out.push({
        label: function() { return tab.streamLabel(row) }, control: "slider",
        get: function() { return tab.level(tab.nodeFor(row)) },
        set: function(v) { tab.setLevel(tab.nodeFor(row), v) },
        enabled: function() { return !!tab.nodeFor(row) }
      })
    })
    out.push(
      { band: t("sound.interface", "Interface") },
      {
        label: t("sound.sfx", "Interface Sounds"), control: "toggle", reset: true,
        get: function() { return tab.sfxEnabled },
        set: function(on) { tab.writeSfx({ enabled: on }) }
      },
      {
        label: t("sound.sfx.volume", "Interface Volume"), control: "slider", reset: sfxDefault,
        get: function() { return tab.sfxVolume >= 0 ? tab.sfxVolume : tab.sfxDefault },
        set: function(v) { tab.writeSfx({ volume: v }) },
        enabled: function() { return tab.sfxEnabled }
      }
    )
    return out
  }

  side: [
    {
      label: t("sound.side.next", "Next Output"), key: "Z",
      run: function() { if (tab.hub) tab.hub.run(["omarchy-audio-output-switch"]) }
    },
    {
      label: t("sound.side.restart", "Restart Audio"), key: "X",
      run: function() {
        if (!tab.hub) return
        tab.hub.dismiss()
        tab.hub.run(["omarchy-launch-floating-terminal-with-presentation", "omarchy-restart-audio"])
      }
    }
  ]
}
