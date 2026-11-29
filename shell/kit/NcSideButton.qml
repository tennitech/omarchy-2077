// Side button: a wider outline button with a lip on the left, a raised tab on
// the top edge, an optional icon before the label and a key chip at the right.
import QtQuick
import qs.Commons as Commons

NcControl {
  id: root

  property string text: ""
  property string keyLabel: ""
  property url icon

  readonly property bool marked: look === "focus" || look === "pressed" || (selected && enabled)
  readonly property bool hasIcon: icon.toString() !== ""
  readonly property real lip: Nc.px(Tokens.shape.chamfer.sm + Tokens.shape.strokeStrong)
  readonly property real pad: Nc.px(Tokens.shape.chamfer.md + Tokens.shape.stroke)
  readonly property color ink: !enabled ? Tokens.color.cyanFaint : pressed ? Tokens.color.cyanHot : hovered || marked ? Tokens.color.cyan : Tokens.color.cyanSoft

  implicitWidth: Nc.snap(lip + pad * 3 + content.implicitWidth + (chip.visible ? chip.width + pad * 2 : 0))
  // 45 tall in the reference, 49 with the raised tab (graphics 1491,466).
  implicitHeight: Nc.px(Tokens.shape.rowPitch + Tokens.shape.strokeStrong)

  NcGlow {
    anchors.fill: plate
    target: plate
    color: Tokens.color.cyan
    active: root.fx && root.marked
  }

  NcFrame {
    id: plate

    anchors.fill: parent
    chamfer: Nc.px(Tokens.shape.chamfer.md + Tokens.shape.strokeStrong)
    tabWidth: Nc.px(Tokens.shape.rowPitch + Tokens.shape.chamfer.lg + Tokens.shape.chamfer.sm)
    tabDepth: Nc.px(Tokens.shape.strokeStrong * 2)
    doubleGap: root.lip
    notchLength: Nc.px(Tokens.shape.chamfer.md * 2)
    notchDepth: Nc.px(Tokens.shape.strokeStrong)
    fill: !root.enabled ? Tokens.color.bg : root.pressed ? Tokens.color.cyanFaint : root.hovered ? Tokens.color.bgViolet : Tokens.color.field
    fillEnd: root.enabled && !root.pressed ? Tokens.color.fieldAlt : fill
    lipFill: root.marked ? Tokens.color.cyanFaint : "transparent"
    outline: !root.enabled ? Tokens.color.panelRed1 : root.marked ? Tokens.color.cyan : root.hovered ? Tokens.color.red : Tokens.color.redDark
    outlineWidth: Nc.line(root.marked ? Tokens.shape.strokeStrong : Tokens.shape.stroke)

    Behavior on outline { ColorAnimation { duration: Commons.Style.duration(Tokens.motion.fast) } }
  }

  Row {
    id: content

    // Centred between the lip and the key chip (graphics 1519..1692 and
    // 1529..1681, both about x 1605); from the lip when there is no chip.
    readonly property real from: root.lip + root.pad * 2
    x: chip.visible ? Math.max(root.lip + root.pad, Nc.snap((from + chip.x - root.pad - width) / 2)) : from
    y: Nc.snap((parent.height - height) / 2)
    spacing: root.pad

    NcIcon {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.hasIcon
      source: root.icon
      color: root.ink
    }

    NcLabel {
      anchors.verticalCenter: parent.verticalCenter
      anchors.verticalCenterOffset: Nc.px(Tokens.shape.stroke)
      text: root.text
      style: "label"
      color: root.ink
    }
  }

  NcKeyChip {
    id: chip

    anchors.right: parent.right
    anchors.rightMargin: root.pad + Nc.px(Tokens.shape.stroke * 3)
    y: content.y + Nc.snap((content.height - height) / 2)
    visible: root.keyLabel !== ""
    label: root.keyLabel
    color: root.enabled ? Tokens.color.cyan : Tokens.color.cyanFaint
    pressed: root.pressed
  }
}
