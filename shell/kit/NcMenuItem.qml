// Menu row: text only. Selected, hovered or focused it gets a cyan frame with
// a hatched chip in it (after a long label) and a small glyph block at the
// right end. A tag ("ON",
// a checked choice) is a small solid cyan block at the right end instead of
// the glyph block. A label longer than the row is cut with an ellipsis.
pragma ComponentBehavior: Bound
import QtQuick

NcControl {
  id: root

  property string text: ""
  // Short status at the right end, drawn in caps: "ON" for a checked choice.
  property string tag: ""

  readonly property bool framed: enabled && (selected || focused || pressed)
  readonly property real inset: Nc.px(Tokens.shape.chamfer.field - Tokens.shape.strokeStrong)
  readonly property real line: Nc.line(Tokens.shape.strokeStrong)

  implicitWidth: Nc.snap(Math.max(label.implicitWidth + inset * 2, Nc.px(Tokens.shape.controlWidth - Tokens.shape.rowPitch * 2 - stroke)))
  implicitHeight: Nc.px(Tokens.shape.rowPitch + Tokens.shape.chamfer.sm + Tokens.shape.stroke)

  readonly property int stroke: Tokens.shape.stroke
  // Where the hatched chip sits for a short label, and the furthest right it
  // may reach: short of the glyph block, or of the tag.
  readonly property real chipHome: Nc.snap(width * Tokens.shape.rowPitch / (Tokens.shape.rowPitch * 2 + Tokens.shape.chamfer.field))
  readonly property real chipEnd: width - inset * 2 - (tag !== "" ? tagBox.width : glyphs.width)
  // The list's selection is on this row (not keyboard focus alone): its
  // arrival plays the fill flash.
  readonly property bool chosen: enabled && (selected || hasCursor)

  onChosenChanged: {
    if (root.chosen) flash.play()
    else flash.stop()
  }

  NcFrame {
    id: frame

    anchors.fill: parent
    visible: root.framed || root.hovered
    // The frame is a crisp line with no light around it (main-menu 300,439:
    // the ground is flat from 2px off the line).
    bloom: false
    // The selected frame is filled dark, not see-through (main-menu NEW GAME
    // 440,462 reads #1C131B on the #401D23 glass).
    fill: root.pressed ? Tokens.color.cyanFaint : root.framed ? Tokens.color.band : "transparent"
    outline: root.framed ? Tokens.color.cyan : Tokens.color.cyanDim
    outlineWidth: root.framed ? root.line : Nc.line(Tokens.shape.stroke)
  }

  // Over the frame, under the text; nothing is drawn at rest.
  NcFillFlash {
    id: flash

    anchors.fill: parent
    variant: "menu"
    chamfer: frame.chamfer
  }

  NcLabel {
    id: label

    x: root.inset
    anchors.verticalCenter: parent.verticalCenter
    width: Math.min(implicitWidth, root.width - root.inset * 2 - (tagBox.visible ? tagBox.width + root.inset : 0))
    elide: Text.ElideRight
    text: root.text
    style: "menu"
    // No halo: between the letters the reference is as dark as the glass
    // (main-menu SETTINGS, selected and not), and a halo closes those gaps.
    bloom: false
    color: !root.enabled ? Tokens.color.redDark : root.framed || root.hovered ? Tokens.color.cyan : Tokens.color.redMenu
  }

  // The hatched chip: full inner height, just past the middle of the frame,
  // or after a label that reaches past that; left out where it would run
  // into the glyph block or the tag.
  Rectangle {
    id: chip

    readonly property real edge: Nc.px(Tokens.shape.strokeStrong * 2)
    readonly property real dash: Nc.px(Tokens.shape.strokeStrong * 2)
    readonly property real pitch: Nc.px(Tokens.shape.chamfer.sm)

    x: Math.max(root.chipHome, Nc.snap(label.x + label.width + root.inset))
    y: root.line
    width: Nc.px(Tokens.shape.rowPitch + Tokens.shape.chamfer.sm + Tokens.shape.stroke)
    height: parent.height - root.line * 2
    visible: root.framed && chip.x + chip.width <= root.chipEnd
    color: Tokens.color.cyan

    Rectangle {
      id: well

      anchors.fill: parent
      anchors.margins: chip.edge
      color: Tokens.color.bgAlt
      clip: true

      Repeater {
        model: Math.ceil(well.height / chip.pitch) * Math.ceil(well.width / chip.pitch + 1)

        Rectangle {
          required property int index
          readonly property int perRow: Math.ceil(well.width / chip.pitch + 1)
          readonly property int row: Math.floor(index / perRow)

          x: (index % perRow) * chip.pitch - (row % 2) * chip.pitch / 2
          y: row * chip.pitch + Nc.line(Tokens.shape.stroke)
          width: chip.dash
          height: Nc.line(Tokens.shape.strokeStrong)
          rotation: -45
          antialiasing: true
          color: Tokens.color.cyanDim
        }
      }

      Rectangle {
        anchors.centerIn: parent
        width: Nc.px(Tokens.shape.chamfer.lg)
        height: Nc.px(Tokens.shape.chamfer.sm - Tokens.shape.stroke)
        color: Tokens.color.bgAlt
        border.color: Tokens.color.cyan
        border.width: Nc.line(Tokens.shape.strokeStrong)
      }
    }
  }

  NcMicro {
    id: glyphs

    anchors.right: parent.right
    anchors.rightMargin: root.inset
    anchors.verticalCenter: parent.verticalCenter
    visible: root.framed && chip.visible && !tagBox.visible
    seed: root.text
    lines: 2
    chars: 8
    bars: 6
    color: Tokens.color.cyanDim
  }

  // The tag: a solid cyan block with dark caps, as the ON half of a toggle.
  NcCutRect {
    id: tagBox

    anchors.right: parent.right
    anchors.rightMargin: root.inset
    anchors.verticalCenter: parent.verticalCenter
    width: Nc.snap(tagText.implicitWidth + Nc.px(Tokens.shape.chamfer.md) * 2)
    height: Nc.snap(tagText.implicitHeight)
    visible: root.tag !== ""
    chamfer: Nc.px(Tokens.shape.chamfer.sm)
    fill: root.enabled ? Tokens.color.cyan : "transparent"
    outline: root.enabled ? Tokens.color.cyan : Tokens.color.redDark
    outlineWidth: Nc.line(Tokens.shape.stroke)

    NcLabel {
      id: tagText

      anchors.centerIn: parent
      text: root.tag.toUpperCase()
      style: "rowSub"
      bloom: false
      color: root.enabled ? Tokens.color.bg : Tokens.color.redDark
    }
  }
}
