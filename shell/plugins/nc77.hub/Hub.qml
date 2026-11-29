// The settings hub (docs/SURFACES.md S06): the game's full-screen Settings
// screen as the desktop's control centre. The frame is the gallery's Settings
// page made real: tab strip with its [1] and [3] keys, the scrolling column
// of the current tab, side buttons, DEFAULTS, the hint bar and the ornaments,
// on the curved screen of Tokens.shape.lens.menu. Tabs are listed in Tabs.js
// and loaded one at a time; each is data (HubTab.qml).
//
// omarchy-shell shell summon nc77.hub '{"tab":"sound"}'
//
// Keys: 1 and 3 (or Left/Right on the strip) change the tab; Up/Down move the
// cursor through the rows, Left/Right change the value, Enter/Space flip or
// step it, Home/End take a slider to its ends; F1 restores the tab's
// defaults; the side buttons' keys run them; Esc closes, and the window that
// had focus gets it back.
pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.Commons as Commons
import qs.Ui
import "kit"
import "Tabs.js" as Tabs

Item {
  id: root

  // Injected by omarchy-shell.
  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null

  property bool opened: false
  property int current: 0
  // Keyboard cursor: -1 is the tab strip, 0 and up the rows that take input.
  // It is drawn only once a key has been pressed, so the screen opens clean.
  property int cursor: -1
  property bool cursorShown: false
  readonly property string fxLevel: Tokens.fx.levels.indexOf(String(fxFile.content.level)) >= 0 ? String(fxFile.content.level) : Tokens.fx.initial
  readonly property bool fx: fxLevel !== "off"

  readonly property var tabs: Tabs.list
  readonly property HubTab page: loader.item as HubTab
  readonly property var pageRows: page ? page.rows : []
  readonly property var pageSide: page ? page.side : []
  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"

  function t(key, english) {
    return strings.t(key, english)
  }

  function indexOf(id) {
    for (let i = 0; i < tabs.length; i++)
      if (tabs[i].id === id) return i
    return -1
  }

  function open(payloadJson) {
    let payload = {}
    try {
      payload = JSON.parse(payloadJson || "{}") || {}
    } catch (e) {
      payload = {}
    }
    let at = indexOf(String(payload.tab || ""))
    root.cursor = -1
    root.cursorShown = false
    root.select(at >= 0 ? at : (root.opened ? root.current : 0))
    if (!root.opened) root.sfx("open")
    root.opened = true
    Qt.callLater(function() { keys.forceActiveFocus() })
  }

  function close() {
    root.opened = false
  }

  // Hiding the hub unloads it, so the shell is asked once the key or click
  // that closed it is done with the hub.
  function dismiss() {
    root.sfx("close")
    root.opened = false
    let shell = root.shell, id = (root.manifest && root.manifest.id) || "nc77.hub"
    Qt.callLater(function() {
      if (shell && typeof shell.hide === "function") shell.hide(id)
    })
  }

  function select(index) {
    if (index < 0 || index >= tabs.length) return
    if (index !== current) {
      current = index
      cursor = -1
      sfx("tab")
    }
    if (loader.status === Loader.Null || loader.tabId !== tabs[index].id) {
      loader.tabId = tabs[index].id
      loader.setSource(Qt.resolvedUrl(tabs[index].file), { hub: root })
    }
    keys.forceActiveFocus()
  }

  function step(by) {
    select((current + by + tabs.length) % tabs.length)
  }

  // The keys go to the frame, or to the text of a field row under the
  // cursor (KEY BINDINGS' filter), once the row exists.
  function settleFocus() {
    Qt.callLater(function() {
      if (!root.opened) return
      let row = column.currentRow
      if (!(root.cursorShown && row && row.takeKeys())) keys.forceActiveFocus()
    })
  }

  // Up/Down: through the strip (-1) and the rows that take input.
  function move(by) {
    let last = column.stops.length - 1
    let next = Math.max(-1, Math.min(last, cursor + by))
    if (next !== cursor) {
      cursor = next
      sfx("hover")
    }
  }

  // Every row of the tab that has a `reset` value gets it (DEFAULTS, F1).
  function restoreDefaults() {
    let rows = pageRows
    for (let i = 0; i < rows.length; i++) {
      let r = rows[i]
      if (r.reset === undefined || typeof r.set !== "function") continue
      if (typeof r.enabled === "function" && !r.enabled()) continue
      r.set(r.reset)
    }
    sfx("confirm")
  }

  function runSide(index) {
    let side = pageSide
    if (index < 0 || index >= side.length || typeof side[index].run !== "function") return
    sfx("select")
    side[index].run()
  }

  // Runs a command detached from the shell.
  function run(argv) {
    Quickshell.execDetached(argv)
  }

  // Runs a command that changes the shell's own settings (shell.json,
  // shell.toml). The shell reloads its plugins when those change, which
  // unloads the hub; once the command is done the hub is opened again on the
  // tab that ran it, if it went.
  function runAndReturn(argv) {
    let tab = tabs[current] ? tabs[current].id : ""
    Quickshell.execDetached(["bash", "-c", "t=$1; shift; \"$@\"; sleep 1\n"
      + "omarchy-shell nc77.hub state 2>/dev/null | grep -q '\"opened\":true' || omarchy-shell shell summon nc77.hub \"{\\\"tab\\\":\\\"$t\\\"}\"",
      "nc77-hub", tab].concat(argv))
  }

  // Interface sounds, through the nc77.sfx service when it runs.
  function sfx(event) {
    Commons.IpcRegistry.call("nc77.sfx", "play", [event])
  }

  // What the current tab shows, for scripts and scene checks.
  function describe() {
    let rows = pageRows, out = []
    for (let i = 0; i < rows.length; i++) {
      let r = rows[i]
      if (typeof r.shown === "function" && r.shown() !== true) continue
      if (r.band !== undefined) {
        out.push({ band: String(r.band) })
        continue
      }
      let item = { label: typeof r.label === "function" ? String(r.label()) : String(r.label || ""), control: String(r.control || "note") }
      if (typeof r.get === "function") item.value = r.get()
      if (r.control === "stat") item.text = String(typeof r.text === "function" ? r.text() : r.text)
      if (r.control === "keys") {
        let chords = typeof r.keys === "function" ? r.keys() : (r.keys || [])
        item.text = chords.map(function(chord) {
          return chord.map(function(k) { return k.label ? String(k.label) : "MOUSE" }).join(" + ")
        }).join(" / ")
      }
      if (r.control === "selector") {
        let options = typeof r.options === "function" ? r.options() : (r.options || [])
        item.text = String(options[item.value] || "")
      }
      if (typeof r.enabled === "function") item.enabled = r.enabled()
      out.push(item)
    }
    return {
      opened: opened, tab: tabs[current].id, cursor: cursorShown ? cursor : null,
      fx: fxLevel, info: page ? page.info : null, rows: out, side: pageSide.map(function(s) { return String(s.label) })
    }
  }

  Commons.Translations {
    id: strings

    directory: Qt.resolvedUrl("i18n")
  }

  // The effects level the Graphics tab and `omarchy-2077 fx` write.
  JsonFile {
    id: fxFile

    path: root.configHome + "/omarchy-2077/fx.json"
  }

  Loader {
    id: loader

    // The id of the tab loaded, so asking for the same tab again keeps it.
    property string tabId: ""
  }

  Commons.ShellIpc {
    target: "nc77.hub"

    function state(): string {
      return JSON.stringify(root.describe())
    }
  }

  OverlayWindow {
    id: panel

    shown: root.opened
    WlrLayershell.namespace: "nc77-hub"

    // Everything under here reads its effects switch from this (Nc.fxOf).
    Item {
      id: keys

      readonly property bool fx: root.fx
      readonly property var settings: Tokens.shape.settings

      anchors.fill: parent
      focus: true

      // Keys a focused control leaves alone arrive here.
      Keys.onPressed: function(event) {
        let k = event.key
        let shown = root.cursorShown
        root.cursorShown = true
        if (k === Qt.Key_Escape) root.dismiss()
        else if (k === Qt.Key_1) root.step(-1)
        else if (k === Qt.Key_3) root.step(1)
        else if (k === Qt.Key_F1) root.restoreDefaults()
        else if (k === Qt.Key_Z) root.runSide(0)
        else if (k === Qt.Key_X) root.runSide(1)
        else if (k === Qt.Key_Up || k === Qt.Key_Backtab) { if (shown) root.move(-1) }
        else if (k === Qt.Key_Down || k === Qt.Key_Tab) root.move(1)
        else if (k === Qt.Key_Left || k === Qt.Key_Right) {
          let by = k === Qt.Key_Left ? -1 : 1
          if (root.cursor < 0) root.step(by)
          else if (column.adjust(by)) root.sfx("slider-tick")
        } else if (k === Qt.Key_Home || k === Qt.Key_End) column.extreme(k === Qt.Key_End)
        else if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space) {
          if (root.cursor >= 0 && column.activate()) root.sfx("select")
        } else {
          root.cursorShown = shown
          return
        }
        root.settleFocus()
        event.accepted = true
      }

      // The ground: a red wash from the top, then on down to bgDeep.
      NcCutRect {
        id: wash

        width: parent.width
        height: Nc.px(Tokens.shape.washEnd)
        chamfer: 0
        outlineWidth: 0
        fill: Tokens.color.bgRedTop
        fillEnd: Tokens.color.bg
        fillVertical: true
      }

      NcCutRect {
        anchors.top: wash.bottom
        width: parent.width
        height: parent.height - wash.height
        chamfer: 0
        outlineWidth: 0
        fill: Tokens.color.bg
        fillEnd: Tokens.color.bgDeep
        fillVertical: true
      }

      // Edge columns, the boxed mark at the bottom left, the code at the foot.
      NcEdges {
        anchors.fill: parent
        seed: "settings"
        lens: Tokens.shape.lens.menu
      }

      // A click on empty ground takes the focus back from a control.
      TapHandler {
        onTapped: keys.forceActiveFocus()
      }

      NcRule {
        x: Nc.px(keys.settings.ruleX)
        y: Nc.px(keys.settings.ruleY)
        width: Nc.px(keys.settings.ruleW)
        lens: Tokens.shape.lens.menu
        color: Tokens.color.redDark
      }

      NcTilt {
        x: Nc.px(keys.settings.microTopX)
        y: Nc.px(keys.settings.microTopY)
        lens: Tokens.shape.lens.menu

        NcMicro {
          seed: "settings"
          lines: 4
          bars: 12
        }
      }

      NcTabStrip {
        id: strip

        lens: Tokens.shape.lens.menu
        x: Math.round((parent.width - width) / 2)
        y: Nc.px(keys.settings.tabsY) - height / 2
        model: root.tabs.map(function(tab) { return root.t("tab." + tab.id, tab.title) })
        currentIndex: root.current
        hasCursor: root.cursorShown && root.cursor < 0
        activeFocusOnTab: false
        onMoved: function(index) {
          root.select(index)
          strip.currentIndex = Qt.binding(function() { return root.current })
        }
      }

      SettingsColumn {
        id: column

        x: Nc.px(keys.settings.bandX)
        y: Nc.px(keys.settings.columnTop)
        width: Nc.px(keys.settings.bandW)
        height: Nc.px(keys.settings.columnBottom - keys.settings.columnTop)
        rows: root.pageRows
        cursor: root.cursorShown ? root.cursor : -1
        onPicked: function(stop) {
          root.cursorShown = true
          root.cursor = stop
        }
      }

      NcScrollbar {
        x: Nc.px(keys.settings.scrollbarX)
        y: Nc.px(keys.settings.scrollbarY)
        height: Nc.px(keys.settings.scrollbarH)
        flickable: column.flickable
        activeFocusOnTab: false
      }

      Repeater {
        model: root.pageSide

        NcTilt {
          id: side

          required property var modelData
          required property int index

          x: Nc.px(keys.settings.sideX)
          y: Nc.px(keys.settings.sideY + index * keys.settings.sidePitch)
          width: Nc.px(keys.settings.sideW)
          lens: Tokens.shape.lens.menu

          NcSideButton {
            width: side.width
            text: String(side.modelData.label || "")
            keyLabel: String(side.modelData.key || "")
            activeFocusOnTab: false
            onActivated: root.runSide(side.index)
          }
        }
      }

      NcButton {
        x: Math.round((parent.width - width) / 2)
        y: Nc.px(keys.settings.defaultsY)
        width: Nc.px(keys.settings.defaultsW)
        text: root.t("defaults", "Defaults")
        activeFocusOnTab: false
        onActivated: {
          root.restoreDefaults()
          keys.forceActiveFocus()
        }
      }


      NcHintBar {
        lens: Tokens.shape.lens.menu
        x: Nc.px(keys.settings.hintsRight) - width
        y: Nc.px(keys.settings.hintsY) - height / 2
        model: [
          { key: "ESC", label: root.t("hint.close", "Close") },
          { key: "F1", label: root.t("hint.restore", "Restore Defaults") },
          { icon: Qt.resolvedUrl("kit/icons/mouse.svg"), label: root.t("hint.select", "Select") }
        ]
        onTriggered: function(index) {
          if (index === 0) root.dismiss()
          else if (index === 1) root.restoreDefaults()
        }
      }
    }
  }
}
