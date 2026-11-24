// Footer hints: a row of [chip] Label pairs. Anchor its right edge; it grows
// to the left. Each model entry is { key, label } or { icon, label }.
pragma ComponentBehavior: Bound
import QtQuick

Row {
  id: root

  property var model: []
  property bool fx: Nc.fxOf(root)

  signal triggered(int index)

  spacing: Nc.px(Tokens.shape.keyChip.size - Tokens.shape.chamfer.sm - Tokens.shape.stroke)

  Repeater {
    model: root.model

    NcControl {
      id: hint

      required property var modelData
      required property int index

      implicitWidth: pair.implicitWidth
      implicitHeight: pair.implicitHeight
      enabled: root.enabled && hint.modelData.enabled !== false
      activeFocusOnTab: false
      fx: root.fx
      onActivated: root.triggered(hint.index)

      Row {
        id: pair

        spacing: Nc.px(Tokens.shape.strokeStrong)

        NcKeyChip {
          anchors.verticalCenter: parent.verticalCenter
          label: hint.modelData.key || ""
          icon: hint.modelData.icon || ""
          color: hint.enabled ? Tokens.color.cyan : Tokens.color.cyanDim
          pressed: hint.pressed
        }

        NcLabel {
          anchors.verticalCenter: parent.verticalCenter
          text: hint.modelData.label || ""
          style: "hint"
          color: !hint.enabled ? Tokens.color.redDark : hint.hovered || hint.focused ? Tokens.color.cyan : Tokens.color.red
          glow: root.fx && (hint.hovered || hint.focused)
        }
      }
    }
  }
}
