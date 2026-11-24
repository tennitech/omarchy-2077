// Scanlines and faint noise over a fill. Fills its parent; inside an NcCutRect
// (or with the corner cuts set by hand) it is clipped to the cut shape.
import QtQuick

Item {
  id: root

  // The FX-off path: nothing is drawn while false.
  property bool active: true
  // Scales the line alpha: 1 is the kit default.
  property real strength: 1
  // Dark rows in each period of Tokens.shape.scanline.period rows: 1 leaves
  // thin dark lines, period - 1 leaves thin lit lines (the glass column).
  property int rows: 1
  // Scales the noise alpha, independently of the lines.
  property real grain: 1
  // Vertical offset of the lines in device px; animate it for drift.
  property real phase: 0
  // What the lines darken towards.
  property color lineColor: Tokens.color.bgDeep

  readonly property var host: parent
  property real topLeft: host && host.topLeft !== undefined ? host.topLeft : 0
  property real topRight: host && host.topRight !== undefined ? host.topRight : 0
  property real bottomRight: host && host.bottomRight !== undefined ? host.bottomRight : 0
  property real bottomLeft: host && host.bottomLeft !== undefined ? host.bottomLeft : 0

  // Kept clear on every side, so the lines never cross the host's outline.
  property real inset: host && host.outlineWidth !== undefined ? host.outlineWidth : 0

  function cut(c) {
    return c > 0 ? Math.max(0, c - inset * (2 - Math.SQRT2)) * Nc.dpr : 0
  }

  anchors.fill: parent

  ShaderEffect {
    anchors.fill: parent
    anchors.margins: root.inset
    visible: root.active && width > 0 && height > 0

    readonly property vector2d pixelSize: Qt.vector2d(width * Nc.dpr, height * Nc.dpr)
    readonly property real period: Math.max(2, Math.round(Tokens.shape.scanline.period * Nc.s * Nc.dpr))
    readonly property real lineAlpha: Tokens.shape.scanline.alpha * root.strength
    readonly property real noiseAlpha: Tokens.shape.scanline.grainAlpha * root.grain
    readonly property real phase: root.phase
    readonly property real darkRows: Math.max(1, Math.min(period - 1, Math.round(root.rows * Nc.s * Nc.dpr)))
    readonly property color lineColor: root.lineColor
    readonly property vector4d cuts: Qt.vector4d(root.cut(root.topLeft), root.cut(root.topRight), root.cut(root.bottomRight), root.cut(root.bottomLeft))

    fragmentShader: Qt.resolvedUrl("shaders/scan.frag.qsb")
  }
}
