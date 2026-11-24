// Settings toggle: two halves, OFF | ON. The chosen half is solid (red for
// off, cyan for on); the other is a ghost. Outer bottom corners are cut.
pragma ComponentBehavior: Bound
import QtQuick
import qs.Commons as Commons

NcControl {
  id: root

  property bool checked: false
  property string offText: "OFF"
  property string onText: "ON"

  readonly property real half: Nc.px((Tokens.shape.controlWidth - Tokens.shape.toggleGap) / 2)

  signal toggled(bool checked)

  function set(value) {
    if (value === checked) return
    checked = value
    toggled(value)
  }

  implicitWidth: half * 2 + Nc.px(Tokens.shape.toggleGap)
  implicitHeight: Nc.px(Tokens.shape.toggleHeight)
  tappable: false

  onActivated: set(!checked)
  Keys.onLeftPressed: set(false)
  Keys.onRightPressed: set(true)

  component Half: NcControl {
    id: half

    // Whether this is the ON half.
    property bool on: false
    readonly property bool chosen: root.checked === on
    readonly property bool lit: chosen && on
    readonly property bool marked: root.focused || half.pressed

    width: root.half
    height: root.height
    enabled: root.enabled
    activeFocusOnTab: false
    // A hover lands on the half a click would choose, a press on the chosen one.
    showAs: root.showAs === "hover" && !chosen ? "hover" : root.showAs === "pressed" && chosen ? "pressed" : ""
    onActivated: {
      root.forceActiveFocus(Qt.MouseFocusReason)
      root.set(on)
    }

    NcGlow {
      anchors.fill: plate
      target: plate
      color: Tokens.color.cyan
      active: root.fx && root.enabled && (half.lit || half.marked)
    }

    NcCutRect {
      id: plate

      anchors.fill: parent
      chamfer: Nc.px(Tokens.shape.chamfer.toggle)
      bottomRight: half.on ? chamfer : 0
      bottomLeft: half.on ? 0 : chamfer
      fill: !root.enabled ? (!half.chosen ? Tokens.color.bg : half.on ? Tokens.color.cyanFaint : Tokens.color.panelRed1)
        : half.lit ? (half.pressed ? Tokens.color.cyanHot : Tokens.color.cyan)
        : half.chosen ? (half.pressed ? Tokens.color.redRow : Tokens.color.redDim)
        : half.on ? (half.hovered ? Tokens.color.cyanFaint : Nc.mix(Tokens.color.bgDeep, Tokens.color.cyanFaint))
        : (half.hovered ? Tokens.color.panelRed1 : Tokens.color.band)
      outline: !root.enabled ? (half.chosen && half.on ? Tokens.color.cyanFaint : Tokens.color.panelRed1)
        : half.marked ? Tokens.color.cyan
        : half.lit ? Tokens.color.cyan
        : half.chosen ? Tokens.color.red
        : half.on ? (half.hovered ? Tokens.color.cyanDim : Tokens.color.cyanFaint)
        : (half.hovered ? Tokens.color.redMid : Tokens.color.redDark)
      outlineWidth: Nc.line(half.marked ? Tokens.shape.strokeStrong : Tokens.shape.stroke)

      Behavior on fill { ColorAnimation { duration: Commons.Style.duration(Tokens.motion.fast) } }
    }

    NcLabel {
      anchors.centerIn: parent
      text: half.on ? root.onText : root.offText
      style: "control"
      color: !root.enabled ? (!half.chosen ? Tokens.color.panelRed1 : half.on ? Tokens.color.cyanDim : Tokens.color.redMid)
        : half.lit ? Tokens.color.bgDeep
        : half.chosen ? Tokens.color.redHot
        : half.on ? (half.hovered ? Tokens.color.cyanDim : Tokens.color.cyanFaint)
        : (half.hovered ? Tokens.color.redMid : Tokens.color.redDark)
    }
  }

  Half {}
  Half { on: true; anchors.right: parent.right }
}
