// The "+N" chip under a stack that shows only its first few items (the
// notification stack past its fourth card): a small cut box with the count
// in caps. Not an NcControl.
import QtQuick

Item {
  id: root

  // Items not shown.
  property int count: 0
  // Text in the box; "+" and the count unless set.
  property string text: "+" + count
  property color color: Tokens.color.cyan
  property color fill: Tokens.color.bg
  property bool fx: Nc.fxOf(root)

  implicitWidth: Nc.snap(label.implicitWidth + Nc.px(Tokens.shape.chamfer.md) * 2)
  implicitHeight: Nc.px(Tokens.shape.toast.chipH)

  NcCutRect {
    anchors.fill: parent
    chamfer: Nc.px(Tokens.shape.chamfer.sm)
    fill: root.fill
    outline: root.color
  }

  NcLabel {
    id: label

    anchors.centerIn: parent
    text: root.text
    style: "label"
    color: root.color
    fx: root.fx
  }
}
