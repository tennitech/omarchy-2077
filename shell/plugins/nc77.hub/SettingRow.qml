// One entry of a tab's rows (HubTab.qml): a section band, a line of text, or a
// label with its control. Placed by the column; x is the column's left edge,
// the band's (Tokens.shape.settings.bandX).
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Item {
  id: row

  required property var modelData
  required property int index

  // Whether the keyboard cursor is on this row.
  property bool current: false

  readonly property var entry: modelData
  readonly property string kind: entry.band !== undefined ? "band" : (entry.control || "note")
  readonly property bool band: kind === "band"
  readonly property bool usable: kind !== "band" && kind !== "note" && (typeof entry.enabled === "function" ? entry.enabled() : true)
  // The control the frame's keys act on.
  readonly property NcControl control: kind === "selector" ? selector : kind === "slider" ? slider : kind === "toggle" ? toggle : kind === "picture" ? picture : kind === "item" ? item : null
  readonly property var options: kind === "selector" ? (typeof entry.options === "function" ? entry.options() : (entry.options || [])) : []

  readonly property real columnX: Nc.px(Tokens.shape.settings.bandX)
  // On the curved screen a level band bows (Tokens.shape.lens.menu): above
  // the centre its middle sits lower than its ends. The middle stays where the
  // layout puts it and the ends rise.
  readonly property real bow: band ? Math.max(0, Nc.lensBow(Tokens.shape.lens.menu, Nc.fromCentre(row, 0, 0), width)) : 0

  // A click on the control puts the keyboard cursor on this row.
  signal picked()

  // Reads the value again from get(), after the user changed it: the control
  // set its own value, which replaced the binding.
  function rebind() {
    if (kind === "selector") selector.currentIndex = Qt.binding(function() { return row.kind === "selector" ? row.entry.get() : 0 })
    else if (kind === "slider") slider.value = Qt.binding(function() { return row.kind === "slider" ? row.entry.get() : 0 })
    else if (kind === "toggle") toggle.checked = Qt.binding(function() { return row.kind === "toggle" ? row.entry.get() === true : false })
  }

  // A list row's label or value: a string, or a function giving one.
  function itemText(spec): string {
    return String(typeof spec === "function" ? spec() : spec)
  }

  function textOf(spec, value) {
    return typeof spec === "function" ? spec(value) : String(Math.round(value))
  }

  width: Nc.px(Tokens.shape.settings.bandW)
  height: Nc.px(band ? Tokens.shape.sectionBandHeight : Tokens.shape.rowPitch * (entry.span || 1) - Tokens.shape.rowPitch + Tokens.shape.controlHeight)

  // Section band: dark fill, cyan hairline on top, the name in paper.
  NcCutRect {
    visible: row.band
    anchors.fill: parent
    chamfer: 0
    outlineWidth: 0
    fill: Tokens.color.band
  }

  NcRule {
    visible: row.band
    y: -Nc.snap(row.bow)
    width: parent.width
    thickness: Nc.line(Tokens.shape.strokeStrong)
    color: Tokens.color.cyanDim
    // Bright to both ends (sound: as bright at x 500 and 1400 as at 960).
    lens: Tokens.shape.lens.menu
  }

  NcLabel {
    visible: row.kind !== "item"
    x: Nc.px(row.band ? Tokens.shape.settings.bandText : Tokens.shape.labelColumnX) - row.columnX
    y: Nc.px(row.band ? Tokens.shape.settings.bandBaseline : Tokens.shape.settings.labelBaseline) - baselineOffset
    width: row.band || row.kind === "note" ? row.width - x : Nc.px(Tokens.shape.controlColumnX - Tokens.shape.labelColumnX - Tokens.shape.chamfer.md)
    elide: Text.ElideRight
    text: row.band ? String(row.entry.band) : typeof row.entry.label === "function" ? String(row.entry.label()) : String(row.entry.label || "")
    style: row.band ? "section" : "body"
    color: row.band ? Tokens.color.paper : row.kind === "note" || !row.usable ? Tokens.color.redMid : Tokens.color.red
  }

  NcSelector {
    id: selector

    x: Nc.px(Tokens.shape.controlColumnX) - row.columnX
    visible: row.kind === "selector"
    enabled: row.usable
    hasCursor: row.current
    model: row.options
    currentIndex: row.kind === "selector" ? row.entry.get() : 0
    onMoved: function(index) {
      row.entry.set(index)
      row.rebind()
    }
    onActiveFocusChanged: if (activeFocus) row.picked()
  }

  NcSlider {
    id: slider

    x: Nc.px(Tokens.shape.controlColumnX) - row.columnX
    visible: row.kind === "slider"
    enabled: row.usable
    hasCursor: row.current
    from: row.entry.from !== undefined ? row.entry.from : 0
    to: row.entry.to !== undefined ? row.entry.to : 100
    stepSize: row.entry.step !== undefined ? row.entry.step : 1
    value: row.kind === "slider" ? row.entry.get() : 0
    valueText: row.textOf(row.entry.text, value)
    onMoved: function(value) {
      row.entry.set(value)
      row.rebind()
    }
    onActiveFocusChanged: if (activeFocus) row.picked()
  }

  NcToggle {
    id: toggle

    x: Nc.px(Tokens.shape.controlColumnX) - row.columnX
    visible: row.kind === "toggle"
    enabled: row.usable
    hasCursor: row.current
    checked: row.kind === "toggle" ? row.entry.get() === true : false
    onToggled: function(checked) {
      row.entry.set(checked)
      row.rebind()
    }
    onActiveFocusChanged: if (activeFocus) row.picked()
  }

  NcThumb {
    id: picture

    x: Nc.px(Tokens.shape.controlColumnX) - row.columnX
    visible: row.kind === "picture"
    enabled: row.usable
    hasCursor: row.current
    source: row.kind === "picture" && typeof row.entry.source === "function" ? row.entry.source() : ""
    onActivated: if (typeof row.entry.activate === "function") row.entry.activate()
    onActiveFocusChanged: if (activeFocus) row.picked()
  }

  // A row of a list (a network, a device): the whole width from the band's
  // text to the controls' right edge; under the cursor it is the selected
  // row, solid. Enter runs its first action (HubTab.qml).
  NcListRow {
    id: item

    x: Nc.px(Tokens.shape.settings.bandText) - row.columnX
    width: Nc.px(Tokens.shape.controlColumnX + Tokens.shape.controlWidth - Tokens.shape.settings.bandText)
    height: Nc.px(Tokens.shape.controlHeight)
    visible: row.kind === "item"
    enabled: row.usable
    selected: row.current
    activeFocusOnTab: false
    text: row.kind === "item" ? row.itemText(row.entry.label) : ""
    value: row.kind === "item" && row.entry.value !== undefined ? row.itemText(row.entry.value) : ""
    active: row.kind === "item" && typeof row.entry.active === "function" ? row.entry.active() === true : false
    locked: row.kind === "item" && typeof row.entry.locked === "function" ? row.entry.locked() === true : row.entry.locked === true
    bars: row.kind === "item" && typeof row.entry.bars === "function" ? row.entry.bars() : -1
    onActivated: {
      row.picked()
      let acts = row.kind === "item" && typeof row.entry.actions === "function" ? row.entry.actions() : []
      if (acts.length > 0) acts[0].run()
    }
  }
}
