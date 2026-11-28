// The Omarchy 2077 bar (docs/SURFACES.md S03, S07): the hub's top strip as
// the desktop's bar. A full-bar plugin (kind "bar"): the shell loads it in
// place of omarchy.bar while shell.json's bar.id names it, and falls back to
// omarchy.bar by itself if it cannot load.
//
// This item holds what every screen's bar shares: the services (ADR-004: one
// minute clock and one gated memory read are the only timers; everything else
// follows a signal), the effects level, the strings and the click routing
// (ADR-007). BarWindow.qml draws one bar per screen.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.Commons as Commons
import "kit"
import "Model.js" as Model

Item {
  id: root

  // Injected by omarchy-shell (docs/omarchy-shell.md, shell.qml configureBar).
  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null
  property var barConfig: ({})
  property var barWidgetRegistry: null
  property var pluginRegistry: null

  readonly property string home: Quickshell.env("HOME")
  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || root.home + "/.config"

  // ---- what the host reads from the active bar (PluginBarStateApi) ----

  property bool barHidden: false
  // top or bottom; a left or right bar is drawn at the top (T05: those may
  // fall back), and says so once in the log.
  readonly property string configuredPosition: root.barConfig && typeof root.barConfig.position === "string" ? root.barConfig.position : "top"
  readonly property string position: root.configuredPosition === "bottom" ? "bottom" : "top"
  readonly property bool vertical: false
  readonly property string fontFamily: Tokens.font.family.ui
  // The band and the rule under it: what windows keep clear of.
  readonly property int barSize: Math.ceil(Nc.px(Tokens.shape.hubBar.h) + root.ruleRoom)
  readonly property real ruleRoom: Nc.line(Tokens.shape.barRule.thickness) * 3 + Nc.px(Tokens.shape.barRule.sagitta)
  // Each screen's thickness, by name: more where a camera cutout needs it.
  readonly property var screenBarSizes: {
    const sizes = ({})
    const screens = Quickshell.screens
    for (let i = 0; i < screens.length; i++) sizes[screens[i].name] = root.thicknessFor(screens[i])
    return sizes
  }

  function barSizeFor(screenName) {
    const size = Number(root.screenBarSizes[String(screenName || "")]) || 0
    return size > 0 ? size : root.barSize
  }

  // The rows a camera cutout covers at the top of this screen (0 for none).
  function cutoutFor(screen) {
    if (!screen || root.position !== "top") return 0
    const monitor = Hyprland.monitorFor(screen)
    const mode = monitor ? { width: monitor.width, height: monitor.height, transform: monitor.lastIpcObject ? monitor.lastIpcObject.transform : 0 } : null
    return Model.cutoutFloor(root.cutouts, screen.name, screen.width, mode)
  }

  function thicknessFor(screen) {
    return root.barSize + root.cutoutFor(screen)
  }

  // opaque, glassy or none, as `omarchy bar background` sets it.
  readonly property string background: {
    const config = root.barConfig || {}
    return config.background || (config.transparent === true ? "none" : "opaque")
  }

  function cycleBackground() {
    Quickshell.execDetached(["omarchy-bar", "background", "cycle"])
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

  // ---- camera cutouts (docs/omarchy-shell.md: the platform describes them) ----

  property var cutouts: []

  FileView {
    path: "/usr/share/omarchy-platform/display-cutouts.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.cutouts = Model.parseCutouts(text())
    onLoadFailed: root.cutouts = []
  }

  // ---- strings ----

  Commons.Translations {
    id: strings

    directory: Qt.resolvedUrl("i18n")
  }

  function t(key) {
    return strings.t(key)
  }

  // ---- clock: one timer, re-armed to the next minute from epoch time
  // (upstream panels/clock/WallClock.qml: SystemClock floods the log in the
  // repeated DST hour) ----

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

  // ---- memory: no event source; one read of /proc/meminfo every few
  // seconds, only while a bar is on screen (ADR-004) ----

  property var memory: null

  FileView {
    id: meminfo

    path: "/proc/meminfo"
    printErrors: false
    onLoaded: root.memory = Model.memory(text())
  }

  Timer {
    interval: Tokens.motion.bar.memoryPollMs
    running: !root.barHidden && Quickshell.screens.length > 0
    repeat: true
    onTriggered: meminfo.reload()
  }

  // ---- audio (Pipewire signals) ----

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property bool hasSink: !!(root.sink && root.sink.audio)
  readonly property int volume: root.hasSink ? Math.round(root.sink.audio.volume * 100) : 0
  readonly property bool muted: root.hasSink ? root.sink.audio.muted : false

  PwObjectTracker {
    objects: root.sink ? [root.sink] : []
  }

  function setVolume(by) {
    if (!root.hasSink) return
    root.sink.audio.volume = Math.max(0, Math.min(1, root.sink.audio.volume + by))
  }

  function toggleMute() {
    if (root.hasSink) root.sink.audio.muted = !root.sink.audio.muted
  }

  // ---- network (NetworkManager signals) ----

  readonly property var devices: Networking.devices ? Networking.devices.values : []
  // "wired", "wifi" or "" while nothing is connected.
  readonly property string network: {
    let wifi = false
    for (let i = 0; i < root.devices.length; i++) {
      const d = root.devices[i]
      if (!d || !d.connected) continue
      if (d.type === DeviceType.Wired) return "wired"
      if (d.type === DeviceType.Wifi) wifi = true
    }
    return wifi ? "wifi" : ""
  }

  function toggleWifi() {
    Networking.wifiEnabled = !Networking.wifiEnabled
  }

  // ---- battery (UPower signals) ----

  // Scenes and the owner can show a battery the machine does not have:
  // omarchy-shell nc77.bar preview '{"battery":0.72,"charging":false}'.
  property var preview: ({})
  readonly property var device: UPower.displayDevice
  readonly property bool hasBattery: root.preview.battery !== undefined ? root.preview.battery !== null : !!(root.device && root.device.isPresent && root.device.isLaptopBattery)
  readonly property int battery: root.preview.battery !== undefined && root.preview.battery !== null ? Math.round(root.preview.battery * 100) : (root.hasBattery ? Math.round(root.device.percentage * 100) : 0)
  readonly property bool charging: root.preview.charging !== undefined ? root.preview.charging === true : !!(root.device && root.device.state === UPowerDeviceState.Charging)

  // ---- media: the shell's own player choice (omarchy.media), Mpris only
  // when the proxy is missing (ADR-004) ----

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
  readonly property string track: {
    if (!root.player) return ""
    const title = String(root.player.trackTitle || "")
    const artist = String(root.player.trackArtist || "")
    return artist !== "" && title !== "" ? artist + " - " + title : title || artist
  }

  function playPause() {
    if (root.media) root.media.runAction("play-pause", false, "")
    else if (root.player && root.player.canTogglePlaying) root.player.togglePlaying()
  }

  // ---- update waiting (no timer: at start, when the network comes up, and
  // when Omarchy asks over its own IPC target) ----

  property bool updateAvailable: false
  readonly property bool online: Networking.connectivity === NetworkConnectivity.Full
  onOnlineChanged: if (root.online) root.checkUpdate()
  Component.onCompleted: {
    root.checkUpdate()
    if (root.configuredPosition !== root.position)
      console.info("nc77.bar: position " + root.configuredPosition + " is drawn at the top")
  }

  function checkUpdate() {
    if (!updateCheck.running) updateCheck.running = true
  }

  Process {
    id: updateCheck

    command: ["omarchy-update-available"]
    onExited: function(code) { root.updateAvailable = code === 0 }
  }

  function runUpdate() {
    Quickshell.execDetached(["omarchy-launch-floating-terminal-with-presentation", "omarchy-update"])
  }

  // ---- click routing (ADR-007): the hub's tab, else the stock route ----

  // What the last click asked for, for scenes: "hub:<tab>" or "stock:<tab>".
  property string lastRoute: ""
  // Stock fallbacks while nc77.hub is not installed: the Omarchy menu's own
  // routes (default/omarchy/omarchy-menu.jsonc).
  readonly property var stockRoutes: ({ network: "network", sound: "setup", power: "power-menu", time: "root", display: "setup" })

  // The settings hub's tabs (nc77.hub Tabs.js ids). The clock has no tab
  // there: it keeps its stock route.
  readonly property var hubTabs: ["sound", "network", "display", "graphics", "power", "interface", "keybindings", "journal"]

  function openHub(tab) {
    const opened = root.hubTabs.indexOf(tab) >= 0 && !!(root.shell && typeof root.shell.toggle === "function" && root.shell.toggle("nc77.hub", JSON.stringify({ tab: tab })))
    if (opened) {
      root.lastRoute = "hub:" + tab
      return
    }
    root.lastRoute = "stock:" + tab
    Quickshell.execDetached(["omarchy-menu", "toggle", root.stockRoutes[tab] || "root"])
  }

  // The stock panels' keybindings (Super+Ctrl+A, N, P...) summon them through
  // the active bar; this bar has none of its own, so they open the hub.
  readonly property var hubTabFor: ({
    "omarchy.audio": "sound", "omarchy.network": "network", "omarchy.bluetooth": "network",
    "omarchy.power": "power", "omarchy.monitor": "display"
  })

  function summonBarWidget(pluginId) {
    const tab = root.hubTabFor[String(pluginId || "")]
    if (!tab || !root.shell) return false
    return root.shell.summon("nc77.hub", JSON.stringify({ tab: tab })) === true
  }

  function hideBarWidget(pluginId) {
    if (!root.hubTabFor[String(pluginId || "")] || !root.shell) return false
    return root.shell.hide("nc77.hub") === true
  }

  function isBarWidgetOpen(pluginId) {
    if (!root.hubTabFor[String(pluginId || "")] || !root.shell) return false
    return root.shell.isPluginOpen("nc77.hub") === true
  }

  // ---- workspaces ----

  function focusWorkspace(id) {
    if (id > 0) Hyprland.dispatch("hl.dsp.focus({ workspace = \"" + id + "\" })")
  }

  // Quickshell credits a switch to the focused monitor and learns windows
  // moving between workspaces only from Hyprland: ask again on the events
  // that change them (upstream bar/widgets/Workspaces.qml).
  Connections {
    target: Hyprland

    function onRawEvent(event) {
      const name = event ? String(event.name) : ""
      if (name === "workspacev2" || name === "moveworkspacev2" || name === "changeworkspaceid") {
        Hyprland.refreshMonitors()
        Hyprland.refreshWorkspaces()
      } else if (name === "openwindow" || name === "closewindow" || name === "movewindowv2" || name === "activewindowv2") {
        Hyprland.refreshToplevels()
        Hyprland.refreshWorkspaces()
      }
    }
  }

  // Each screen's bar, for the state() IPC call, which asks them what they
  // show at the moment it is called.
  property var windows: []

  function enlist(window) {
    root.windows = root.windows.concat([window])
  }

  function delist(window) {
    root.windows = root.windows.filter(w => w !== window)
  }

  function reports() {
    const out = ({})
    for (let i = 0; i < root.windows.length; i++) {
      const w = root.windows[i]
      if (w && w.screen) out[w.screen.name] = w.describe()
    }
    return out
  }

  Commons.ShellIpc {
    target: "nc77.bar"

    function preview(json: string): string {
      try {
        root.preview = JSON.parse(json || "{}") || {}
      } catch (e) {
        return "invalid json: " + e
      }
      return "ok"
    }

    // What every bar shows, as JSON: for scenes and debugging.
    function state(): string {
      return JSON.stringify({
        position: root.position, fx: root.fxLevel, background: root.background, barSizes: root.screenBarSizes,
        network: root.network, volume: root.volume, muted: root.muted, battery: root.hasBattery ? root.battery : null,
        memory: Model.memoryText(root.memory), playing: root.playing, track: root.track,
        lastRoute: root.lastRoute, bars: root.reports()
      })
    }
  }

  Variants {
    model: Quickshell.screens

    delegate: Component {
      BarWindow {
        required property var modelData

        screen: modelData
        bar: root
      }
    }
  }
}
