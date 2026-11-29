// Dialog unfold (DESIGN.md section 6; reference/motion/index.md 8a): a
// one-frame preview flash of the finished dialog, then the backdrop dims, the
// left accent bar grows down, the box widens from the left, the content
// fades in while it is still widening and the buttons fade in last. The
// reference takes 533 ms; this keeps its order and proportions scaled to
// Tokens.motion.maxMs (index decision b). Close: the backdrop lifts over
// 10 frames while the dialog fades over the last 6 of them.
//
// It draws nothing: it runs the parts' progress from 0 to 1 and the dialog
// binds to them (NcCard takes it as `unfold`; the backdrop and the button row
// bind `dim` and `buttons` themselves). It never touches `visible` or
// `enabled`, so the dialog takes focus and input from the first frame. At
// rest every part is 1, so a dialog that holds one looks as it does without
// it. With animations off open() and close() jump to the end.
pragma ComponentBehavior: Bound
import QtQuick
import qs.Commons as Commons

Item {
  id: root

  // 0 to 1: the backdrop's dimming, the left bar's height, the box's width
  // past the bar, the content's and the buttons' opacity.
  readonly property real dim: part.dim
  readonly property real bar: part.bar
  readonly property real widen: part.widen
  readonly property real content: part.content
  readonly property real buttons: part.buttons
  // 1 open, falling to 0 as it closes: the dialog's opacity.
  readonly property real fade: part.fade
  readonly property bool running: build.running || preview.running || closing.running

  signal opened()
  signal closed()

  // Scale from the reference's open to the cap, flash frame excluded: each
  // part's delay (from the flash frame) and length are multiplied by it.
  readonly property real stretch: (Tokens.motion.maxMs - flashMs) / (Tokens.motion.dialog.openMs - flashMs)
  readonly property real flashMs: Tokens.motion.frameMs * Tokens.motion.dialog.previewFlashFrames

  function open() {
    build.stop()
    closing.stop()
    part.set(1)
    if (Commons.Style.duration(Tokens.motion.maxMs) <= 0) {
      root.opened()
      return
    }
    // The finished dialog for one frame (all parts at 1), then the build.
    preview.play()
  }

  function close() {
    build.stop()
    preview.stop()
    closing.stop()
    if (Commons.Style.duration(Tokens.motion.dialog.closeMs) <= 0) {
      part.dim = 0
      part.fade = 0
      root.closed()
      return
    }
    closing.start()
  }

  QtObject {
    id: part

    property real dim: 1
    property real bar: 1
    property real widen: 1
    property real content: 1
    property real buttons: 1
    property real fade: 1

    function set(v: real) {
      dim = v
      bar = v
      widen = v
      content = v
      buttons = v
      fade = 1
    }
  }

  NcPreviewFlash {
    id: preview

    frames: Tokens.motion.dialog.previewFlashFrames
    onFinished: {
      part.set(0)
      build.start()
    }
  }

  // Fades are linear; the bar and the widening decelerate on the kit curve.
  ParallelAnimation {
    id: build

    onFinished: root.opened()

    // The backdrop starts on the frame after the flash (10775).
    SequentialAnimation {
      NumberAnimation { target: part; property: "dim"; to: 1; duration: Commons.Style.duration(Tokens.motion.dialog.backdropDimMs * root.stretch) }
    }
    SequentialAnimation {
      PauseAnimation { duration: Commons.Style.duration(Math.max(0, Tokens.motion.dialog.barDelayMs - root.flashMs) * root.stretch) }
      NumberAnimation { target: part; property: "bar"; to: 1; duration: Commons.Style.duration(Tokens.motion.dialog.barMs * root.stretch); easing.type: Easing.Bezier; easing.bezierCurve: Tokens.motion.ease.concat([1, 1]) }
    }
    SequentialAnimation {
      PauseAnimation { duration: Commons.Style.duration(Math.max(0, Tokens.motion.dialog.widenDelayMs - root.flashMs) * root.stretch) }
      NumberAnimation { target: part; property: "widen"; to: 1; duration: Commons.Style.duration(Tokens.motion.dialog.widenMs * root.stretch); easing.type: Easing.Bezier; easing.bezierCurve: Tokens.motion.ease.concat([1, 1]) }
    }
    SequentialAnimation {
      PauseAnimation { duration: Commons.Style.duration(Math.max(0, Tokens.motion.dialog.contentDelayMs - root.flashMs) * root.stretch) }
      NumberAnimation { target: part; property: "content"; to: 1; duration: Commons.Style.duration(Tokens.motion.dialog.contentFadeMs * root.stretch) }
    }
    SequentialAnimation {
      PauseAnimation { duration: Commons.Style.duration(Math.max(0, Tokens.motion.dialog.buttonDelayMs - root.flashMs) * root.stretch) }
      NumberAnimation { target: part; property: "buttons"; to: 1; duration: Commons.Style.duration(Tokens.motion.dialog.buttonFadeMs * root.stretch) }
    }
  }

  ParallelAnimation {
    id: closing

    onFinished: root.closed()

    NumberAnimation { target: part; property: "dim"; to: 0; duration: Commons.Style.duration(Tokens.motion.dialog.closeMs) }
    SequentialAnimation {
      PauseAnimation { duration: Commons.Style.duration(Tokens.motion.dialog.closeMs - Tokens.motion.dialog.closeFadeMs) }
      NumberAnimation { target: part; property: "fade"; to: 0; duration: Commons.Style.duration(Tokens.motion.dialog.closeFadeMs) }
    }
  }
}
