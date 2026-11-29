// Block-cursor reveal: a label uncovered left to right by a solid block that
// runs ahead of the characters, not a plain type-on (DESIGN.md section 6;
// reference/motion/index.md 10a, the toast label 25986 to 26003). One line
// of text. The toast build may run past Tokens.motion.maxMs because it never
// blocks input (index decision b); this part is 300 ms. With animations off,
// or at rest, the whole label shows and there is no block.
import QtQuick
import qs.Commons as Commons

Item {
  id: root

  property string text: ""
  property string style: "body"
  property color color: Tokens.color.red
  // The block; the label's colour unless set.
  property color blockColor: color
  property bool fx: Nc.fxOf(root)
  property int duration: Tokens.motion.toast.blockRevealMs

  readonly property bool running: reveal.running

  signal finished()

  function play() {
    reveal.stop()
    track.progress = 1
    if (Commons.Style.duration(duration) > 0) reveal.start()
    else root.finished()
  }

  function stop() {
    reveal.stop()
    track.progress = 1
  }

  implicitWidth: label.implicitWidth
  implicitHeight: label.implicitHeight
  baselineOffset: label.baselineOffset

  QtObject {
    id: track

    // Share of the label uncovered.
    property real progress: 1
  }

  Item {
    id: shown

    width: track.progress >= 1 ? root.width : Nc.snap(root.width * track.progress)
    height: root.height
    // Only while revealing: at rest the label's halo is not cut.
    clip: track.progress < 1

    NcLabel {
      id: label

      width: root.width
      text: root.text
      style: root.style
      color: root.color
      fx: root.fx
    }
  }

  // About one capital wide, running just ahead of the uncovered part.
  Rectangle {
    x: shown.width
    width: Nc.snap(label.capHeight)
    height: root.height
    visible: root.running && track.progress < 1
    color: root.blockColor
  }

  SequentialAnimation {
    id: reveal

    PropertyAction { target: track; property: "progress"; value: 0 }
    NumberAnimation { target: track; property: "progress"; to: 1; duration: Commons.Style.duration(root.duration) }
    ScriptAction { script: root.finished() }
  }
}
