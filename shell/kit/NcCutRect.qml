// Rectangle with 45-degree corner cuts: fill (solid or two-stop gradient), an
// outline that lies inside the item on whole device pixels, optional scanlines.
// Sizes are logical px: wrap canvas numbers in Nc.px().
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "cut.js" as Cut

Item {
  id: root

  // Corner cuts. Only the bottom-right corner is cut unless set otherwise.
  property real chamfer: Nc.px(Tokens.shape.chamfer.md)
  property real topLeft: 0
  property real topRight: 0
  property real bottomRight: chamfer
  property real bottomLeft: 0

  property color fill: "transparent"
  // A second stop makes the fill a gradient, left to right unless fillVertical.
  property color fillEnd: fill
  property bool fillVertical: false

  property color outline: Tokens.color.red
  // 0 draws no outline.
  property real outlineWidth: Nc.line(Tokens.shape.stroke)

  // A raised tab at the left of the top edge: the rest of the edge sits tabDepth lower.
  property real tabWidth: 0
  property real tabDepth: 0

  // A shallow notch in the middle of the left edge.
  property real notchLength: 0
  property real notchDepth: 0

  // Scanline overlay over the fill, clipped to the cut shape.
  property bool scan: false

  // Effects switch, taken from the nearest ancestor that has one.
  property bool fx: Nc.fxOf(root)
  // The soft halo of a bright outline: on for bright colours while effects
  // are on.
  property bool bloom: fx && outlineWidth > 0 && Nc.lit(outline)

  readonly property bool filled: fill.a > 0 || fillEnd.a > 0
  readonly property var fillPoints: Cut.points(width, height, topLeft, topRight, bottomRight, bottomLeft, 0, tabWidth, tabDepth, notchLength, notchDepth)
  readonly property var innerPoints: Cut.points(width, height, topLeft, topRight, bottomRight, bottomLeft, outlineWidth, tabWidth, tabDepth, notchLength, notchDepth)

  Shape {
    anchors.fill: parent
    visible: root.filled
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeWidth: -1
      strokeColor: "transparent"
      fillGradient: LinearGradient {
        x1: 0
        y1: 0
        x2: root.fillVertical ? 0 : root.width
        y2: root.fillVertical ? root.height : 0
        GradientStop { position: 0; color: root.fill }
        GradientStop { position: 1; color: root.fillEnd }
      }
      startX: root.fillPoints[0].x
      startY: root.fillPoints[0].y
      PathPolyline { path: root.fillPoints }
    }
  }

  Loader {
    anchors.fill: parent
    active: root.scan
    sourceComponent: NcScan {
      topLeft: root.topLeft
      topRight: root.topRight
      bottomRight: root.bottomRight
      bottomLeft: root.bottomLeft
      inset: root.outlineWidth
    }
  }

  Loader {
    anchors.fill: parent
    z: 1
    active: root.bloom
    sourceComponent: NcGlow {
      target: edge
      color: root.outline
      soft: true
    }
  }

  Shape {
    id: edge

    anchors.fill: parent
    // Above the children: a lip fill or scanlines never cover the outline.
    z: 1
    visible: root.outlineWidth > 0 && root.outline.a > 0
    preferredRendererType: Shape.CurveRenderer

    // The line is the band between the item's edge and the same shape inset
    // by the line width, filled: a filled band covers its pixels whole, where
    // a stroke of two or more pixels comes out a few percent short of its colour.
    ShapePath {
      strokeWidth: -1
      strokeColor: "transparent"
      fillColor: root.outline
      fillRule: ShapePath.OddEvenFill
      startX: root.fillPoints[0].x
      startY: root.fillPoints[0].y
      PathPolyline { path: root.fillPoints }
      PathMove { x: root.innerPoints[0].x; y: root.innerPoints[0].y }
      PathPolyline { path: root.innerPoints }
    }
  }
}
