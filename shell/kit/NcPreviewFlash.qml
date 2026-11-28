// Preview flash: a dialog or toast shows its finished state for one frame,
// vanishes, then builds (DESIGN.md section 6; reference/motion/index.md:
// dialog 10774, toast 25942). It draws nothing itself: bind the finished
// look to `on` and start the build from finished(). With animations off it
// does not flash and finished() comes at once.
import QtQuick
import qs.Commons as Commons

Item {
  id: root

  // Frames the finished state is shown for.
  property int frames: Tokens.motion.dialog.previewFlashFrames

  readonly property bool on: track.on
  readonly property bool running: flash.running

  signal finished()

  function play() {
    flash.stop()
    track.on = false
    if (Commons.Style.duration(Tokens.motion.frameMs * frames) > 0) flash.start()
    else root.finished()
  }

  function stop() {
    flash.stop()
    track.on = false
  }

  QtObject {
    id: track

    property bool on: false
  }

  SequentialAnimation {
    id: flash

    PropertyAction { target: track; property: "on"; value: true }
    PauseAnimation { duration: Commons.Style.duration(Tokens.motion.frameMs * root.frames) }
    PropertyAction { target: track; property: "on"; value: false }
    ScriptAction { script: root.finished() }
  }
}
