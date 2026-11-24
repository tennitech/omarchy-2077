// Key hint: a small rounded square with the key's glyph. With `icon` set it
// draws that icon instead of the box (the mouse variants): a little taller
// than the box and centred in a slot as wide as it is tall, as the mouse glyph
// is in the reference footers (graphics 1743..1763 in a slot 1736..1770).
// The key "ENTER" is a low chip with a return arrow in it (confirm-save 992,455).
import QtQuick

Item {
  id: root

  // The key's name: "1", "F1", "ESC".
  property string label: ""
  property url icon
  property color color: Tokens.color.cyan
  // Drawn filled, as while the key is held.
  property bool pressed: false
  property real size: Nc.px(Tokens.shape.keyChip.size)
  // Effects switch, taken from the nearest ancestor that has one.
  property bool fx: Nc.fxOf(root)

  readonly property bool drawn: icon.toString() !== ""
  readonly property bool enter: !drawn && label === "ENTER"
  readonly property real inset: Nc.px(Tokens.shape.keyChip.radius) + box.border.width

  implicitWidth: drawn ? mark.size : enter ? size : Math.max(size, Nc.snap(glyph.implicitWidth + inset * 2))
  implicitHeight: enter ? Nc.px(Tokens.shape.keyChip.low) : size

  NcGlow {
    anchors.fill: box
    target: box
    color: root.color
    soft: true
    active: root.fx && !root.drawn && Nc.lit(root.color)
  }

  Rectangle {
    id: box

    anchors.fill: parent
    visible: !root.drawn
    radius: Nc.px(Tokens.shape.keyChip.radius)
    color: root.pressed ? root.color : "transparent"
    border.color: root.color
    border.width: Nc.line(Tokens.shape.keyChip.stroke)
  }

  NcLabel {
    id: glyph

    anchors.centerIn: parent
    visible: !root.drawn && !root.enter
    text: root.label
    style: root.label.length > 2 ? "bodyMin" : root.label.length > 1 ? "bodySm" : "control"
    color: root.pressed ? Tokens.color.bg : root.color
  }

  NcIcon {
    id: mark

    anchors.centerIn: parent
    visible: root.drawn || root.enter
    source: root.enter ? Qt.resolvedUrl("icons/enter.svg") : root.icon
    color: root.enter && root.pressed ? Tokens.color.bg : root.color
    size: root.enter ? Nc.px(Tokens.shape.keyChip.mark) : root.size + Nc.px(Tokens.shape.strokeStrong * 2)
  }
}
