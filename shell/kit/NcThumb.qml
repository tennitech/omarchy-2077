// A picture in a frame: a wallpaper or a screenshot, filling the frame and
// cut to it, with bracket corners that turn cyan with the focus look. Click,
// Enter or Space fire activated().
import QtQuick
import qs.Commons as Commons

NcControl {
  id: root

  // URL of the picture; empty shows the frame alone.
  property url source

  readonly property bool lit: look === "focus" || look === "pressed" || look === "selected"
  readonly property real inset: Nc.line(Tokens.shape.strokeStrong)

  implicitWidth: Nc.px(Tokens.shape.thumb.width)
  implicitHeight: Nc.px(Tokens.shape.thumb.height)

  NcCutRect {
    anchors.fill: parent
    chamfer: 0
    fill: Tokens.color.field
    fillEnd: Tokens.color.fieldAlt
    outline: root.lit ? Tokens.color.cyan : root.hovered ? Tokens.color.red : Tokens.color.redDark
    outlineWidth: Nc.line(Tokens.shape.stroke)
  }

  Image {
    x: root.inset * 2
    y: root.inset * 2
    width: root.width - root.inset * 4
    height: root.height - root.inset * 4
    source: root.source
    fillMode: Image.PreserveAspectCrop
    clip: true
    asynchronous: true
    sourceSize: Qt.size(Math.ceil(width * Nc.dpr), Math.ceil(height * Nc.dpr))
    // Disabled, the frame is shown alone.
    visible: root.enabled
  }

  NcBrackets {
    anchors.fill: parent
    color: root.lit ? Tokens.color.cyan : root.hovered ? Tokens.color.redHot : Tokens.color.red
    visible: root.enabled

    Behavior on color { ColorAnimation { duration: Commons.Style.duration(Tokens.motion.fast) } }
  }
}
