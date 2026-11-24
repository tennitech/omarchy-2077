// Outline-only NcCutRect for cards and dialogs, with an optional second line
// parallel to one edge; on the left edge the strip between the two is the lip,
// which can take its own fill. The raised tab and the notch come from
// NcCutRect (tabWidth, tabDepth, notchLength, notchDepth).
pragma ComponentBehavior: Bound

import QtQuick

NcCutRect {
  id: root

  // Distance of the second line from the edge; 0 draws none.
  property real doubleGap: 0
  // "left", "right", "top" or "bottom".
  property string doubleEdge: "left"
  property real doubleWidth: outlineWidth
  // Lines drawn at the gap, one doubleWidth apart: 2 gives the paired line
  // of a list header.
  property int doubleCount: 1
  // Fill of the lip: the strip between the left edge and its second line.
  property color lipFill: "transparent"

  readonly property bool doubleVertical: doubleEdge === "left" || doubleEdge === "right"
  readonly property real doubleStart: {
    var c = doubleEdge === "left" || doubleEdge === "top" ? topLeft : doubleEdge === "right" ? topRight : bottomLeft
    return Math.max(0, c - doubleGap)
  }
  readonly property real doubleEnd: {
    var c = doubleEdge === "left" ? bottomLeft : doubleEdge === "top" ? topRight : bottomRight
    return Math.max(0, c - doubleGap)
  }

  NcCutRect {
    visible: root.doubleGap > 0 && root.doubleEdge === "left" && root.lipFill.a > 0
    width: root.doubleGap
    height: root.height
    topLeft: root.topLeft
    bottomLeft: root.bottomLeft
    bottomRight: 0
    notchLength: root.notchLength
    notchDepth: root.notchDepth
    fill: root.lipFill
    outlineWidth: 0
  }

  Repeater {
    model: root.doubleGap > 0 ? root.doubleCount : 0

    Rectangle {
      required property int index
      // Offset of this line from the edge.
      readonly property real gap: root.doubleGap + index * root.doubleWidth * 2

      color: root.outline
      x: root.doubleVertical ? (root.doubleEdge === "left" ? gap : root.width - gap - width) : root.doubleStart
      y: root.doubleVertical ? root.doubleStart : (root.doubleEdge === "top" ? gap : root.height - gap - height)
      width: root.doubleVertical ? root.doubleWidth : root.width - root.doubleStart - root.doubleEnd
      height: root.doubleVertical ? root.height - root.doubleStart - root.doubleEnd : root.doubleWidth
    }
  }
}
