// Tile: an inventory-style slot. Outlined, cut bottom-right, with a bracket
// at each corner, an icon in the middle and an optional caption inside the
// bottom edge. Selected it turns cyan and the cut corner is filled. An
// `image` (an application's own icon) is drawn as it is, not tinted.
import QtQuick
import QtQuick.Shapes
import qs.Commons as Commons

NcControl {
  id: root

  property url icon
  // A full-colour picture in place of the icon (an app icon), not tinted.
  property url image
  property string text: ""
  // Small count or level at the top right: "x2".
  property string badge: ""

  readonly property bool marked: look === "focus" || look === "pressed"
  readonly property bool lit: enabled && (selected || marked)
  readonly property real cut: Nc.px(Tokens.shape.chamfer.lg + Tokens.shape.chamfer.md)
  readonly property real pad: Nc.px(Tokens.shape.chamfer.sm)
  readonly property color line: !enabled ? Tokens.color.panelRed1 : lit ? Tokens.color.cyan : hovered ? Tokens.color.red : Tokens.color.redDark
  readonly property color ink: !enabled ? Tokens.color.redDark : lit ? Tokens.color.cyan : hovered ? Tokens.color.redHot : Tokens.color.red

  implicitWidth: Nc.px(Tokens.shape.rowPitch * 2 + Tokens.shape.chamfer.field)
  implicitHeight: Nc.px(Tokens.shape.rowPitch * 2 + Tokens.shape.chamfer.sm - Tokens.shape.stroke)

  NcGlow {
    anchors.fill: plate
    target: plate
    color: Tokens.color.cyan
    active: root.fx && root.marked
  }

  NcCutRect {
    id: plate

    anchors.fill: parent
    chamfer: root.cut
    fill: !root.enabled ? Tokens.color.bg : root.pressed ? Tokens.color.cyanFaint : root.selected ? Tokens.color.glassRed : root.hovered ? Tokens.color.redFaint : Tokens.color.panelRed1
    fillEnd: root.enabled && !root.pressed && !root.hovered ? Tokens.color.field : fill
    fillVertical: true
    outline: root.line
    outlineWidth: Nc.line(root.marked ? Tokens.shape.strokeStrong : Tokens.shape.stroke)
    scan: root.fx && root.enabled

    Behavior on fill { ColorAnimation { duration: Commons.Style.duration(Tokens.motion.fast) } }
  }

  // Selected: the cut corner is filled in.
  Shape {
    id: corner

    readonly property real side: root.cut - Nc.px(Tokens.shape.strokeStrong * 2)

    anchors.right: parent.right
    anchors.bottom: parent.bottom
    width: side
    height: side
    visible: root.lit
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeWidth: -1
      fillColor: Tokens.color.cyan
      startX: corner.side; startY: 0
      PathLine { x: corner.side; y: corner.side }
      PathLine { x: 0; y: corner.side }
      PathLine { x: corner.side; y: 0 }
    }
  }

  NcBrackets {
    anchors.fill: parent
    color: !root.enabled ? Tokens.color.redDark : root.lit ? Tokens.color.cyan : Tokens.color.red
    arm: Nc.px(Tokens.shape.bracket.arm + Tokens.shape.strokeStrong)
    thickness: Nc.line(Tokens.shape.bracket.thickness + Tokens.shape.stroke)
  }

  NcIcon {
    anchors.centerIn: parent
    anchors.verticalCenterOffset: caption.visible ? -caption.height / 2 : 0
    visible: root.icon.toString() !== ""
    source: root.icon
    color: root.ink
    size: Nc.px(Tokens.shape.controlHeight)
  }

  Image {
    anchors.centerIn: parent
    anchors.verticalCenterOffset: caption.visible ? -caption.height / 2 : 0
    width: Nc.px(Tokens.shape.controlHeight)
    height: width
    // A disabled slot is empty, as the reference's empty slots are.
    visible: root.enabled && root.image.toString() !== "" && root.icon.toString() === ""
    source: root.image
    sourceSize.width: Math.round(width * Nc.dpr)
    sourceSize.height: Math.round(height * Nc.dpr)
    fillMode: Image.PreserveAspectFit
    asynchronous: true
    smooth: true
  }

  NcLabel {
    id: caption

    x: root.pad * 2
    anchors.bottom: parent.bottom
    anchors.bottomMargin: root.pad
    width: parent.width - x - root.cut
    visible: root.text !== ""
    text: root.text
    style: "bodyMin"
    elide: Text.ElideRight
    color: root.ink
  }

  NcLabel {
    anchors.right: parent.right
    anchors.rightMargin: root.pad * 2
    y: root.pad
    visible: root.badge !== ""
    text: root.badge
    style: "bodySm"
    color: !root.enabled ? Tokens.color.redDark : root.lit ? Tokens.color.cyan : Tokens.color.gold
  }
}
