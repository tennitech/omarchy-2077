// List row: a framed row with a raised tab, an edge bar on the left, a title
// at the top, an optional subtitle at the bottom, an icon before them and a
// tag at the right. Selected it fills red and the title turns cyan.
import QtQuick
import qs.Commons as Commons

NcControl {
  id: root

  property string text: ""
  property string subtitle: ""
  // Small outlined tag at the right end: "NEW".
  property string tag: ""
  property url icon

  readonly property bool marked: look === "focus" || look === "pressed"
  readonly property bool lit: enabled && (selected || marked)
  readonly property bool hasIcon: icon.toString() !== ""
  readonly property real bar: Nc.px(Tokens.shape.selectedEdgeBar + Tokens.shape.strokeStrong * 2)
  readonly property real pad: Nc.px(Tokens.shape.chamfer.lg)
  readonly property real edge: Nc.px(Tokens.shape.chamfer.sm)
  // The list's selection is on this row (not keyboard focus alone): its
  // arrival plays the fill flash.
  readonly property bool chosen: enabled && (selected || hasCursor)

  onChosenChanged: {
    if (root.chosen) flash.play()
    else flash.stop()
  }

  implicitWidth: Nc.px(Tokens.shape.controlWidth)
  implicitHeight: Nc.px(subtitle !== "" ? Tokens.shape.rowPitch + Tokens.shape.controlHeight - Tokens.shape.chamfer.md : Tokens.shape.rowPitch)

  NcGlow {
    anchors.fill: plate
    target: plate
    color: Tokens.color.cyan
    active: root.fx && root.marked
  }

  NcFrame {
    id: plate

    anchors.fill: parent
    tabWidth: Nc.px(Tokens.shape.rowPitch + Tokens.shape.chamfer.lg)
    tabDepth: Nc.px(Tokens.shape.strokeStrong * 2)
    scan: root.fx && root.lit
    fill: !root.enabled ? "transparent" : root.pressed ? Tokens.color.redDim : root.selected ? Tokens.color.redRow : root.hovered ? Tokens.color.redFaint : root.focused ? Tokens.color.panelRed1 : "transparent"
    outline: !root.enabled ? Tokens.color.panelRed1 : root.marked ? Tokens.color.cyan : root.selected || root.hovered ? Tokens.color.red : Tokens.color.redDark
    outlineWidth: Nc.line(root.marked ? Tokens.shape.strokeStrong : Tokens.shape.stroke)

    Behavior on fill { ColorAnimation { duration: Commons.Style.duration(Tokens.motion.fast) } }
  }

  // Over the plate, under the edge bar and the text; nothing is drawn at
  // rest. The settings-row flash (index 2d): full in one frame, then fades.
  NcFillFlash {
    id: flash

    anchors.fill: parent
    variant: "settings"
    chamfer: plate.chamfer
    tabWidth: plate.tabWidth
    tabDepth: plate.tabDepth
  }

  Rectangle {
    y: plate.tabDepth
    width: root.bar
    height: parent.height - y
    visible: root.enabled && (root.selected || root.marked)
    color: root.marked ? Tokens.color.cyan : Tokens.color.redHot
  }

  NcIcon {
    id: glyph

    x: root.bar + root.edge
    y: Nc.snap((parent.height + plate.tabDepth - height) / 2)
    visible: root.hasIcon
    source: root.icon
    size: Nc.px(root.subtitle !== "" ? Tokens.shape.rowPitch : Tokens.shape.iconSize)
    color: !root.enabled ? Tokens.color.redDark : root.lit ? Tokens.color.cyan : Tokens.color.red
  }

  // Title and subtitle sit on baselines near the top and bottom edges
  // (journal 354,306 and 353,351); a title alone is centred.
  Item {
    id: lines

    x: root.hasIcon ? glyph.x + glyph.width + Nc.px(Tokens.shape.rowPitch / 2) : root.bar + root.pad
    width: parent.width - x - root.pad
    height: parent.height

    NcLabel {
      id: title

      y: root.subtitle !== "" ? Nc.px(Tokens.shape.chamfer.lg + Tokens.shape.strokeStrong * 4) - baselineOffset : Nc.snap((parent.height + plate.tabDepth - height) / 2)
      width: parent.width - (badge.visible && root.subtitle === "" ? badge.width + root.pad : 0)
      text: root.text
      style: "label"
      elide: Text.ElideRight
      color: !root.enabled ? Tokens.color.redDark : root.marked || root.selected ? Tokens.color.cyan : root.hovered ? Tokens.color.redHot : Tokens.color.red
    }

    NcLabel {
      y: parent.height - Nc.px(Tokens.shape.chamfer.md - Tokens.shape.stroke) - baselineOffset
      width: parent.width - (badge.visible ? badge.width + root.pad : 0)
      visible: root.subtitle !== ""
      text: root.subtitle
      style: "rowSub"
      elide: Text.ElideRight
      color: !root.enabled ? Tokens.color.redDark : root.lit ? Tokens.color.gold : Tokens.color.redMid
    }
  }

  Rectangle {
    id: badge

    anchors.right: parent.right
    anchors.rightMargin: root.edge
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Nc.px(Tokens.shape.chamfer.md)
    width: Nc.snap(badgeText.implicitWidth + Nc.px(Tokens.shape.strokeStrong) * 2)
    height: Nc.snap(badgeText.implicitHeight + Nc.px(Tokens.shape.strokeStrong) * 2)
    visible: root.tag !== ""
    color: "transparent"
    border.color: root.enabled ? Tokens.color.gold : Tokens.color.redDark
    border.width: Nc.line(Tokens.shape.stroke)

    NcLabel {
      id: badgeText

      anchors.centerIn: parent
      text: root.tag
      style: "bodyMin"
      color: root.enabled ? Tokens.color.gold : Tokens.color.redDark
    }
  }
}
