// Settings slider: a field with the value centred and a solid red thumb block
// that marks the position. Drag, click, the wheel or Left/Right change it.
import QtQuick
import qs.Commons as Commons

NcControl {
  id: root

  property real from: 0
  property real to: 100
  property real value: 0
  property real stepSize: 1
  // What the field shows; the rounded value unless set.
  property string valueText: String(Math.round(value))

  readonly property real span: to - from
  readonly property real position: span !== 0 ? Math.max(0, Math.min(1, (value - from) / span)) : 0
  readonly property real travel: width - thumb.width
  readonly property bool held: drag.active || pressed

  signal moved(real value)

  function set(v) {
    if (stepSize > 0) v = from + Math.round((v - from) / stepSize) * stepSize
    v = Math.max(Math.min(from, to), Math.min(Math.max(from, to), v))
    if (v === value) return
    value = v
    moved(v)
  }

  function setFromX(x) {
    if (travel > 0) set(from + span * Math.max(0, Math.min(1, (x - thumb.width / 2) / travel)))
  }

  implicitWidth: Nc.px(Tokens.shape.controlWidth)
  implicitHeight: Nc.px(Tokens.shape.controlHeight)
  tappable: false

  Keys.onLeftPressed: set(value - stepSize)
  Keys.onRightPressed: set(value + stepSize)
  Keys.onPressed: function(event) {
    if (event.key === Qt.Key_Home) set(from)
    else if (event.key === Qt.Key_End) set(to)
    else return
    event.accepted = true
  }

  NcField {
    anchors.fill: parent
    look: root.held ? "pressed" : root.look
    fx: root.fx
  }

  NcCutRect {
    id: thumb

    x: Nc.snap(root.position * root.travel)
    width: Nc.px(Tokens.shape.controlHeight)
    height: parent.height
    chamfer: Nc.px(Tokens.shape.chamfer.toggle)
    fill: !root.enabled ? Tokens.color.redDark : root.held ? Tokens.color.cyan : root.hovered || root.focused ? Tokens.color.red : Nc.mix(Tokens.color.red, Tokens.color.redMid)
    outlineWidth: 0

    Behavior on fill { ColorAnimation { duration: Commons.Style.duration(Tokens.motion.fast) } }
  }

  NcLabel {
    anchors.centerIn: parent
    text: root.valueText
    style: "control"
    color: root.enabled ? Tokens.color.cyan : Tokens.color.cyanFaint
  }

  DragHandler {
    id: drag

    enabled: root.enabled
    target: null
    dragThreshold: 0
    onActiveChanged: if (active) root.forceActiveFocus(Qt.MouseFocusReason)
    onCentroidChanged: if (active) root.setFromX(centroid.position.x)
  }

  TapHandler {
    enabled: root.enabled
    onTapped: function(point) {
      root.forceActiveFocus(Qt.MouseFocusReason)
      root.setFromX(point.position.x)
    }
  }

  WheelHandler {
    enabled: root.enabled
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: function(event) { root.set(root.value + (event.angleDelta.y > 0 ? root.stepSize : -root.stepSize)) }
  }
}
