// Four L-shaped corner marks around the item's bounds.
pragma ComponentBehavior: Bound
import QtQuick

Item {
  id: root

  property color color: Tokens.color.red
  property real arm: Nc.px(Tokens.shape.bracket.arm)
  property real thickness: Nc.line(Tokens.shape.bracket.thickness)

  Repeater {
    model: 4

    Item {
      id: corner

      required property int index
      readonly property bool atRight: index % 2 === 1
      readonly property bool atBottom: index > 1

      x: atRight ? root.width - width : 0
      y: atBottom ? root.height - height : 0
      width: root.arm
      height: root.arm

      Rectangle {
        color: root.color
        y: corner.atBottom ? parent.height - height : 0
        width: parent.width
        height: root.thickness
      }
      Rectangle {
        color: root.color
        x: corner.atRight ? parent.width - width : 0
        width: root.thickness
        height: parent.height
      }
    }
  }
}
