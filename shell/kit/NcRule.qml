// Horizontal rule: 1 or 2px, optionally bowed (a circular arc with the given
// sagitta), faded at the ends, notched at the ends, glowing.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "cut.js" as Cut

Item {
  id: root

  property color color: Tokens.color.red
  property real thickness: Nc.line(Tokens.shape.stroke)
  // Sagitta of the bow: positive sags at the centre, negative rises.
  property real sag: 0
  // Share of the length, 0 to 0.5, that fades out at each end.
  property real fade: 0
  // Short thicker blocks under both ends.
  property bool notches: false
  property real notchLength: Nc.px(Nc.ruleNotch)
  property bool glow: false

  readonly property var bandPoints: Cut.band(width, thickness, sag, Nc.px(Tokens.shape.chamfer.sm))
  readonly property color clear: Qt.rgba(color.r, color.g, color.b, 0)

  implicitHeight: thickness * (notches ? 3 : 1) + Math.abs(sag)

  NcGlow {
    anchors.fill: line
    target: line
    color: root.color
    active: root.glow
  }

  Item {
    id: line

    anchors.fill: parent

    Shape {
      anchors.fill: parent
      preferredRendererType: Shape.CurveRenderer

      ShapePath {
        strokeWidth: -1
        strokeColor: "transparent"
        fillGradient: LinearGradient {
          x1: 0
          y1: 0
          x2: root.width
          y2: 0
          GradientStop { position: 0; color: root.fade > 0 ? root.clear : root.color }
          GradientStop { position: Math.min(0.5, root.fade); color: root.color }
          GradientStop { position: 1 - Math.min(0.5, root.fade); color: root.color }
          GradientStop { position: 1; color: root.fade > 0 ? root.clear : root.color }
        }
        startX: root.bandPoints[0].x
        startY: root.bandPoints[0].y
        PathPolyline { path: root.bandPoints }
      }
    }

    Repeater {
      model: root.notches ? 2 : 0

      Rectangle {
        required property int index

        color: root.color
        x: index === 0 ? 0 : root.width - width
        y: root.sag < 0 ? -root.sag : 0
        width: root.notchLength
        height: root.thickness * 3
      }
    }
  }
}
