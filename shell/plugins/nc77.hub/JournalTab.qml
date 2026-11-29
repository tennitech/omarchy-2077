// JOURNAL (docs/SURFACES.md S09): the notification history, laid out as the
// game's messages screen. Left, one group per app, a header row with the
// count and a chevron, under it (when open) its notifications, newest first,
// a gold NEW tag on the unread ones and the selected row solid. Right, the
// selected notification: its title in caps, the app and time in microtext,
// the text in a bordered block (gold while unread, cyan once read, as the two
// message bubbles of messages-2) and its buttons.
//
// It reads the notification service's own files (ADR-003: the same store the
// toasts use, ~/.local/state/omarchy/notifications/live.json and
// history.json) and keeps no copy of any message. What is the journal's own
// is only which rows were read, which were dismissed here and when it was
// last cleared (~/.local/state/omarchy-2077/journal.json, keys and a time).
// A notification still on screen is dismissed through the service's IPC
// (notifications dismiss / dismissAll), so the toast leaves the stack and
// the row moves to history the way a click on the card would do it.
//
// Unread: on screen still, or held back by Do Not Disturb, and not yet
// selected here. Keys: Up/Down move, Enter opens a group or runs the
// notification's click command, Del dismisses it, G dismisses its group, C
// clears everything after a question. Text is always plain: a body that
// looks like markup is shown as it was sent.
pragma ComponentBehavior: Bound
import Quickshell
import QtQuick
import qs.Commons as Commons
import "kit"

HubTab {
  id: tab

  readonly property string home: Quickshell.env("HOME")
  readonly property string storeDir: home + "/.local/state/omarchy/notifications"
  readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || home + "/.local/state"
  readonly property var j: Tokens.shape.journal

  // Groups opened or closed by hand; a group not in here is open when it is
  // the one the selection is in.
  property var opened: ({})
  // "g:<group>" for a header, else a notification's key; "" is the first row.
  property string selectedKey: ""

  readonly property var mine: journalFile.content || {}
  readonly property var seenKeys: Array.isArray(mine.seen) ? mine.seen : []
  readonly property var hiddenKeys: Array.isArray(mine.hidden) ? mine.hidden : []
  readonly property real clearedAt: Number(mine.clearedAt) || 0

  // Every notification the journal shows, newest first.
  readonly property var entries: {
    let out = [], taken = {}
    let live = Array.isArray(liveFile.content) ? liveFile.content : []
    let past = Array.isArray(historyFile.content) ? historyFile.content : []
    for (let i = 0; i < live.length; i++) {
      let e = tab.entryOf(live[i], true)
      if (e && !taken[e.key]) { taken[e.key] = true; out.push(e) }
    }
    for (let i = 0; i < past.length; i++) {
      let e = tab.entryOf(past[i], false)
      if (e && !taken[e.key]) { taken[e.key] = true; out.push(e) }
    }
    out.sort(function(a, b) { return b.ts - a.ts })
    return out
  }

  // One per app (or site), the group with the newest notification first.
  readonly property var groups: {
    let out = [], at = {}
    for (let i = 0; i < entries.length; i++) {
      let e = entries[i]
      if (at[e.group] === undefined) {
        at[e.group] = out.length
        out.push({ id: e.group, name: e.groupName, entries: [], unread: 0 })
      }
      let g = out[at[e.group]]
      g.entries.push(e)
      if (e.unread) g.unread++
    }
    return out
  }

  // The selection, found again in what is shown now: the key, else the
  // first row.
  readonly property string groupOfSelection: {
    if (selectedKey.indexOf("g:") === 0) return selectedKey.substring(2)
    for (let i = 0; i < entries.length; i++)
      if (entries[i].key === selectedKey) return entries[i].group
    return groups.length > 0 ? groups[0].id : ""
  }

  // The list as drawn, top to bottom: headers and the rows of open groups,
  // each with its y in canvas px from the list's top.
  readonly property var items: {
    let out = [], y = 0
    for (let i = 0; i < groups.length; i++) {
      let g = groups[i]
      let open = tab.opened[g.id] !== undefined ? tab.opened[g.id] === true : g.id === tab.groupOfSelection
      out.push({ kind: "group", key: "g:" + g.id, group: g, open: open, y: y, x: 0 })
      y += tab.j.itemH
      if (open) {
        for (let k = 0; k < g.entries.length; k++) {
          y += tab.j.childGap
          out.push({ kind: "entry", key: g.entries[k].key, entry: g.entries[k], group: g, y: y, x: tab.j.childIndent })
          y += tab.j.itemH
        }
      }
      y += tab.j.groupGap
    }
    return out
  }

  readonly property int currentIndex: {
    for (let i = 0; i < items.length; i++)
      if (items[i].key === selectedKey) return i
    for (let i = 0; i < items.length; i++)
      if (items[i].kind === "entry") return i
    return items.length > 0 ? 0 : -1
  }
  readonly property var currentItem: currentIndex >= 0 ? items[currentIndex] : null
  // The notification the pane shows: the row, or a header's newest.
  readonly property var shownEntry: !currentItem ? null : currentItem.kind === "entry" ? currentItem.entry : currentItem.group.entries[0]
  readonly property var shownActions: shownEntry ? actionsOf(shownEntry) : []

  hints: [
    { icon: Qt.resolvedUrl("kit/icons/enter.svg"), label: t("journal.open", "Open"), run: function() { tab.activate() } },
    { key: "DEL", label: t("journal.dismiss", "Dismiss"), run: function() { tab.dismissCurrent() } },
    { key: "G", label: t("journal.dismissGroup", "Dismiss Group"), run: function() { tab.dismissGroup() } },
    { key: "C", label: t("journal.clear", "Clear All"), run: function() { tab.clearAll() } }
  ]

  keyHandler: function(k) {
    if (k === Qt.Key_Up || k === Qt.Key_Backtab) return tab.move(-1)
    if (k === Qt.Key_Down || k === Qt.Key_Tab) return tab.move(1)
    if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space) return tab.activate()
    if (k === Qt.Key_Delete || k === Qt.Key_Backspace) return tab.dismissCurrent()
    if (k === Qt.Key_G) return tab.dismissGroup()
    if (k === Qt.Key_C) return tab.clearAll()
    return false
  }

  info: ({
    count: entries.length,
    unread: entries.filter(function(e) { return e.unread }).length,
    groups: groups.map(function(g) { return { name: g.name, count: g.entries.length, unread: g.unread } }),
    items: items.map(function(it) { return it.kind === "group" ? "[" + it.group.name + (it.open ? " -" : " +") + "]" : (it.entry.unread ? "* " : "  ") + it.entry.summary }),
    selected: shownEntry ? { key: shownEntry.key, app: shownEntry.groupName, summary: shownEntry.summary, body: shownEntry.body, unread: shownEntry.unread, live: shownEntry.live,
      actions: tab.shownActions.map(function(a) { return a.label }) } : null,
    current: currentItem ? currentItem.key : ""
  })

  // A stored row as the journal shows it; null for one it does not.
  function entryOf(row: var, live: bool): var {
    if (!row || typeof row !== "object" || typeof row.key !== "string" || row.key === "") return null
    let ts = Number(row.ts) || Number(row.closed_ts) || 0
    if (tab.hiddenKeys.indexOf(row.key) >= 0 || ts <= tab.clearedAt) return null
    let app = String(row.app || "")
    let source = String(row.source || "")
    let name = source || app || t("journal.unknown", "Unknown")
    let fresh = live || row.closed_reason === "silenced"
    return {
      key: row.key, live: live, ts: ts,
      group: name.toLowerCase(), groupName: name,
      summary: String(row.summary || ""), body: String(row.body || ""),
      execArgv: String(row.execArgv || ""), execActions: String(row.execActions || ""),
      unread: fresh && tab.seenKeys.indexOf(row.key) < 0
    }
  }

  // An argv the service stored: a list of strings whose program is not an
  // option. Anything else is no command.
  function argvOf(value: var): var {
    let argv = value
    if (typeof value === "string") {
      try {
        argv = JSON.parse(value)
      } catch (e) {
        return null
      }
    }
    if (!Array.isArray(argv) || argv.length === 0) return null
    for (let i = 0; i < argv.length; i++)
      if (typeof argv[i] !== "string") return null
    if (argv[0] === "" || argv[0].charAt(0) === "-") return null
    return argv
  }

  // The notification's buttons, [{ label, argv }].
  function actionsOf(entry: var): var {
    let parsed = []
    try {
      parsed = entry.execActions ? JSON.parse(entry.execActions) : []
    } catch (e) {
      parsed = []
    }
    if (!Array.isArray(parsed)) return []
    let out = []
    for (let i = 0; i < parsed.length && out.length < 3; i++) {
      let argv = parsed[i] ? tab.argvOf(parsed[i].argv) : null
      if (argv && typeof parsed[i].label === "string" && parsed[i].label.trim() !== "") out.push({ label: parsed[i].label, argv: argv })
    }
    return out
  }

  // Runs an argv as the service runs a click command: the words are
  // arguments of one exec, never shell text.
  function runArgv(argv: var) {
    if (hub) hub.run(["bash", "-lc", "exec \"$@\"", "nc77-journal"].concat(argv))
  }

  // Every key the service still keeps, hidden here or not: marks for rows it
  // has let go are dropped, the others kept.
  function storedKeys(): var {
    let out = {}
    let rows = (Array.isArray(liveFile.content) ? liveFile.content : []).concat(Array.isArray(historyFile.content) ? historyFile.content : [])
    for (let i = 0; i < rows.length; i++)
      if (rows[i] && typeof rows[i].key === "string") out[rows[i].key] = true
    return out
  }

  function remember(change: var) {
    journalFile.update(change)
  }

  // The read mark goes on once the selection leaves a row.
  function markSeen(key: string) {
    if (key === "" || key.indexOf("g:") === 0 || tab.seenKeys.indexOf(key) >= 0) return
    let known = tab.storedKeys()
    remember({ seen: tab.seenKeys.filter(function(k) { return known[k] === true }).concat([key]) })
  }

  function select(index: int) {
    if (index < 0 || index >= items.length) return
    let before = currentItem ? currentItem.key : ""
    let next = items[index].key
    if (before === next) return
    if (items[index].kind === "entry") {
      // Keep the group the row is in open when the selection leaves it.
      let o = Object.assign({}, tab.opened)
      o[items[index].group.id] = true
      tab.opened = o
    }
    tab.selectedKey = next
    tab.markSeen(before)
    if (hub) hub.sfx("hover")
  }

  function move(by: int): bool {
    if (items.length === 0) return true
    select(Math.max(0, Math.min(items.length - 1, currentIndex + by)))
    return true
  }

  function toggle(group: var) {
    let o = Object.assign({}, tab.opened)
    let open = tab.opened[group.id] !== undefined ? tab.opened[group.id] === true : group.id === tab.groupOfSelection
    o[group.id] = !open
    tab.opened = o
    tab.selectedKey = "g:" + group.id
    if (hub) hub.sfx("select")
  }

  // Enter: a header opens or closes its group; a row runs its click command
  // (or its first button) and the hub gives the desktop back.
  function activate(): bool {
    let it = currentItem
    if (!it) return true
    if (it.kind === "group") {
      toggle(it.group)
      return true
    }
    let argv = tab.argvOf(it.entry.execArgv)
    if (!argv && tab.shownActions.length > 0) argv = tab.shownActions[0].argv
    tab.markSeen(it.entry.key)
    if (!argv) return true
    tab.runArgv(argv)
    if (hub) hub.dismiss()
    return true
  }

  // Takes notifications out of the journal: on screen ones through the
  // service, so the toast goes too; all of them by key here.
  function dismissEntries(list: var) {
    if (list.length === 0) return
    for (let i = 0; i < list.length; i++)
      if (list[i].live) Commons.IpcRegistry.call("notifications", "dismiss", [list[i].summary])
    let known = tab.storedKeys()
    let gone = list.map(function(e) { return e.key })
    remember({ hidden: tab.hiddenKeys.filter(function(k) { return known[k] === true }).concat(gone) })
    if (hub) hub.sfx("confirm")
  }

  function dismissCurrent(): bool {
    let it = currentItem
    if (!it) return true
    let index = currentIndex
    if (it.kind === "group") {
      dismissGroup()
      return true
    }
    // The selection goes to the row after it, else the one before.
    let after = index + 1 < items.length ? items[index + 1].key : index > 0 ? items[index - 1].key : ""
    dismissEntries([it.entry])
    tab.selectedKey = after
    return true
  }

  function dismissGroup(): bool {
    let it = currentItem
    if (!it) return true
    let g = it.group
    let gi = -1
    for (let i = 0; i < groups.length; i++) if (groups[i].id === g.id) gi = i
    let next = gi + 1 < groups.length ? groups[gi + 1] : gi > 0 ? groups[gi - 1] : null
    dismissEntries(g.entries)
    tab.selectedKey = next ? "g:" + next.id : ""
    return true
  }

  function clearAll(): bool {
    if (!hub || entries.length === 0) return true
    hub.ask({
      text: t("journal.clearAsk", "Clear all notifications?"),
      detail: t("journal.clearDetail", "Every notification leaves the journal and the screen."),
      confirmText: t("journal.clear", "Clear All")
    }, function() {
      Commons.IpcRegistry.call("notifications", "dismissAll", [])
      tab.remember({ clearedAt: Date.now() / 1000, hidden: [], seen: [] })
      tab.selectedKey = ""
      tab.opened = ({})
    })
    return true
  }

  function timeOf(ts: real): string {
    return ts > 0 ? Qt.formatDateTime(new Date(ts * 1000), "ddd hh:mm") : ""
  }

  JsonFile {
    id: liveFile

    path: tab.storeDir + "/live.json"
  }

  JsonFile {
    id: historyFile

    path: tab.storeDir + "/history.json"
  }

  JsonFile {
    id: journalFile

    path: tab.stateHome + "/omarchy-2077/journal.json"
  }

  body: Component {
    Item {
      id: screen

      NcLabel {
        x: Nc.px(tab.j.headingX)
        y: Nc.px(tab.j.headingBaseline) - baselineOffset
        text: tab.t("journal.heading", "Notifications")
        style: "heading"
        color: Tokens.color.red
      }

      NcMicro {
        x: Nc.px(tab.j.paneX)
        y: Nc.px(tab.j.headingBaseline) - height
        seed: "journal"
        lines: 3
        bars: 6
      }

      NcLabel {
        visible: tab.groups.length === 0
        x: Nc.px(tab.j.listX)
        y: Nc.px(tab.j.listTop)
        text: tab.t("journal.empty", "No notifications.")
        style: "body"
        color: Tokens.color.redMid
      }

      Flickable {
        id: listView

        x: Nc.px(tab.j.listX)
        y: Nc.px(tab.j.listTop)
        width: Nc.px(tab.j.listW)
        height: Nc.px(tab.j.listBottom - tab.j.listTop)
        clip: true
        contentWidth: width
        contentHeight: tab.items.length > 0 ? Nc.px(tab.items[tab.items.length - 1].y + tab.j.itemH) : 0
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        // Keeps the selected row in view.
        readonly property var target: tab.currentItem
        onTargetChanged: {
          if (!target) return
          let top = Nc.px(target.y), bottom = top + Nc.px(tab.j.itemH)
          if (top < contentY) contentY = top
          else if (bottom > contentY + height) contentY = bottom - height
        }

        Repeater {
          model: tab.items

          NcListRow {
            id: cell

            required property var modelData
            required property int index
            readonly property bool header: modelData.kind === "group"

            x: Nc.px(modelData.x)
            y: Nc.px(modelData.y)
            width: Nc.px(tab.j.listW - modelData.x)
            height: Nc.px(tab.j.itemH)
            activeFocusOnTab: false
            selected: cell.index === tab.currentIndex
            // The title is drawn here, cyan at rest as in messages-2, with
            // a header's count set smaller after the name.
            text: ""
            tag: !cell.header && cell.modelData.entry.unread ? tab.t("journal.new", "New").toUpperCase() : ""
            onActivated: {
              if (cell.header) tab.toggle(cell.modelData.group)
              else tab.select(cell.index)
            }

            NcLabel {
              id: name

              x: Nc.px(Tokens.shape.selectedEdgeBar + Tokens.shape.strokeStrong * 2 + Tokens.shape.chamfer.lg)
              y: Nc.snap((parent.height + Nc.px(Tokens.shape.strokeStrong * 2) - height) / 2)
              width: Math.min(implicitWidth, parent.width - x - Nc.px(cell.header ? tab.j.chevronRight * 2 : Tokens.shape.rowPitch * 2))
              elide: Text.ElideRight
              text: cell.header ? cell.modelData.group.name : cell.modelData.entry.summary
              style: "label"
              color: cell.hovered && !cell.selected ? Tokens.color.cyanHot : Tokens.color.cyan
            }

            NcLabel {
              visible: cell.header
              anchors.left: name.right
              anchors.leftMargin: Nc.px(Tokens.shape.chamfer.md)
              anchors.baseline: name.baseline
              text: cell.header ? String(cell.modelData.group.entries.length) : ""
              style: "bodySm"
              color: Tokens.color.cyan
            }

            NcIcon {
              visible: cell.header
              x: parent.width - Nc.px(tab.j.chevronRight) - width / 2
              anchors.verticalCenter: parent.verticalCenter
              source: Qt.resolvedUrl("kit/icons/arrow.svg")
              rotation: cell.header && cell.modelData.open ? 90 : 0
              color: cell.selected ? Tokens.color.cyan : Tokens.color.cyanDim
            }
          }
        }
      }

      NcScrollbar {
        visible: listView.interactive
        x: Nc.px(tab.j.listX + tab.j.listW) + Nc.px(tab.j.childGap)
        y: listView.y
        height: listView.height
        flickable: listView
        activeFocusOnTab: false
      }

      // The pane: the selected notification.
      Item {
        id: pane

        readonly property var entry: tab.shownEntry
        readonly property color ink: entry && entry.unread ? Tokens.color.gold : Tokens.color.cyan

        x: Nc.px(tab.j.paneX)
        width: Nc.px(tab.j.paneW)
        height: parent.height
        visible: entry !== null

        NcLabel {
          y: Nc.px(tab.j.titleBaseline) - baselineOffset
          width: parent.width
          elide: Text.ElideRight
          text: pane.entry ? pane.entry.summary : ""
          style: "heading"
          color: Tokens.color.red
        }

        NcRule {
          y: Nc.px(tab.j.ruleY)
          width: parent.width
          color: Tokens.color.redDark
        }

        NcLabel {
          y: Nc.px(tab.j.metaBaseline) - baselineOffset
          text: pane.entry ? pane.entry.groupName + "  //  " + tab.timeOf(pane.entry.ts) + (pane.entry.unread ? "  //  " + tab.t("journal.new", "New") : "") : ""
          style: "microLabel"
          color: Tokens.color.redMid
        }

        NcFrame {
          id: bubble

          readonly property real pad: Nc.px(tab.j.bubblePad)
          readonly property real most: Nc.px(tab.j.listBottom - tab.j.bubbleY) - actions.height - Nc.px(tab.j.actionsGap)

          visible: pane.entry !== null && pane.entry.body !== ""
          y: Nc.px(tab.j.bubbleY)
          width: Nc.px(tab.j.bubbleW)
          height: Math.min(most, Nc.snap(bodyText.height + pad * 2))
          chamfer: Nc.px(Tokens.shape.chamfer.sm)
          bottomRight: 0
          topLeft: chamfer
          outline: pane.ink
          fill: Tokens.color.bgDeep

          Item {
            x: bubble.pad
            y: bubble.pad
            width: parent.width - bubble.pad * 2
            height: parent.height - bubble.pad * 2
            clip: true

            NcLabel {
              id: bodyText

              width: parent.width
              height: implicitHeight
              wrapMode: Text.Wrap
              text: pane.entry ? pane.entry.body : ""
              style: "message"
              color: pane.ink
            }
          }
        }

        NcMicro {
          visible: bubble.visible
          x: bubble.width - width
          y: bubble.y + bubble.height + Nc.px(Tokens.shape.chamfer.sm)
          seed: pane.entry ? pane.entry.key : "journal"
          lines: 1
        }

        Row {
          id: actions

          y: (bubble.visible ? bubble.y + bubble.height : Nc.px(tab.j.bubbleY)) + Nc.px(tab.j.actionsGap)
          spacing: Nc.px(tab.j.actionGap)

          Repeater {
            model: tab.shownActions

            NcButton {
              id: deed

              required property var modelData
              required property int index

              text: String(deed.modelData.label)
              activeFocusOnTab: false
              onActivated: {
                if (pane.entry) tab.markSeen(pane.entry.key)
                tab.runArgv(deed.modelData.argv)
                if (tab.hub) tab.hub.dismiss()
              }
            }
          }
        }
      }
    }
  }
}
