// The scrolling column of a settings tab: the tab's rows (HubTab.qml) laid out
// in the reference's rhythm (rows a rowPitch apart, a section band adding its
// lead and tail), cut at the bottom of the visible band with the last stretch
// fading out, and the thin rail at its right. The keyboard cursor is an index
// into the rows that take input; the frame moves it.
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Item {
  id: column

  property var rows: []
  // Index into `stops` of the row the keyboard cursor is on; -1 is none.
  property int cursor: -1
  property alias flickable: list

  readonly property var settings: Tokens.shape.settings
  // Canvas y of each row from the top of the column, and the total.
  readonly property var layout: {
    let ys = [], y = 0
    for (let i = 0; i < rows.length; i++) {
      // A row the tab hides (shown() false, a filter) takes no room.
      if (typeof rows[i].shown === "function" && rows[i].shown() !== true) {
        ys.push(y)
      } else if (rows[i].band !== undefined) {
        ys.push(y + settings.bandLead)
        y += settings.bandLead + Tokens.shape.sectionBandHeight + settings.bandTail
      } else {
        ys.push(y)
        y += Tokens.shape.rowPitch * (rows[i].span || 1)
      }
    }
    return { ys: ys, height: y }
  }
  // Rows made so far: a Repeater can count new rows before it has made them,
  // so `stops` reads this too and is worked out again as each one arrives.
  property int made: 0
  // Rows that take input, in order: the keyboard's stops.
  readonly property var stops: {
    let out = []
    for (let i = 0; i < Math.max(cells.count, column.made); i++) {
      let cell = cells.itemAt(i) as SettingRow
      if (cell && cell.usable) out.push(i)
    }
    return out
  }
  readonly property SettingRow currentRow: cursor >= 0 && cursor < stops.length ? cells.itemAt(stops[cursor]) as SettingRow : null

  // A row was clicked: the cursor goes there.
  signal picked(int stop)

  // Scrolls so the row under the cursor is in the visible band, clear of the
  // fade at its foot.
  function reveal() {
    if (!currentRow) return
    let top = currentRow.y
    let bottom = top + currentRow.height
    let room = list.height - Nc.px(settings.columnFade)
    if (top < list.contentY) list.contentY = top
    else if (bottom > list.contentY + room) list.contentY = Math.min(bottom - room, Math.max(0, list.contentHeight - list.height))
  }

  // Left/Right on the row under the cursor.
  function adjust(by) {
    let row = currentRow
    if (!row || !row.control || row.kind === "field" || row.kind === "item") return false
    if (row.kind === "selector") (row.control as NcSelector).step(by)
    else if (row.kind === "slider") {
      let s = row.control as NcSlider
      s.set(s.value + by * s.stepSize)
    } else if (row.kind === "toggle") (row.control as NcToggle).set(by > 0)
    return true
  }

  // Home/End on a slider.
  function extreme(last) {
    let row = currentRow
    if (!row || row.kind !== "slider") return false
    let s = row.control as NcSlider
    s.set(last ? s.to : s.from)
    return true
  }

  // Enter/Space on the row under the cursor.
  function activate() {
    let row = currentRow
    if (!row || !row.control || row.kind === "field") return false
    if (row.kind === "picture") row.entry.activate()
    else if (row.kind === "item") {
      let acts = typeof row.entry.actions === "function" ? row.entry.actions() : []
      if (acts.length === 0) return false
      acts[0].run()
    }
    else if (row.kind === "selector") (row.control as NcSelector).step(1)
    else if (row.kind === "toggle") (row.control as NcToggle).set(!(row.control as NcToggle).checked)
    return true
  }

  onCursorChanged: Qt.callLater(reveal)
  onRowsChanged: list.contentY = Math.max(0, Math.min(list.contentY, list.contentHeight - list.height))

  Flickable {
    id: list

    anchors.fill: parent
    clip: true
    contentWidth: width
    // Room under the last row to scroll it clear of the fade.
    contentHeight: Nc.px(column.layout.height + column.settings.columnFade)
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height

    Repeater {
      id: cells

      model: column.rows
      onItemAdded: column.made++
      onItemRemoved: column.made--

      SettingRow {
        id: cell

        y: Nc.px(column.layout.ys[cell.index] || 0)
        current: column.currentRow === cell
        onPicked: column.picked(column.stops.indexOf(cell.index))
      }
    }
  }

  // The last stretch of the band fades into the ground (graphics, sound: the
  // row cut at the bottom is half gone).
  NcCutRect {
    anchors.bottom: parent.bottom
    width: parent.width
    height: Nc.px(column.settings.columnFade)
    chamfer: 0
    outlineWidth: 0
    fill: Qt.rgba(Tokens.color.bgDeep.r, Tokens.color.bgDeep.g, Tokens.color.bgDeep.b, 0)
    fillEnd: Nc.mix(Tokens.color.bg, Tokens.color.bgDeep)
    fillVertical: true
  }
}
