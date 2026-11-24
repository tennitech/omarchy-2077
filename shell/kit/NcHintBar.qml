// Footer hints: a row of [chip] Label pairs. Anchor its right edge; it grows
// to the left. Each model entry is { key, label } or { icon, label }.
pragma ComponentBehavior: Bound
import QtQuick

Row {
  id: root

  property var model: []
  property bool fx: Nc.fxOf(root)
  // One of Tokens.shape.lens: each hint is sloped and moved the way the
  // curved screen has it there. None keeps the bar flat.
  property var lens: null

  signal triggered(int index)

  spacing: Nc.px(Tokens.shape.keyChip.size - Tokens.shape.chamfer.sm - Tokens.shape.stroke)

  Repeater {
    model: root.model

    NcTilt {
      id: bent

      required property var modelData
      required property int index

      lens: root.lens
      group: root
      fx: root.fx

      NcControl {
        id: hint

        implicitWidth: pair.implicitWidth
        implicitHeight: pair.implicitHeight
        enabled: root.enabled && bent.modelData.enabled !== false
        activeFocusOnTab: false
        fx: root.fx
        onActivated: root.triggered(bent.index)

        Row {
          id: pair

          spacing: Nc.px(Tokens.shape.strokeStrong)

          NcKeyChip {
            anchors.verticalCenter: parent.verticalCenter
            label: bent.modelData.key || ""
            icon: bent.modelData.icon || ""
            color: hint.enabled ? Tokens.color.cyan : Tokens.color.cyanDim
            pressed: hint.pressed
          }

          NcLabel {
            anchors.verticalCenter: parent.verticalCenter
            text: bent.modelData.label || ""
            style: "hint"
            color: !hint.enabled ? Tokens.color.redDark : hint.hovered || hint.focused ? Tokens.color.cyan : Tokens.color.red
            glow: root.fx && (hint.hovered || hint.focused)
          }
        }
      }
    }
  }
}
