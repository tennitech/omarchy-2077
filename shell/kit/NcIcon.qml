// An SVG drawn in one token colour, whatever colours the file uses.
import QtQuick
import QtQuick.Effects

Item {
  id: root

  property url source
  property color color: Tokens.color.red
  property real size: Nc.px(Tokens.shape.iconSize)
  // Effects switch, taken from the nearest ancestor that has one.
  property bool fx: Nc.fxOf(root)

  implicitWidth: size
  implicitHeight: size

  Image {
    id: image

    anchors.fill: parent
    visible: false
    source: root.source
    sourceSize: Qt.size(Math.ceil(width * Nc.dpr), Math.ceil(height * Nc.dpr))
    fillMode: Image.PreserveAspectFit
  }

  NcGlow {
    anchors.fill: image
    target: image
    color: root.color
    soft: true
    active: root.fx && Nc.lit(root.color)
  }

  MultiEffect {
    anchors.fill: image
    source: image
    contrast: -1
    brightness: 0.5
    colorization: 1
    colorizationColor: root.color
  }
}
