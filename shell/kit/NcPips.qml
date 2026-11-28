// A row of cells for a count of things and the one that is current, as the
// meter under a hub stat (inventory LEVEL: a dim block x 105..113 running into
// a bright one 114..121, y 62..65, then short ticks every 16px). Each cell is
// `pitch` wide: a filled cell is a dim block, so neighbouring ones run into
// one bar; the current cell is bright and lit; an empty cell is a tick.
pragma ComponentBehavior: Bound
import QtQuick

Item {
  id: root

  // One entry per cell: 0 empty, 1 filled, 2 current.
  property var model: []
  // The current cell, and its light.
  property color color: Tokens.color.cyan
  // Filled cells and ticks.
  property color dimColor: Tokens.color.cyanDim
  property real pitch: Nc.px(Tokens.shape.hubBar.pip.pitch)
  property real cellHeight: Nc.px(Tokens.shape.hubBar.pip.height)
  property real tickHeight: Nc.px(Tokens.shape.hubBar.pip.tick)
  // Effects switch, taken from the nearest ancestor that has one.
  property bool fx: Nc.fxOf(root)

  readonly property int count: model ? model.length : 0

  implicitWidth: count * pitch
  implicitHeight: cellHeight

  Repeater {
    model: root.count

    Item {
      id: cell

      required property int index
      readonly property int level: Number(root.model[index]) || 0

      x: index * root.pitch
      width: root.pitch
      height: root.cellHeight

      NcGlow {
        anchors.fill: block
        target: block
        color: root.color
        active: root.fx && cell.level === 2
      }

      Rectangle {
        id: block

        anchors.fill: parent
        visible: cell.level > 0
        color: cell.level === 2 ? root.color : root.dimColor
      }

      Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        visible: cell.level === 0
        width: Nc.line(Tokens.shape.stroke)
        height: root.tickHeight
        color: root.dimColor
      }
    }
  }
}
