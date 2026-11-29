// Scrollbar: a thin dim track with a brighter thumb. Bind `flickable`, or set
// `position` and `size` (both 0..1) yourself and handle moved().
import QtQuick
import qs.Commons as Commons

NcControl {
  id: root

  property Flickable flickable: null
  // Where the view starts and how much of the content it shows, 0..1.
  property real position: flickable && flickable.contentHeight > 0 ? flickable.contentY / flickable.contentHeight : 0
  property real size: flickable && flickable.contentHeight > 0 ? Math.min(1, flickable.height / flickable.contentHeight) : 1
  // Keyboard and wheel step, as a share of the content.
  property real stepSize: size / 4

  readonly property real thumbMin: Nc.px(Tokens.shape.chamfer.lg)
  readonly property real thumbLength: Math.max(thumbMin, Nc.snap(height * size))
  readonly property real travel: height - thumbLength
  readonly property bool lit: drag.active || pressed || focused

  signal moved(real position)

  function set(p) {
    p = Math.max(0, Math.min(1 - size, p))
    if (flickable) flickable.contentY = p * flickable.contentHeight
    else position = p
    moved(p)
  }

  function setFromY(y) {
    if (travel > 0) set((y - thumbLength / 2) / travel * (1 - size))
  }

  implicitWidth: Nc.px(Tokens.shape.selectedEdgeBar - Tokens.shape.stroke)
  implicitHeight: Nc.px(Tokens.shape.controlWidth / 2)
  visible: size < 1
  tappable: false

  Keys.onUpPressed: set(position - stepSize)
  Keys.onDownPressed: set(position + stepSize)

  Rectangle {
    anchors.horizontalCenter: parent.horizontalCenter
    width: Nc.line(Tokens.shape.stroke)
    height: parent.height
    color: root.enabled ? Tokens.color.redDim : Tokens.color.panelRed1
  }

  NcGlow {
    anchors.fill: thumb
    target: thumb
    color: Tokens.color.cyan
    active: root.fx && root.lit
  }

  Rectangle {
    id: thumb

    y: root.size < 1 ? Nc.snap(root.position / (1 - root.size) * root.travel) : 0
    width: parent.width
    height: root.thumbLength
    color: !root.enabled ? Tokens.color.redDark : root.lit ? Tokens.color.cyan : root.hovered ? Tokens.color.redHot : Tokens.color.red

    Behavior on color { ColorAnimation { duration: Commons.Style.duration(Tokens.motion.fast) } }
  }

  // A wider strip than the bar itself, so the thin thumb is easy to grab.
  Item {
    anchors.centerIn: parent
    width: Nc.px(Tokens.shape.chamfer.lg)
    height: parent.height

    HoverHandler { cursorShape: Qt.PointingHandCursor }

    DragHandler {
      id: drag

      enabled: root.enabled
      target: null
      dragThreshold: 0
      onActiveChanged: if (active) root.forceActiveFocus(Qt.MouseFocusReason)
      onCentroidChanged: if (active) root.setFromY(centroid.position.y)
    }

    TapHandler {
      enabled: root.enabled
      onTapped: function(point) {
        root.forceActiveFocus(Qt.MouseFocusReason)
        root.setFromY(point.position.y)
      }
    }

    WheelHandler {
      enabled: root.enabled
      acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
      onWheel: function(event) { root.set(root.position + (event.angleDelta.y < 0 ? root.stepSize : -root.stepSize)) }
    }
  }
}
