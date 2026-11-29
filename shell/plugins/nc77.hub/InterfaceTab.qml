// INTERFACE: where the bar sits, how large text is, the desktop HUD's
// widgets, the pointer, and safe mode.
//
// Omarchy's own settings, through its own commands:
// - Bar position: `omarchy bar position` (omarchy-bar), read back from
//   shell.json's bar.position. Our bar draws at the top or the bottom, so
//   those are the choices.
// - Text size: omarchy-display-text-size (9 to 20 px; 12, the default, is
//   its `reset`), read back from shell.toml's [font] base-size.
// Ours, stored for the parts that read them later, each a small JSON file in
// ~/.config/omarchy-2077/ (the JsonFile pattern GRAPHICS uses for fx.json):
// - hud.json (T13, the desktop HUD): { "show": "empty" | "always" | "off",
//   "minimap", "tracker", "tickers", "marquee", "identity", "ornaments" }.
// - cursor.json (T18, the pointer): { "variant": "arrow" | "square" }.
// - safe-mode.json (T21, `omarchy-2077 safe on|off` and the doctor):
//   { "enabled" }. The side button only stores the wish; T21 acts on it.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Qt.labs.folderlistmodel
import "kit"

HubTab {
  id: tab

  readonly property string home: Quickshell.env("HOME")
  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"
  readonly property string ours: configHome + "/omarchy-2077"
  readonly property string tomlPath: configHome + "/omarchy/shell.toml"

  readonly property var positions: ["top", "bottom"]
  readonly property string position: {
    let user = userShell.content && userShell.content.bar ? userShell.content.bar.position : undefined
    let fallback = defaultShell.content && defaultShell.content.bar ? defaultShell.content.bar.position : undefined
    return String(user || fallback || positions[0])
  }

  // omarchy-display-text-size: MIN, MAX and the shell's default size.
  readonly property var sizes: [9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20]
  readonly property int defaultSize: 12
  property int textSize: defaultSize

  readonly property var widgets: [
    { key: "minimap", label: t("interface.hud.minimap", "Minimap"), on: true },
    { key: "tracker", label: t("interface.hud.tracker", "Tracker"), on: true },
    { key: "tickers", label: t("interface.hud.tickers", "System Tickers"), on: true },
    { key: "marquee", label: t("interface.hud.marquee", "Window Title Marquee"), on: true },
    { key: "identity", label: t("interface.hud.identity", "Host Mark"), on: true },
    { key: "ornaments", label: t("interface.hud.ornaments", "Window Ornaments"), on: false }
  ]
  readonly property var shows: ["empty", "always", "off"]
  readonly property string hudShow: shows.indexOf(String(hud.content.show)) >= 0 ? String(hud.content.show) : shows[0]
  readonly property var variants: ["arrow", "square"]
  readonly property string cursorVariant: variants.indexOf(String(cursor.content.variant)) >= 0 ? String(cursor.content.variant) : variants[0]
  readonly property bool safeMode: safe.content.enabled === true

  function widgetOn(w) {
    return typeof hud.content[w.key] === "boolean" ? hud.content[w.key] : w.on
  }

  function setWidget(w, on) {
    let change = {}
    change[w.key] = on
    hud.update(change)
  }

  // The base-size under [font] in shell.toml, or the default.
  function readSize(text) {
    let inFont = false, size = defaultSize
    String(text || "").split("\n").forEach(function(line) {
      let head = line.match(/^\s*\[([^\]]*)\]/)
      if (head) {
        inFont = head[1].trim() === "font"
        return
      }
      let m = inFont ? line.match(/^\s*base-size\s*=\s*(\d+)/) : null
      if (m) size = Number(m[1])
    })
    textSize = size
  }

  function setSize(index) {
    if (index < 0 || index >= sizes.length) return
    textSize = sizes[index]
    settle(["omarchy-display-text-size", sizes[index] === defaultSize ? "reset" : String(sizes[index])])
  }

  function setPosition(index) {
    if (index < 0 || index >= positions.length) return
    settle(["omarchy-bar", "position", positions[index]])
  }

  // Commands asked for while one runs, run in turn.
  property var queued: []

  // A command that changes shell.json or shell.toml: the shell reloads its
  // plugins, so the hub opens itself again afterwards (Hub.runAndReturn).
  function settle(argv) {
    if (hub) hub.runAndReturn(argv)
    else run(argv)
  }

  function run(argv) {
    queued = queued.concat([argv])
    pump()
  }

  function pump() {
    if (toolRun.running || queued.length === 0) return
    toolRun.command = queued[0]
    queued = queued.slice(1)
    toolRun.running = true
  }

  // Omarchy's commands; afterwards what they changed is read again.
  Process {
    id: toolRun

    onExited: {
      userShell.reload()
      toml.reload()
    }
    // The next command goes now. Not from onExited: the process still
    // reports running while it signals its exit.
    onRunningChanged: if (!running) tab.pump()
  }

  JsonFile {
    id: userShell

    path: tab.configHome + "/omarchy/shell.json"
  }

  FileView {
    id: defaultShell

    property var content: ({})

    path: Quickshell.env("OMARCHY_PATH") + "/config/omarchy/shell.json"
    printErrors: false
    onLoaded: {
      try {
        defaultShell.content = JSON.parse(defaultShell.text() || "{}") || {}
      } catch (e) {
        defaultShell.content = {}
      }
    }
  }

  // shell.toml may not exist (no size set); its folder is watched so the
  // file is read when it appears or goes.
  FileView {
    id: toml

    path: tab.tomlPath
    watchChanges: true
    printErrors: false
    onLoaded: tab.readSize(toml.text())
    onLoadFailed: tab.textSize = tab.defaultSize
    onFileChanged: toml.reload()
  }

  FolderListModel {
    folder: "file://" + tab.tomlPath.replace(/\/[^\/]*$/, "")
    nameFilters: [tab.tomlPath.replace(/^.*\//, "")]
    showDirs: false
    onCountChanged: toml.reload()
  }

  JsonFile {
    id: hud

    path: tab.ours + "/hud.json"
  }

  JsonFile {
    id: cursor

    path: tab.ours + "/cursor.json"
  }

  JsonFile {
    id: safe

    path: tab.ours + "/safe-mode.json"
  }

  info: ({ position: position, textSize: textSize, hud: hud.content, cursor: cursorVariant, safeMode: safeMode })

  // As the reference's Interface tab: the general rows first, with no band,
  // then the HUD under its own.
  rows: {
    let out = [
      {
        label: t("interface.bar.position", "Bar Position"), control: "selector", reset: 0,
        options: positions.map(function(p) { return tab.t("interface.bar." + p, p.charAt(0).toUpperCase() + p.slice(1)) }),
        get: function() { return Math.max(0, tab.positions.indexOf(tab.position)) },
        set: tab.setPosition
      },
      {
        label: t("interface.text.size", "Text Size"), control: "selector", reset: sizes.indexOf(defaultSize),
        options: sizes.map(function(s) { return s === tab.defaultSize ? tab.t("interface.text.default", "%1 (Default)").replace("%1", s) : String(s) }),
        get: function() { return Math.max(0, tab.sizes.indexOf(tab.textSize)) },
        set: tab.setSize
      },
      {
        label: t("interface.cursor.variant", "Cursor Style"), control: "selector", reset: 0,
        options: [t("interface.cursor.arrow", "Arrow"), t("interface.cursor.square", "Square Frame")],
        get: function() { return tab.variants.indexOf(tab.cursorVariant) },
        set: function(index) { cursor.update({ variant: tab.variants[index] }) }
      },
      { band: t("interface.hud", "HUD Widgets") },
      {
        label: t("interface.hud.show", "Show HUD"), control: "selector", reset: 0,
        options: [t("interface.hud.empty", "Empty Workspaces"), t("interface.hud.always", "Always"), t("interface.hud.off", "Off")],
        get: function() { return tab.shows.indexOf(tab.hudShow) },
        set: function(index) { hud.update({ show: tab.shows[index] }) }
      }
    ]
    widgets.forEach(function(w) {
      out.push({
        label: w.label, control: "toggle", reset: w.on,
        get: function() { return tab.widgetOn(w) },
        set: function(on) { tab.setWidget(w, on) },
        enabled: function() { return tab.hudShow !== "off" }
      })
    })
    return out
  }

  side: [
    {
      label: safeMode ? t("interface.side.safeOff", "Leave Safe Mode") : t("interface.side.safeOn", "Safe Mode"), key: "Z",
      run: function() { safe.update({ enabled: !tab.safeMode }) }
    }
  ]
}
