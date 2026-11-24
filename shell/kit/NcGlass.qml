// The glass pane of a menu column: a tint over whatever is behind it, thinner
// across and towards the top and bottom, with lit scanlines in uneven streaks, a
// brighter line down each side and a little light spilled outside. With
// effects off it is a flat fill with an outline, on the same bounds.
import QtQuick

Item {
  id: root

  // Effects switch, taken from the nearest ancestor that has one.
  property bool fx: Nc.fxOf(root)
  // The light the glass adds.
  property color tint: Tokens.color.red
  // Fill and outline of the effects-off pane.
  property color fill: Tokens.color.glassRed
  property color outline: Tokens.color.panelRed2
  // Scales the tint: 1 is the kit default.
  property real strength: 1
  // Vertical offset of the scanlines in device px; animate it for drift.
  property real phase: 0

  readonly property real spill: Nc.px(Tokens.shape.glass.spill)

  NcCutRect {
    anchors.fill: parent
    visible: !root.fx
    chamfer: 0
    fill: root.fill
    outline: root.outline
    bloom: false
  }

  ShaderEffect {
    anchors.fill: parent
    anchors.leftMargin: -root.spill
    anchors.rightMargin: -root.spill
    visible: root.fx && root.width > 0 && root.height > 0

    readonly property vector2d pixelSize: Qt.vector2d(width * Nc.dpr, height * Nc.dpr)
    readonly property real spill: root.spill * Nc.dpr
    readonly property real period: Math.max(2, Math.round(Tokens.shape.scanline.period * Nc.s * Nc.dpr))
    readonly property real darkRows: Math.max(1, Math.round(period / Tokens.shape.scanline.period))
    readonly property real phase: root.phase
    readonly property color tint: root.tint
    readonly property real alpha: Tokens.shape.glass.alpha * root.strength
    readonly property real across: Tokens.shape.glass.across
    readonly property real riseFrom: Tokens.shape.glass.riseFrom
    readonly property real riseTo: Tokens.shape.glass.riseTo
    readonly property real fadeFrom: Tokens.shape.glass.fadeFrom
    readonly property real fadeTo: Tokens.shape.glass.fadeTo
    readonly property real lineAlpha: Tokens.shape.glass.lineAlpha
    readonly property real shade: Tokens.shape.glass.shade
    readonly property real streak: Tokens.shape.glass.streak
    readonly property real streakLength: Nc.px(Tokens.shape.glass.streakLength) * Nc.dpr
    readonly property real edge: Nc.line(Tokens.shape.glass.edge) * Nc.dpr
    readonly property real edgeAlpha: Tokens.shape.glass.edgeAlpha * root.strength
    readonly property real edgeAcross: Tokens.shape.glass.edgeAcross
    readonly property real spillAlpha: Tokens.shape.glass.spillAlpha * root.strength
    readonly property real noiseAlpha: Tokens.shape.scanline.grainAlpha

    fragmentShader: Qt.resolvedUrl("shaders/glass.frag.qsb")
  }
}
