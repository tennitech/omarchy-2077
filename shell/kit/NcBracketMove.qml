// Selection move: the four corner brackets travel from the row that was
// selected to the new one in 5 frames, and the rows' colours swap on the
// frame after they arrive (DESIGN.md section 6; reference/motion/index.md
// 2a). The first selection, with no row before it, opens the brackets out
// from the right end of the row in 4 frames instead (2c).
//
// The move is between rows, so it belongs to the list, not to a row: place
// one over the rows (any item above them; it draws in its own coordinates),
// point `target` at the current row and bind the rows' selected look to
// `settled`, which follows `target` once the brackets have arrived. The first
// target it is given is taken without a move (a list opening on its current
// row). With animations off the brackets jump and `settled` follows at once.
pragma ComponentBehavior: Bound
import QtQuick
import qs.Commons as Commons

Item {
  id: root

  // The row the selection is on.
  property Item target: null
  // Leave the brackets on the settled row at rest. Off (the default), they
  // are drawn only while travelling, for rows that draw their own selected
  // look; the list then looks at rest exactly as it does without this.
  property bool persistent: false
  property color color: Tokens.color.cyan
  property real arm: Nc.px(Tokens.shape.bracket.arm)
  property real thickness: Nc.line(Tokens.shape.bracket.thickness)

  // The row whose look should be the selected one: `target`, one frame after
  // the brackets arrive.
  readonly property Item settled: track.settled
  readonly property bool moving: travel.running

  // Puts the brackets on the target again, for a persistent mover whose rows
  // have moved (a scrolled list).
  function place() {
    if (!target) return
    const r = rectOf(target)
    marks.x = r.x
    marks.y = r.y
    marks.width = r.width
    marks.height = r.height
  }

  function rectOf(item: Item): rect {
    const p = item.mapToItem(root, 0, 0)
    return Qt.rect(p.x, p.y, item.width, item.height)
  }

  function retarget() {
    if (!track.ready) return
    const wasMoving = travel.running
    travel.stop()
    if (!target) {
      track.settled = null
      return
    }
    const to = rectOf(target)
    const first = !track.placed || track.settled === null
    const ms = Commons.Style.duration(first ? Tokens.motion.select.assembleMs : Tokens.motion.select.bracketMs)
    if (!track.placed || ms <= 0) {
      track.placed = true
      place()
      track.settled = target
      return
    }
    // From where the brackets are: on the settled row, or part way to the last target.
    const from = first ? Qt.rect(to.x + to.width - root.arm * 2, to.y + to.height / 2 - root.arm, root.arm * 2, root.arm * 2)
      : wasMoving ? Qt.rect(marks.x, marks.y, marks.width, marks.height) : rectOf(track.settled)
    track.from = from
    track.to = to
    track.ms = ms
    track.pending = target
    travel.start()
  }

  onTargetChanged: retarget()
  Component.onCompleted: {
    track.ready = true
    Qt.callLater(retarget)
  }

  QtObject {
    id: track

    property bool ready: false
    property bool placed: false
    property Item settled: null
    property Item pending: null
    property rect from
    property rect to
    property int ms: 0
  }

  NcBrackets {
    id: marks

    visible: root.moving || (root.persistent && root.settled !== null)
    color: root.color
    arm: root.arm
    thickness: root.thickness
  }

  SequentialAnimation {
    id: travel

    ParallelAnimation {
      NumberAnimation { target: marks; property: "x"; from: track.from.x; to: track.to.x; duration: track.ms; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.motion.ease.concat([1, 1]) }
      NumberAnimation { target: marks; property: "y"; from: track.from.y; to: track.to.y; duration: track.ms; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.motion.ease.concat([1, 1]) }
      NumberAnimation { target: marks; property: "width"; from: track.from.width; to: track.to.width; duration: track.ms; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.motion.ease.concat([1, 1]) }
      NumberAnimation { target: marks; property: "height"; from: track.from.height; to: track.to.height; duration: track.ms; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.motion.ease.concat([1, 1]) }
    }
    // Colours swap on the frame after the brackets arrive.
    PauseAnimation { duration: Commons.Style.duration(Tokens.motion.frameMs * Tokens.motion.select.swapDelayFrames) }
    ScriptAction { script: track.settled = track.pending }
  }
}
