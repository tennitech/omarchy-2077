// List row: a framed row with a raised tab, an edge bar on the left, a title,
// an optional subtitle under it, an icon before them and a tag at the right.
// Selected it fills red and the title turns cyan.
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
  readonly property real bar: Nc.px(Tokens.shape.selectedEdgeBar)
  readonly property real pad: Nc.px(Tokens.shape.chamfer.lg)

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

  Rectangle {
    x: plate.outlineWidth + Nc.line(Tokens.shape.strokeStrong)
    y: plate.tabDepth + x
    width: root.bar
    height: parent.height - y - x
    visible: root.enabled && (root.selected || root.marked)
    color: root.marked ? Tokens.color.cyan : Tokens.color.redHot
  }

  NcIcon {
    id: glyph

    x: root.bar + root.pad
    y: Nc.snap((parent.height + plate.tabDepth - height) / 2)
    visible: root.hasIcon
    source: root.icon
    color: !root.enabled ? Tokens.color.redDark : root.lit ? Tokens.color.cyan : Tokens.color.red
  }

  Column {
    id: lines

    x: root.bar + root.pad + (root.hasIcon ? glyph.width + root.pad : 0)
    y: Nc.snap((parent.height + plate.tabDepth - height) / 2)
    width: parent.width - x - root.pad - (badge.visible ? badge.width + root.pad : 0)

    NcLabel {
      width: parent.width
      text: root.text
      style: "tab"
      elide: Text.ElideRight
      color: !root.enabled ? Tokens.color.redDark : root.lit ? Tokens.color.cyan : root.hovered ? Tokens.color.redHot : Tokens.color.red
    }

    NcLabel {
      width: parent.width
      visible: root.subtitle !== ""
      text: root.subtitle
      style: "bodySm"
      elide: Text.ElideRight
      color: !root.enabled ? Tokens.color.redDark : root.lit ? Tokens.color.gold : Tokens.color.redMid
    }
  }

  Rectangle {
    id: badge

    anchors.right: parent.right
    anchors.rightMargin: root.pad
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Nc.px(Tokens.shape.chamfer.md)
    width: Nc.snap(badgeText.implicitWidth + Nc.px(Tokens.shape.chamfer.sm) * 2)
    height: Nc.snap(badgeText.implicitHeight + Nc.px(Tokens.shape.strokeStrong))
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
