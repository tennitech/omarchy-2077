// Settings selector: a field with < value > and a row of pips under the value
// that shows the position. Left/Right, the wheel or the arrows change it.
pragma ComponentBehavior: Bound
import QtQuick

NcControl {
  id: root

  // The choices, as display strings.
  property var model: []
  property int currentIndex: 0
  // Stepping past either end goes round to the other.
  property bool wrap: true

  readonly property int count: model ? model.length : 0
  readonly property string currentText: count > 0 && currentIndex >= 0 && currentIndex < count ? String(model[currentIndex]) : ""
  readonly property real arrowInset: Nc.px(Tokens.shape.iconSize)
  readonly property real pipWidth: Nc.px(Tokens.shape.controlHeight / 2)
  readonly property real pipGap: Nc.px(Tokens.shape.strokeStrong * 2)

  signal moved(int index)

  function step(by) {
    if (count < 1) return
    var next = currentIndex + by
    if (wrap) next = (next + count) % count
    else next = Math.max(0, Math.min(count - 1, next))
    if (next === currentIndex) return
    currentIndex = next
    moved(next)
  }

  implicitWidth: Nc.px(Tokens.shape.controlWidth)
  implicitHeight: Nc.px(Tokens.shape.controlHeight)
  tappable: false

  Keys.onLeftPressed: step(-1)
  Keys.onRightPressed: step(1)
  onActivated: step(1)

  NcField {
    anchors.fill: parent
    look: root.look
    fx: root.fx
  }

  component Arrow: NcControl {
    id: arrow

    property int by: 1

    width: root.arrowInset * 2 + icon.width
    height: root.height
    enabled: root.enabled && (root.wrap || (by < 0 ? root.currentIndex > 0 : root.currentIndex < root.count - 1))
    activeFocusOnTab: false
    showAs: by > 0 && root.showAs !== "focus" ? root.showAs : ""
    onActivated: {
      root.forceActiveFocus(Qt.MouseFocusReason)
      root.step(by)
    }

    NcIcon {
      id: icon

      anchors.centerIn: parent
      source: Qt.resolvedUrl("icons/arrow.svg")
      color: !arrow.enabled ? Tokens.color.cyanFaint : arrow.pressed ? Tokens.color.cyanHot : arrow.hovered ? Tokens.color.cyan : Tokens.color.cyanSoft
      transform: Scale {
        origin.x: icon.width / 2
        xScale: arrow.by < 0 ? -1 : 1
      }
    }
  }

  Arrow { by: -1 }
  Arrow { by: 1; anchors.right: parent.right }

  NcLabel {
    anchors.centerIn: parent
    anchors.verticalCenterOffset: -Nc.px(Tokens.shape.strokeStrong)
    text: root.currentText
    style: "control"
    color: root.enabled ? Tokens.color.cyan : Tokens.color.cyanFaint
  }

  Row {
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height - Nc.px(Tokens.shape.chamfer.sm + Tokens.shape.strokeStrong)
    spacing: root.pipGap
    visible: root.count > 1 && width < root.width - root.arrowInset * 4

    Repeater {
      model: root.count

      Rectangle {
        required property int index

        width: root.pipWidth
        height: Nc.line(Tokens.shape.strokeStrong)
        color: !root.enabled ? Tokens.color.panelRed1 : index === root.currentIndex ? Tokens.color.red : Tokens.color.redDark
      }
    }
  }

  WheelHandler {
    enabled: root.enabled
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: function(event) { root.step(event.angleDelta.y < 0 ? 1 : -1) }
  }
}
