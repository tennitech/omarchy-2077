// One entry of a tab's rows (HubTab.qml): a section band, a line of text, or a
// label with its control. Placed by the column; x is the column's left edge,
// the band's (Tokens.shape.settings.bandX). Only the row's own control is
// made, so a long tab (KEY BINDINGS) stays light.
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
  // Taken out of the column (a filter): shown() is false.
  readonly property bool shown: typeof entry.shown === "function" ? entry.shown() === true : true
  // Dimmed: enabled() is false.
  readonly property bool live: typeof entry.enabled === "function" ? entry.enabled() === true : true
  // Takes the keyboard cursor: a control that is shown and enabled. A
  // read-out (stat, keys) is not one.
  readonly property bool usable: shown && live && (kind === "selector" || kind === "slider" || kind === "toggle" || kind === "picture" || kind === "field" || kind === "item")
  readonly property NcSelector selector: kind === "selector" ? controlLoader.item as NcSelector : null
  readonly property NcSlider slider: kind === "slider" ? controlLoader.item as NcSlider : null
  readonly property NcToggle toggle: kind === "toggle" ? controlLoader.item as NcToggle : null
  readonly property NcTextField field: kind === "field" ? controlLoader.item as NcTextField : null
  // The control the frame's keys act on.
  readonly property NcControl control: kind === "selector" || kind === "slider" || kind === "toggle" || kind === "picture" || kind === "field" || kind === "item" ? controlLoader.item as NcControl : null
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
    if (selector) selector.currentIndex = Qt.binding(function() { return row.kind === "selector" ? row.entry.get() : 0 })
    else if (slider) slider.value = Qt.binding(function() { return row.kind === "slider" ? row.entry.get() : 0 })
    else if (toggle) toggle.checked = Qt.binding(function() { return row.kind === "toggle" ? row.entry.get() === true : false })
    else if (field) field.text = Qt.binding(function() { return row.kind === "field" ? String(row.entry.get()) : "" })
  }

  // Gives the keys to the text field of a field row; false for any other row.
  function takeKeys(): bool {
    if (!field) return false
    field.focusInput()
    return true
  }

  // A list row's label or value: a string, or a function giving one.
  function itemText(spec): string {
    return String(typeof spec === "function" ? spec() : spec)
  }

  function textOf(spec, value) {
    return typeof spec === "function" ? spec(value) : String(Math.round(value))
  }

  function valueOf(spec) {
    return typeof spec === "function" ? spec() : spec
  }

  visible: shown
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
    // Not snapped to whole pixels: the rule is painted by area (NcRule).
    thickness: Tokens.shape.rule.hair * Nc.s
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
    text: row.band ? String(row.entry.band) : String(row.valueOf(row.entry.label) || "")
    style: row.band ? "section" : "body"
    color: row.band ? Tokens.color.paper : row.kind === "note" || !row.live ? Tokens.color.redMid : Tokens.color.red
  }

  Loader {
    id: controlLoader

    x: Nc.px(Tokens.shape.controlColumnX) - row.columnX
    active: !row.band && row.kind !== "note"
    sourceComponent: row.kind === "selector" ? selectorPart : row.kind === "slider" ? sliderPart : row.kind === "toggle" ? togglePart : row.kind === "picture" ? picturePart : row.kind === "field" ? fieldPart : row.kind === "stat" || row.kind === "keys" ? readoutPart : row.kind === "item" ? itemPart : null
  }

  Component {
    id: selectorPart

    NcSelector {
      enabled: row.live
      hasCursor: row.current
      model: row.options
      currentIndex: row.entry.get()
      onMoved: function(index) {
        row.entry.set(index)
        row.rebind()
      }
      onActiveFocusChanged: if (activeFocus) row.picked()
    }
  }

  Component {
    id: sliderPart

    NcSlider {
      enabled: row.live
      hasCursor: row.current
      from: row.entry.from !== undefined ? row.entry.from : 0
      to: row.entry.to !== undefined ? row.entry.to : 100
      stepSize: row.entry.step !== undefined ? row.entry.step : 1
      value: row.entry.get()
      valueText: row.textOf(row.entry.text, value)
      onMoved: function(value) {
        row.entry.set(value)
        row.rebind()
      }
      onActiveFocusChanged: if (activeFocus) row.picked()
    }
  }

  Component {
    id: togglePart

    NcToggle {
      enabled: row.live
      hasCursor: row.current
      checked: row.entry.get() === true
      onToggled: function(checked) {
        row.entry.set(checked)
        row.rebind()
      }
      onActiveFocusChanged: if (activeFocus) row.picked()
    }
  }

  Component {
    id: picturePart

    NcThumb {
      enabled: row.live
      hasCursor: row.current
      source: typeof row.entry.source === "function" ? row.entry.source() : ""
      onActivated: if (typeof row.entry.activate === "function") row.entry.activate()
      onActiveFocusChanged: if (activeFocus) row.picked()
    }
  }

  // A line of text the tab reads as it is typed (a filter).
  Component {
    id: fieldPart

    NcTextField {
      enabled: row.live
      hasCursor: row.current
      text: String(row.entry.get())
      placeholder: String(row.valueOf(row.entry.placeholder) || "")
      onEdited: function(text) {
        row.entry.set(text)
        row.rebind()
      }
      onInputFocusChanged: if (inputFocus) row.picked()
    }
  }

  // A reading (stat: text, level) or a key binding (keys: chords).
  Component {
    id: readoutPart

    NcReadout {
      enabled: row.live
      text: row.kind === "stat" ? String(row.valueOf(row.entry.text) || "") : ""
      level: row.kind === "stat" && row.entry.level !== undefined ? Number(row.valueOf(row.entry.level)) : -1
      chords: row.kind === "keys" ? row.valueOf(row.entry.keys) || [] : []
    }
  }

  // A row of a list (a network, a device): the whole width from the band's
  // left edge (its title then lines up with the labels) to the controls'
  // right edge; under the cursor it is the selected
  // row, solid. Enter runs its first action (HubTab.qml).
  Component {
    id: itemPart

    NcListRow {
      x: Nc.px(Tokens.shape.settings.bandX - Tokens.shape.controlColumnX)
      width: Nc.px(Tokens.shape.controlColumnX + Tokens.shape.controlWidth - Tokens.shape.settings.bandX)
      height: Nc.px(Tokens.shape.controlHeight)
      enabled: row.live
      selected: row.current
      activeFocusOnTab: false
      text: row.itemText(row.entry.label)
      value: row.entry.value !== undefined ? row.itemText(row.entry.value) : ""
      active: typeof row.entry.active === "function" ? row.entry.active() === true : false
      locked: typeof row.entry.locked === "function" ? row.entry.locked() === true : row.entry.locked === true
      bars: typeof row.entry.bars === "function" ? row.entry.bars() : -1
      onActivated: {
        row.picked()
        let acts = typeof row.entry.actions === "function" ? row.entry.actions() : []
        if (acts.length > 0) acts[0].run()
      }
    }
  }
}
