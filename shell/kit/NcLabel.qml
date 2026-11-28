// All kit text. `style` names an entry of Tokens.type (DESIGN.md section 3),
// which sets family, size, weight, capitals, tracking and, where the style
// has one, the distance between lines.
import QtQuick

Item {
  id: root

  property string text: ""
  property string style: "body"
  property color color: Tokens.color.red
  // Effects switch, taken from the nearest ancestor that has one.
  property bool fx: Nc.fxOf(root)
  // The wide light of a lit control, in glowColor.
  property bool glow: false
  property color glowColor: color
  // The soft halo of bright text, in its own colour: on for bright colours
  // while effects are on.
  property bool bloom: fx && Nc.lit(color)
  // Inside a sheared NcTilt the glyphs are drawn as outlines, which stay
  // smooth under the shear; level text keeps hinted native glyphs.
  property bool sheared: Nc.shearOf(root)
  property int horizontalAlignment: Text.AlignLeft
  property int elide: Text.ElideNone
  property int wrapMode: Text.NoWrap
  property real lineHeight: 1

  readonly property var spec: Tokens.type[style] || Tokens.type.body
  // Body text never goes below the minimum size on the panel (device pixels);
  // styles smaller than that keep their own size as the floor.
  readonly property int pixelSize: Math.max(Math.ceil(Math.min(spec.px, Tokens.type.bodyMin.px) / Nc.dpr), Math.round(spec.px * Nc.s))
  readonly property real paintedWidth: label.contentWidth
  // Height of this style's capitals, for placing something against their top.
  readonly property real capHeight: caps.tightBoundingRect.height

  // Whole device pixels, so what is laid out after a label stays on the grid.
  implicitWidth: Math.ceil(label.implicitWidth * Nc.dpr) / Nc.dpr
  implicitHeight: Math.ceil(label.implicitHeight * Nc.dpr) / Nc.dpr
  baselineOffset: label.baselineOffset

  TextMetrics {
    id: caps

    font: label.font
    text: "H"
  }

  NcGlow {
    anchors.fill: label
    target: label
    color: root.glow ? root.glowColor : root.color
    soft: !root.glow
    active: root.glow || root.bloom
  }

  Text {
    id: label

    anchors.fill: parent
    text: root.text
    textFormat: Text.PlainText
    renderType: root.sheared ? Text.QtRendering : Text.NativeRendering
    color: root.color
    font.family: root.spec.family
    font.pixelSize: root.pixelSize
    font.weight: root.spec.weight
    font.capitalization: root.spec.caps ? Font.AllUppercase : Font.MixedCase
    font.letterSpacing: root.spec.tracking * root.pixelSize
    horizontalAlignment: root.horizontalAlignment
    elide: root.elide
    wrapMode: root.wrapMode
    lineHeightMode: root.spec.line > 0 ? Text.FixedHeight : Text.ProportionalHeight
    lineHeight: root.spec.line > 0 ? Math.round(root.spec.line * Nc.s * root.lineHeight) : root.lineHeight
  }
}
