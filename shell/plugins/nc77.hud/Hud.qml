// The desktop HUD (T13, docs/SURFACES.md S17): the game's in-world HUD
// drawn over the wallpaper, under every window. A service plugin; each
// screen gets one HudWindow on the Bottom layer.
//
// This item holds what every screen's HUD shares: the settings, the effects
// level, the clock, the tickers' readings, the track playing and the
// requests for Hyprland's window list. Timers (ADR-004): the minute clock,
// the tickers' read every Tokens.motion.hud.tickerMs, which runs only while
// a screen shows the tickers and not on battery, and a one-shot that asks
// Hyprland for the window list again after a burst of its events. Nothing
// here starts a process.
//
// Settings: ~/.config/omarchy-2077/hud.json, written by the hub's INTERFACE
// tab: { "show": "empty" | "always" | "off", and per widget "minimap",
// "tracker", "tickers", "marquee", "identity", "ornaments" (booleans) }.
// "empty", the default, shows the HUD only on a workspace with no tiled
// window; a fullscreen window always hides it.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import qs.Commons as Commons
import "kit"
import "Model.js" as Model

Item {
  id: root

  // Injected by omarchy-shell.
  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null

  readonly property string home: Quickshell.env("HOME")
  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || root.home + "/.config"

  // ---- settings ----

  property var hudConfig: ({})
  readonly property var shows: ["empty", "always", "off"]
  readonly property string showMode: root.shows.indexOf(String(root.hudConfig.show)) >= 0 ? String(root.hudConfig.show) : root.shows[0]
  readonly property var widgetDefaults: ({ minimap: true, tracker: true, tickers: true, marquee: true, identity: true, ornaments: false })

  function widgetOn(key: string): bool {
    const v = root.hudConfig[key]
    return typeof v === "boolean" ? v : root.widgetDefaults[key] === true
  }

  FileView {
    path: root.configHome + "/omarchy-2077/hud.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try {
        root.hudConfig = JSON.parse(text() || "{}") || {}
      } catch (e) {
        root.hudConfig = {}
      }
    }
    onLoadFailed: root.hudConfig = {}
  }

  // ---- effects: ~/.config/omarchy-2077/fx.json, level off, subtle or full ----

  property string fxLevel: Tokens.fx.initial
  readonly property bool fx: root.fxLevel !== "off"

  FileView {
    path: root.configHome + "/omarchy-2077/fx.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try {
        root.fxLevel = String(JSON.parse(text() || "{}").level || Tokens.fx.initial)
      } catch (e) {
        root.fxLevel = Tokens.fx.initial
      }
    }
    onLoadFailed: root.fxLevel = Tokens.fx.initial
  }

  // ---- strings ----

  Commons.Translations {
    id: strings

    directory: Qt.resolvedUrl("i18n")
  }

  function t(key: string): string {
    return strings.t(key)
  }

  // ---- host ----

  property string hostName: ""

  FileView {
    path: "/proc/sys/kernel/hostname"
    printErrors: false
    onLoaded: root.hostName = text().trim()
  }

  // ---- clock: one timer, re-armed to the next minute (as the bar's) ----

  property date now: new Date()

  Timer {
    id: minute

    function arm() {
      const step = 60 * 1000
      minute.interval = step - Date.now() % step
      minute.restart()
    }

    onTriggered: {
      root.now = new Date()
      minute.arm()
    }
    Component.onCompleted: minute.arm()
  }

  readonly property string clockText: Qt.formatTime(root.now, Qt.locale().timeFormat(Locale.ShortFormat)).toUpperCase()

  // ---- tracker: the track playing, through the shell's own player choice
  // (omarchy.media), Mpris only when the proxy is missing; as the bar ----

  readonly property var media: root.shell && typeof root.shell.firstPartyServiceFor === "function" ? root.shell.firstPartyServiceFor("omarchy.media") : null
  readonly property var player: {
    if (root.media) return root.media.activePlayer || null
    const players = Mpris.players ? Mpris.players.values : []
    for (let i = 0; i < players.length; i++) {
      if (players[i] && players[i].isPlaying) return players[i]
    }
    return null
  }
  readonly property bool playing: !!(root.player && root.player.isPlaying)
  // { title, line } of the first source there is, or null.
  readonly property var trackerItem: {
    if (root.preview.tracker !== undefined) return root.preview.tracker
    if (!root.playing) return null
    const title = Model.oneLine(root.player.trackTitle)
    const artist = Model.oneLine(root.player.trackArtist)
    const app = Model.oneLine(root.player.identity)
    if (title === "" && artist === "") return null
    return { title: artist || app || root.t("tracker.playing"), line: title || artist }
  }

  // ---- tickers: /proc has no change signal, so it is read every few
  // seconds while a screen shows them, and never on battery ----

  readonly property bool onBattery: UPower.onBattery === true
  readonly property bool tickersShown: root.windows.some(w => w && w.tickersOn === true)
  readonly property bool tickersRunning: root.tickersShown && !root.onBattery

  property var cpuLast: null
  property real cpu: -1
  property real cpuBefore: -1
  property real mem: -1
  property real memBefore: -1
  property real netLastBytes: -1
  property double netLastAt: 0
  property real net: -1
  property int reads: 0

  FileView {
    id: procStat

    path: "/proc/stat"
    printErrors: false
    onLoaded: {
      const times = Model.cpuTimes(text())
      const pct = Model.cpuPercent(root.cpuLast, times)
      root.cpuLast = times
      if (pct >= 0) {
        root.cpuBefore = root.cpu < 0 ? pct : root.cpu
        root.cpu = pct
      }
      root.reads++
    }
  }

  FileView {
    id: procMem

    path: "/proc/meminfo"
    printErrors: false
    onLoaded: {
      const pct = Model.memPercent(text())
      if (pct >= 0) {
        root.memBefore = root.mem < 0 ? pct : root.mem
        root.mem = pct
      }
    }
  }

  FileView {
    id: procNet

    path: "/proc/net/dev"
    printErrors: false
    onLoaded: {
      const bytes = Model.netBytes(text())
      const at = Date.now()
      if (bytes >= 0 && root.netLastBytes >= 0 && at > root.netLastAt)
        root.net = Math.max(0, (bytes - root.netLastBytes) * 1000 / (at - root.netLastAt))
      root.netLastBytes = bytes
      root.netLastAt = at
    }
  }

  Timer {
    interval: Tokens.motion.hud.tickerMs
    running: root.tickersRunning
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      procStat.reload()
      procMem.reload()
      procNet.reload()
    }
  }

  // [{ name, value, delta, rising, arrow }] as the tickers show them.
  readonly property var tickers: {
    const out = []
    const cpu = root.cpu
    const mem = root.mem
    out.push({ name: root.t("ticker.cpu"), value: cpu < 0 ? "--" : String(Math.round(cpu)), delta: Model.deltaText(cpu, root.cpuBefore), rising: cpu >= root.cpuBefore, arrow: true })
    out.push({ name: root.t("ticker.mem"), value: mem < 0 ? "--" : String(Math.round(mem)), delta: Model.deltaText(mem, root.memBefore), rising: mem >= root.memBefore, arrow: true })
    out.push({ name: root.t("ticker.net"), value: root.net < 0 ? "--" : Model.rateText(root.net), delta: "", rising: true, arrow: false })
    return out
  }

  // ---- Hyprland's window list: geometry, floating and fullscreen are only
  // in lastIpcObject, which is read again after a burst of events ----

  readonly property var geometryEvents: ["openwindow", "closewindow", "movewindow", "movewindowv2", "changefloatingmode", "fullscreen", "workspace", "workspacev2", "focusedmon", "focusedmonv2", "activewindowv2", "moveworkspace", "moveworkspacev2", "monitoradded", "monitorremoved", "configreloaded", "pin", "minimized"]

  function refreshWindows() {
    settle.restart()
  }

  Timer {
    id: settle

    interval: Tokens.motion.hud.settleMs
    onTriggered: {
      Hyprland.refreshToplevels()
      Hyprland.refreshWorkspaces()
      Hyprland.refreshMonitors()
    }
  }

  Connections {
    target: Hyprland

    function onRawEvent(event) {
      const name = event ? String(event.name) : ""
      if (root.geometryEvents.indexOf(name) >= 0) root.refreshWindows()
    }
  }

  Component.onCompleted: root.refreshWindows()

  function focusWindow(address: string) {
    let a = String(address || "")
    if (a === "") return
    if (a.indexOf("0x") !== 0) a = "0x" + a
    Hyprland.dispatch("hl.dsp.focus({ window = \"address:" + a + "\" })")
  }

  // ---- tests: what each screen shows, and a stand-in tracker ----

  property var preview: ({})

  property var windows: []

  function enlist(w) {
    root.windows = root.windows.concat([w])
  }

  function delist(w) {
    root.windows = root.windows.filter(x => x !== w)
  }

  Commons.ShellIpc {
    target: "nc77.hud"

    // {"tracker": {"title": "...", "line": "..."}} or {"tracker": null}; {} clears.
    function preview(json: string): string {
      try {
        root.preview = JSON.parse(json || "{}") || {}
      } catch (e) {
        return "invalid json: " + e
      }
      return "ok"
    }

    function refresh(): string {
      root.refreshWindows()
      return "ok"
    }

    function state(): string {
      const screens = ({})
      for (let i = 0; i < root.windows.length; i++) {
        const w = root.windows[i]
        if (w && w.screen) screens[w.screen.name] = w.describe()
      }
      return JSON.stringify({
        plugin: root.manifest && root.manifest.id ? root.manifest.id : "nc77.hud",
        show: root.showMode, fx: root.fxLevel, onBattery: root.onBattery,
        tickersRunning: root.tickersRunning, reads: root.reads, tickers: root.tickers,
        tracker: root.trackerItem, host: root.hostName, screens: screens
      })
    }
  }

  Variants {
    model: Quickshell.screens

    delegate: Component {
      HudWindow {
        required property var modelData

        screen: modelData
        hud: root
      }
    }
  }
}
