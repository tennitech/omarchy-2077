// Hub tab underline: on a tab change the labels swap at once, and the
// underline holds under the old tab for 4 frames, then slides to the new one
// (DESIGN.md section 6; reference/motion/index.md 9a, 9b). A longer move takes
// longer, not in proportion: the duration runs between the two measured moves
// by the distance. The reference eases in and out; this uses the kit's
// ease-out curve (Tokens.motion.ease) and keeps hold and slide together within
// Tokens.motion.maxMs (index decision c). Settings tabs do not slide.
//
// Give it the rectangle the underline rests on, in this item's coordinates,
// with moveTo(); the first one is taken without a slide. With animations off
// it jumps.
pragma ComponentBehavior: Bound
import QtQuick
import qs.Commons as Commons

Item {
  id: root

  // Leave the line on the last rectangle at rest. Off (the default), it is
  // drawn only while it holds and slides, for a strip that draws its own
  // underline at rest.
  property bool persistent: false
  property color color: Tokens.color.cyan

  readonly property bool moving: slide.running

  // Whole hold and slide for a move of this many logical px (left edges).
  function durationFor(distance: real): real {
    const m = Tokens.motion.hubTab
    const d = Math.abs(distance) / Nc.s
    const ms = m.underlineMs + (m.underlineLongMs - m.underlineMs) * (d - m.shortMovePx) / (m.longMovePx - m.shortMovePx)
    return Math.min(Tokens.motion.maxMs, ms)
  }

  function moveTo(r: rect) {
    const wasMoving = slide.running
    slide.stop()
    const hold = Tokens.motion.frameMs * Tokens.motion.hubTab.underlineDelayFrames
    const from = wasMoving || line.placed ? Qt.rect(line.x, line.y, line.width, line.height) : r
    const total = durationFor(r.x - from.x)
    if (!line.placed || Commons.Style.duration(total) <= 0 || (from.x === r.x && from.width === r.width)) {
      line.placed = true
      line.x = r.x
      line.y = r.y
      line.width = r.width
      line.height = r.height
      return
    }
    line.y = r.y
    line.height = r.height
    track.from = from
    track.to = r
    track.hold = Commons.Style.duration(hold)
    track.ms = Commons.Style.duration(Math.max(Tokens.motion.frameMs, total - hold))
    slide.start()
  }

  QtObject {
    id: track

    property rect from
    property rect to
    property int hold: 0
    property int ms: 0
  }

  Rectangle {
    id: line

    property bool placed: false

    visible: placed && (root.moving || root.persistent)
    color: root.color
  }

  SequentialAnimation {
    id: slide

    PropertyAction { target: line; property: "x"; value: track.from.x }
    PropertyAction { target: line; property: "width"; value: track.from.width }
    PauseAnimation { duration: track.hold }
    ParallelAnimation {
      NumberAnimation { target: line; property: "x"; to: track.to.x; duration: track.ms; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.motion.ease.concat([1, 1]) }
      NumberAnimation { target: line; property: "width"; to: track.to.width; duration: track.ms; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.motion.ease.concat([1, 1]) }
    }
  }
}
