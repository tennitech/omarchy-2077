// A small picture in a frame: the portrait of a message's sender
// (incoming-call: the caller's picture), or an app's icon in a bracketed box
// (entering-a-new-area). With no picture it shows a glyph, else a letter.
// Not an NcControl.
import QtQuick
import QtQuick.Effects

Item {
  id: root

  // URL of the picture; empty, or one that fails to load, shows the glyph
  // or the letter.
  property url source
  // A photo fills the frame and is cut to it; an icon keeps its shape.
  property bool photo: false
  // A one-colour icon (a *-symbolic one), drawn in `color`.
  property bool mono: false
  property string glyph: ""
  property string glyphFamily: Tokens.font.family.mono
  property string letter: ""
  property color color: Tokens.color.red
  // "frame": a cut outline (a portrait); "brackets": corner marks (an icon box).
  property string frame: "frame"
  property color fill: Tokens.color.field
  property real size: Nc.px(Tokens.shape.toast.portrait)
  property bool fx: Nc.fxOf(root)

  readonly property int status: picture.status
  readonly property bool pictured: picture.status === Image.Ready && root.source.toString() !== ""
  readonly property real inset: Nc.line(Tokens.shape.strokeStrong) * 2

  implicitWidth: size
  implicitHeight: size

  NcCutRect {
    anchors.fill: parent
    visible: root.frame === "frame"
    chamfer: Nc.px(Tokens.shape.chamfer.sm)
    fill: root.fill
    outline: root.color
  }

  NcBrackets {
    anchors.fill: parent
    visible: root.frame === "brackets"
    color: root.color
  }

  Image {
    id: picture

    x: root.inset
    y: root.inset
    width: root.width - root.inset * 2
    height: root.height - root.inset * 2
    visible: root.pictured && !root.mono
    source: root.source
    fillMode: root.photo ? Image.PreserveAspectCrop : Image.PreserveAspectFit
    clip: root.photo
    asynchronous: true
    sourceSize: Qt.size(Math.ceil(width * Nc.dpr), Math.ceil(height * Nc.dpr))
  }

  MultiEffect {
    anchors.fill: picture
    visible: root.pictured && root.mono
    source: picture
    brightness: 1
    colorization: 1
    colorizationColor: root.color
  }

  Text {
    anchors.centerIn: parent
    visible: !root.pictured && root.glyph !== ""
    text: root.glyph
    textFormat: Text.PlainText
    color: root.color
    font.family: root.glyphFamily
    font.pixelSize: Math.round(root.size / 2)
  }

  NcLabel {
    anchors.centerIn: parent
    visible: !root.pictured && root.glyph === "" && root.letter !== ""
    text: root.letter.substring(0, 1)
    style: "toastName"
    color: root.color
    fx: root.fx
  }
}
