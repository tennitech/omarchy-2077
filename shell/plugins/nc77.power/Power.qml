// The session menu (docs/SURFACES.md S11): the game's pause menu as the
// desktop's power menu. The main menu's glass column (kit NcMenuColumn, so
// the two cannot drift) with RESUME, LOCK, SUSPEND, HIBERNATE, LOG OUT,
// RESTART and SHUT DOWN; hostname and uptime in microtext at the foot.
//
// omarchy-shell shell toggle nc77.power
//
// Each row runs exactly what the stock System menu runs for it: the action
// and `when` guard of system.lock, .suspend, .hibernate, .logout, .reboot and
// .shutdown, read from Omarchy's menu definition with the user's extension
// over it (as the menu merges them), the same way (`bash -lc <action>`, as
// Util.execDetached does). A row whose guard fails is not listed, as in the
// stock menu. The values below are what Omarchy 4.5.0 and compat/pin ship,
// used only for an entry neither file has.
//
// LOG OUT, RESTART and SHUT DOWN ask first (NcConfirm, the keyboard on
// CANCEL). Cancel returns to this menu on the same row, as backing out of a
// question does in the game's pause menu; Esc there resumes.
//
// Keys: Up/Down (Tab, Backtab) move, Home/End go to the ends, Enter or Space
// runs the row, L locks at once, Esc resumes. Pointer: hover selects, a click
// runs, a click outside the column resumes.
//
// Test hook: while the file $XDG_RUNTIME_DIR/nc77-power-dry-run exists, a
// row's command is appended to that file instead of being run. Only the
// power-menu and power-confirm scenes create it (and remove it after), so
// the scenes can check every command without powering off, rebooting,
// suspending, locking or logging out the VM. Without the file the command
// runs as above.
pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.Commons as Commons
import qs.Ui
import "kit"

Item {
  id: root

  // Injected by omarchy-shell.
  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null

  property bool opened: false
  // Row with the keyboard cursor, -1 for none: the menu opens with nothing
  // selected, as the reference does.
  property int cursor: -1
  // The row whose question is up, "" while none is.
  property string asking: ""

  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"

  // Our rows, in the stock menu's order with RESUME first. `entry` is the id
  // in Omarchy's menu definition; `action` and `when` stand in for it.
  readonly property var rowDefs: [
    { id: "resume" },
    { id: "lock", entry: "system.lock", action: "omarchy-system-lock" },
    { id: "suspend", entry: "system.suspend", action: "systemctl suspend", when: "! omarchy-toggle-enabled suspend-off && ! omarchy-sleep-disabled" },
    { id: "hibernate", entry: "system.hibernate", action: "systemctl hibernate", when: "omarchy-hibernation-available && ! omarchy-sleep-disabled" },
    { id: "logout", entry: "system.logout", action: "omarchy-system logout", ask: "warning-beacon" },
    { id: "restart", entry: "system.reboot", action: "omarchy-system reboot", ask: "power-cell" },
    { id: "shutdown", entry: "system.shutdown", action: "omarchy-system shutdown", ask: "power-cell" }
  ]

  // Omarchy's entries for those ids, shipped file then the user's on top.
  property var shipped: ({})
  property var extended: ({})
  // Guard answers by row id; a row with a guard is listed once it passes.
  property var passed: ({})
  property bool guardsDone: false

  readonly property var rows: root.listRows(root.shipped, root.extended, root.passed)

  function listRows(base: var, over: var, ok: var): var {
    const out = []
    for (let i = 0; i < root.rowDefs.length; i++) {
      const def = root.rowDefs[i]
      const row = Object.assign({}, def)
      if (def.entry) {
        const a = base[def.entry] || {}
        const b = over[def.entry] || {}
        row.action = String(b.action || a.action || def.action)
        row.when = String(b.when !== undefined ? b.when : (a.when !== undefined ? a.when : (def.when || "")))
      }
      if (row.when && ok[row.id] !== true) continue
      out.push(row)
    }
    return out
  }

  // Omarchy's JSONC: whole-line comments and trailing commas, as its menu
  // reads it (MenuModel.stripJsonc).
  function readMenu(raw: string): var {
    try {
      const parsed = JSON.parse(String(raw || "").replace(/^\s*\/\/[^\n]*(\n|$)/gm, "").replace(/,(\s*[}\]])/g, "$1"))
      return parsed && typeof parsed === "object" ? parsed : {}
    } catch (e) {
      return {}
    }
  }

  // Every guard in one bash, one "<row>:<0|1>" line each.
  function evaluateGuards() {
    const defs = root.listRows(root.shipped, root.extended, ({ suspend: true, hibernate: true }))
    let script = ""
    for (let i = 0; i < defs.length; i++) {
      if (!defs[i].when) continue
      script += "if ( " + defs[i].when + " ) >/dev/null 2>&1; then echo " + defs[i].id + ":1; else echo " + defs[i].id + ":0; fi\n"
    }
    if (script === "") {
      root.guardsDone = true
      return
    }
    guards.command = ["bash", "-c", script]
    guards.running = true
  }

  function open(payloadJson) {
    root.cursor = -1
    root.dropQuestion()
    // Loaded once and kept (manifest keepLoaded): what changes between
    // opens is read again on each.
    if (!root.opened) {
      root.sfx("open")
      uptime.running = true
      if (root.menusSettled === 2) root.evaluateGuards()
    }
    root.opened = true
    column.play()
    Qt.callLater(function() { keys.forceActiveFocus() })
  }

  // Kept loaded, so a question left up when the menu was hidden would greet
  // the next open: it goes with the menu, unanswered.
  function close() {
    root.opened = false
    root.dropQuestion()
  }

  function dropQuestion() {
    if (question.shown) {
      question.result = "dropped"
      question.close()
    }
    root.asking = ""
  }

  // The shell is asked to hide it once the key or click that closed it is
  // done with it.
  function dismiss() {
    if (!root.opened) return
    root.sfx("close")
    root.opened = false
    root.dropQuestion()
    const shell = root.shell, id = (root.manifest && root.manifest.id) || "nc77.power"
    Qt.callLater(function() {
      if (shell && typeof shell.hide === "function") shell.hide(id)
    })
  }

  function place(index: int) {
    if (index !== root.cursor && index >= 0 && index < root.rows.length) {
      root.cursor = index
      root.sfx("hover")
    }
  }

  function move(by: int) {
    const n = root.rows.length
    if (n === 0) return
    const next = root.cursor < 0 ? (by > 0 ? 0 : n - 1) : Math.max(0, Math.min(n - 1, root.cursor + by))
    if (next !== root.cursor) {
      root.cursor = next
      root.sfx("hover")
    }
  }

  function indexOf(id: string): int {
    for (let i = 0; i < root.rows.length; i++)
      if (root.rows[i].id === id) return i
    return -1
  }

  // Runs a row: RESUME closes, the three that end the session ask first.
  function activate(index: int) {
    if (index < 0 || index >= root.rows.length || root.asking !== "") return
    const row = root.rows[index]
    root.cursor = index
    // A row that closes the menu plays only the close sound: two sounds
    // started in one tick were followed, in three CI runs, by the shell no
    // longer answering.
    if (row.id === "resume") {
      root.dismiss()
    } else if (row.ask) {
      root.sfx("select")
      root.asking = row.id
      question.icon = row.ask
      question.text = root.t("ask." + row.id)
      question.detail = root.t("ask." + row.id + ".detail")
      question.open()
    } else {
      root.issue(row)
    }
  }

  function answered(confirm: bool) {
    const at = root.indexOf(root.asking)
    if (confirm && at >= 0) root.issue(root.rows[at])
  }

  // The menu closes and the row's command goes, detached from the shell.
  function issue(row: var) {
    console.info("nc77.power: " + row.id + " runs: " + row.action)
    Quickshell.execDetached(["bash", "-c", root.runner, "nc77-power", row.action])
    root.dismiss()
  }

  // `bash -lc <action>`, or, while the scenes' test hook file exists, the
  // action written to that file instead (see the top of this file).
  readonly property string runner: "f=\"${XDG_RUNTIME_DIR:-/tmp}/nc77-power-dry-run\"\n"
    + "if [ -e \"$f\" ]; then printf '%s\\n' \"$1\" >>\"$f\"; else exec bash -lc \"$1\"; fi"

  function t(key: string): string {
    return strings.t(key)
  }

  // Interface sounds, through the nc77.sfx service when it runs.
  function sfx(event: string) {
    Commons.IpcRegistry.call("nc77.sfx", "play", [event])
  }

  // ---- uptime and hostname, read on each open ----

  property string host: ""
  property real upSeconds: -1

  readonly property string info: {
    if (root.upSeconds < 0) return root.host
    const minutes = Math.floor(root.upSeconds / 60)
    const days = Math.floor(minutes / 1440), hours = Math.floor(minutes % 1440 / 60), mins = minutes % 60
    const up = (days > 0 ? root.t("info.days").arg(days) + " " : "") + root.t("info.hours").arg(hours) + " " + root.t("info.minutes").arg(mins)
    return root.t("info").arg(root.host).arg(up)
  }

  Process {
    id: uptime

    running: true
    command: ["cat", "/proc/uptime", "/proc/sys/kernel/hostname"]
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.trim().split("\n")
        root.upSeconds = Number(String(lines[0] || "").split(" ")[0]) || -1
        root.host = String(lines[1] || "").trim()
      }
    }
  }

  property string omarchyVersion: ""

  Process {
    running: true
    command: ["omarchy-version"]
    stdout: StdioCollector {
      onStreamFinished: root.omarchyVersion = text.trim()
    }
  }

  // ---- what Omarchy's System menu runs ----

  // Both files answer once, read or missing; the guards run after both.
  property int menusSettled: 0
  onMenusSettledChanged: if (root.menusSettled === 2) root.evaluateGuards()

  FileView {
    path: root.omarchyPath + "/default/omarchy/omarchy-menu.jsonc"
    printErrors: false
    onLoaded: {
      root.shipped = root.readMenu(text())
      root.menusSettled += 1
    }
    onLoadFailed: root.menusSettled += 1
  }

  FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/extensions/omarchy-menu.jsonc"
    printErrors: false
    onLoaded: {
      root.extended = root.readMenu(text())
      root.menusSettled += 1
    }
    onLoadFailed: root.menusSettled += 1
  }

  Process {
    id: guards

    stdout: StdioCollector {
      onStreamFinished: {
        const answers = {}
        const lines = text.split("\n")
        for (let i = 0; i < lines.length; i++) {
          const m = lines[i].match(/^([a-z]+):([01])$/)
          if (m) answers[m[1]] = m[2] === "1"
        }
        root.passed = answers
        root.guardsDone = true
      }
    }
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

  Commons.Translations {
    id: strings

    directory: Qt.resolvedUrl("i18n")
  }

  // ---- IPC for scenes and debugging: what is listed, and where ----

  Commons.ShellIpc {
    target: "nc77.power"

    function state(): string {
      const rows = []
      for (let i = 0; i < root.rows.length; i++) {
        const view = list.itemAt(i)
        const at = view ? view.mapToItem(null, 0, 0) : null
        rows.push({
          id: root.rows[i].id, label: root.t("item." + root.rows[i].id), action: root.rows[i].action || "", asks: !!root.rows[i].ask,
          rect: at ? [Math.round(at.x), Math.round(at.y), Math.round(view.width), Math.round(view.height)] : null
        })
      }
      const hintRects = []
      for (let h = 0, n = 0; h < hintBar.children.length; h++) {
        const child = hintBar.children[h]
        if (child instanceof Repeater || child.width <= 0 || n >= hintBar.model.length) continue
        const p = child.mapToItem(null, 0, 0)
        hintRects.push({ label: hintBar.model[n].label, rect: [Math.round(p.x), Math.round(p.y), Math.round(child.width), Math.round(child.height)] })
        n++
      }
      return JSON.stringify({
        opened: root.opened, cursor: root.cursor, guards: root.guardsDone ? "done" : "pending", fx: root.fxLevel,
        rows: rows, info: root.info, version: column.version, hints: hintRects, asking: root.asking,
        focus: keys.activeFocus ? "menu" : question.activeFocus ? "dialog" : "none",
        confirm: {
          shown: question.shown, focus: question.current === 0 ? "confirm" : "cancel", activeFocus: question.activeFocus,
          text: question.text, card: [question.cardRect.x, question.cardRect.y, question.cardRect.width, question.cardRect.height],
          confirmAt: [Math.round(question.confirmAt.x), Math.round(question.confirmAt.y)],
          cancelAt: [Math.round(question.cancelAt.x), Math.round(question.cancelAt.y)]
        }
      })
    }
  }

  OverlayWindow {
    id: panel

    shown: root.opened
    WlrLayershell.namespace: "nc77-power"

    // Everything under here reads its effects switch from this (Nc.fxOf).
    Item {
      id: keys

      readonly property bool fx: root.fx

      anchors.fill: parent
      focus: true

      Keys.onPressed: function(event) {
        const k = event.key
        if (k === Qt.Key_Escape) root.dismiss()
        else if (k === Qt.Key_Up || k === Qt.Key_Backtab) root.move(-1)
        else if (k === Qt.Key_Down || k === Qt.Key_Tab) root.move(1)
        else if (k === Qt.Key_Home) root.place(0)
        else if (k === Qt.Key_End) root.place(root.rows.length - 1)
        else if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space) {
          if (root.cursor < 0) root.move(1)
          else root.activate(root.cursor)
        } else if (k === Qt.Key_L) root.activate(root.indexOf("lock"))
        else return
        event.accepted = true
      }

      NcMenuColumn {
        id: column

        anchors.fill: parent
        wordmark: Qt.resolvedUrl("wordmark-brush.svg")
        version: root.omarchyVersion
        fx: root.fx
        onDismissed: root.dismiss()
      }

      // Microtext set upwards along the left edge of the screen.
      NcMicro {
        x: Nc.px(Tokens.shape.power.edgeX)
        y: Nc.px(Tokens.shape.power.edgeY)
        transformOrigin: Item.TopLeft
        rotation: -90
        seed: "pause-edge"
        lines: 1
        chars: Tokens.shape.power.edgeChars
        color: Tokens.color.redRow
      }

      // ---- the list ----

      Item {
        id: listBox

        x: Nc.px(Tokens.shape.power.itemX)
        y: Nc.px(Tokens.shape.menuColumn.itemY)
        width: Nc.px(Tokens.shape.controlWidth - Tokens.shape.rowPitch * 2 - Tokens.shape.stroke)
        height: Nc.px(Tokens.shape.power.itemPitch * root.rowDefs.length)

        Repeater {
          id: list

          model: root.rows

          Item {
            id: slot

            required property var modelData
            required property int index

            readonly property bool current: slot.index === root.cursor

            // The pitch is 61.5: rows alternate whole pixels.
            y: Nc.px(Tokens.shape.power.itemPitch * slot.index)
            width: listBox.width
            height: row.height

            NcMenuItem {
              id: row

              width: parent.width
              text: root.t("item." + slot.modelData.id)
              // The selected look swaps in once the brackets have arrived.
              selected: mover.settled !== null ? mover.settled === slot : slot.current
              tappable: false
            }

            MouseArea {
              anchors.fill: row
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onEntered: if (root.asking === "") root.place(slot.index)
              onClicked: root.activate(slot.index)
            }
          }
        }

        // The selection travels between the rows; drawn only while it moves.
        NcBracketMove {
          id: mover

          anchors.fill: parent
          target: root.cursor >= 0 ? list.itemAt(root.cursor) : null
        }
      }

      // ---- hostname and uptime under the version line ----

      NcTilt {
        x: Nc.px(Tokens.shape.menuColumn.versionX)
        y: Nc.px(Tokens.shape.power.infoY) - infoLine.baselineOffset
        lens: Tokens.shape.lens.menu

        NcLabel {
          id: infoLine

          text: root.info
          style: "microLabel"
          color: Tokens.color.redMid
        }
      }

      // ---- footer hints, on the curved screen ----

      NcHintBar {
        id: hintBar

        lens: Tokens.shape.lens.dialog
        x: Nc.px(Tokens.shape.power.hintRight) - width
        y: Nc.px(Tokens.shape.power.hintY) - height / 2
        model: [
          { key: "L", label: root.t("hint.lock") },
          { icon: Qt.resolvedUrl("kit/icons/mouse.svg"), label: root.t("hint.select") },
          { key: "ESC", label: root.t("hint.close") }
        ]
        onTriggered: function(index) {
          if (index === 0) root.activate(root.indexOf("lock"))
          else if (index === 2) root.dismiss()
        }
      }
    }

    // The question for LOG OUT, RESTART and SHUT DOWN, where confirm-save
    // has its card.
    NcConfirm {
      id: question

      anchors.fill: parent
      kind: "destructive"
      cardY: Nc.px(Tokens.shape.power.dialogY)
      confirmText: root.t("confirm")
      cancelText: root.t("cancel")
      fx: root.fx
      onConfirmed: root.answered(true)
      onCanceled: console.info("nc77.power: " + root.asking + " canceled")
      onClosed: {
        root.asking = ""
        if (root.opened) keys.forceActiveFocus()
      }
    }
  }
}
