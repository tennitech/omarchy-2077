// Blink: an element goes off for 2 frames (DESIGN.md section 6;
// reference/motion/index.md 10a: the toast label after its reveal, 26004 to
// 26005). Toasts only. It draws nothing itself: bind the element's opacity or
// visibility to `off` and call play(). With animations off it never goes off.
import QtQuick
import qs.Commons as Commons

Item {
  id: root

  // Frames the element stays off.
  property int frames: Tokens.motion.toast.blinkOffFrames

  readonly property bool off: track.off
  readonly property bool running: blink.running

  signal finished()

  function play() {
    blink.stop()
    track.off = false
    if (Commons.Style.duration(Tokens.motion.frameMs * frames) > 0) blink.start()
    else root.finished()
  }

  function stop() {
    blink.stop()
    track.off = false
  }

  QtObject {
    id: track

    property bool off: false
  }

  SequentialAnimation {
    id: blink

    PropertyAction { target: track; property: "off"; value: true }
    PauseAnimation { duration: Commons.Style.duration(Tokens.motion.frameMs * root.frames) }
    PropertyAction { target: track; property: "off"; value: false }
    ScriptAction { script: root.finished() }
  }
}
