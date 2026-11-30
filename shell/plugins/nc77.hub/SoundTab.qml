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
import "kit"

HubTab {
  id: tab

  readonly property var nodes: Pipewire.nodes ? Pipewire.nodes.values : []
  // The shell's default output and input. Its tracker can miss PipeWire's
  // default and stay empty although PipeWire has one (#85): the tab would
  // show a dead Volume 0. Then the node PipeWire's "default" metadata names
  // stands in, until the tracker reports one.
  readonly property var sink: Pipewire.defaultAudioSink || nodeNamed(pwDefaults.sink, true)
  readonly property var source: Pipewire.defaultAudioSource || nodeNamed(pwDefaults.source, false)
  // default.audio.sink / .source as PipeWire's metadata has them, read only
  // while the tracker has none.
  property var pwDefaults: ({ sink: "", source: "" })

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
  readonly property bool sfxEnabled: sfx.content.enabled !== false
  // 0..100; -1 while the file does not set it.
  readonly property int sfxVolume: typeof sfx.content.volume === "number" ? Math.max(0, Math.min(100, Math.round(sfx.content.volume))) : -1
  readonly property int sfxDefault: Math.round(Tokens.sound.defaultVolume * 100)

  function nodeNamed(name, sinkSide) {
    if (!name) return null
    for (let i = 0; i < nodes.length; i++) {
      let n = nodes[i]
      if (n && n.audio && !n.isStream && n.isSink === sinkSide && String(n.name || "") === name) return n
    }
    return null
  }

  function readDefaults() {
    if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSource) return
    if (!defaultsReader.running) defaultsReader.running = true
  }

  function parseDefaults(text) {
    let next = { sink: "", source: "" }
    String(text).split("\n").forEach(function(line) {
      let m = /key:'default\.audio\.(sink|source)' value:'([^']*)'/.exec(line)
      if (!m) return
      try {
        next[m[1]] = String((JSON.parse(m[2]) || {}).name || "")
      } catch (e) {}
    })
    if (next.sink !== pwDefaults.sink || next.source !== pwDefaults.source) pwDefaults = next
  }

  function pick(test) {
    let out = []
    for (let i = 0; i < nodes.length; i++) {
      let n = nodes[i]
      if (n && n.audio && test(n)) out.push(n)
    }
    return out
  }

  function rowsOf(list) {
    let out = []
    for (let i = 0; i < list.length; i++)
      if (list[i] && list[i].id !== undefined) out.push({ id: list[i].id, name: String(list[i].name || "") })
    return out
  }

  // Assigns only what changed: a new list rebuilds the rows of the column.
  function snapshot() {
    const same = function(a, b) { return JSON.stringify(a) === JSON.stringify(b) }
    const sinks = rowsOf(liveSinks), sources = rowsOf(liveSources), streams = rowsOf(liveStreams)
    if (!same(sinks, sinkRows)) sinkRows = sinks
    if (!same(sources, sourceRows)) sourceRows = sources
    if (!same(streams, streamRows)) streamRows = streams
  }

  function nodeFor(row) {
    if (!row) return null
    for (let i = 0; i < nodes.length; i++) {
      let n = nodes[i]
      if (n && n.id === row.id && String(n.name || "") === row.name) return n
    }
    return null
  }

  function props(node) {
    return node && node.ready && node.properties ? node.properties : {}
  }

  function isShell(node) {
    const p = props(node)
    return /quickshell/i.test(String(node.name || "") + " " + String(p["application.process.binary"] || p["application.name"] || ""))
  }

  function deviceLabel(row) {
    let n = nodeFor(row), p = props(n)
    if (!n) return row.name
    return String(n.nickname || p["node.nick"] || n.description || p["node.description"] || n.name || "")
  }

  function streamLabel(row) {
    let n = nodeFor(row), p = props(n)
    if (!n) return row.name
    return String(p["application.name"] || n.description || p["media.name"] || n.name || "")
  }

  function indexOfNode(rows, node) {
    if (!node) return 0
    for (let i = 0; i < rows.length; i++)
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
    let row = sinkRows[index], node = nodeFor(row)
    if (!node) return
    Pipewire.preferredDefaultAudioSink = node
    if (hub) hub.run(["omarchy-audio-output-set-default", String(row.id), row.name])
  }

  function setSource(index) {
    let row = sourceRows[index], node = nodeFor(row)
    if (!node) return
    Pipewire.preferredDefaultAudioSource = node
    if (hub) hub.run(["omarchy-audio-input-set-default", String(row.id), row.name])
  }

  onLiveSinksChanged: Qt.callLater(snapshot)
  onLiveSourcesChanged: Qt.callLater(snapshot)
  onLiveStreamsChanged: Qt.callLater(snapshot)
  Component.onCompleted: {
    snapshot()
    readDefaults()
  }

  // Read again when the tracker or the node list changes while it has none.
  onNodesChanged: readDefaults()
  Connections {
    target: Pipewire

    function onDefaultAudioSinkChanged() { tab.readDefaults() }
    function onDefaultAudioSourceChanged() { tab.readDefaults() }
  }

  Process {
    id: defaultsReader

    command: ["pw-metadata", "0"]
    stdout: StdioCollector {
      id: defaultsOut

      onStreamFinished: tab.parseDefaults(defaultsOut.text)
    }
  }

  PwObjectTracker { objects: tab.liveSinks }
  PwObjectTracker { objects: tab.liveSources }
  PwObjectTracker { objects: tab.liveStreams }
  PwObjectTracker { objects: [tab.sink, tab.source].filter(function(n) { return !!n }) }

  // nc77.sfx watches the same file; the reload makes it read a file that did
  // not exist when it started.
  JsonFile {
    id: sfx

    path: tab.sfxPath
    onWritten: Commons.IpcRegistry.call("nc77.sfx", "reload", [])
  }

  info: ({
    sink: sink ? String(sink.name) : null, sinkBound: !!(sink && sink.ready),
    source: source ? String(source.name) : null, nodes: nodes.length,
    // "shell" when the shell's tracker gives it, "metadata" when PipeWire's
    // metadata stands in for a tracker that has none.
    sinkFrom: Pipewire.defaultAudioSink ? "shell" : sink ? "metadata" : null,
    sourceFrom: Pipewire.defaultAudioSource ? "shell" : source ? "metadata" : null,
    sinks: sinkRows.length, sources: sourceRows.length,
    streams: streamRows.map(function(row) {
      const n = tab.nodeFor(row)
      return { name: row.name, ready: !!(n && n.ready), volume: n && n.audio ? n.audio.volume : null, muted: n && n.audio ? n.audio.muted : null }
    })
  })

  rows: {
    let none = [t("sound.none", "None")]
    let out = [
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
        set: function(on) { sfx.update({ enabled: on }) }
      },
      {
        label: t("sound.sfx.volume", "Interface Volume"), control: "slider", reset: tab.sfxDefault,
        get: function() { return tab.sfxVolume >= 0 ? tab.sfxVolume : tab.sfxDefault },
        set: function(v) { sfx.update({ volume: Math.round(v) }) },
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
        // Run first: hiding the hub unloads it.
        tab.hub.run(["omarchy-launch-floating-terminal-with-presentation", "omarchy-restart-audio"])
        tab.hub.dismiss()
      }
    }
  ]
}
