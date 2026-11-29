// Button. "outline" (DEFAULTS): dark outline, cyan caps label, fills cyan on
// hover. "primary": filled cyan. "dialog": tinted fill, cyan-dim outline, a
// key chip and a red label, as under a dialog card.
import QtQuick
import qs.Commons as Commons

NcControl {
  id: root

  property string text: ""
  // "outline", "primary" or "dialog".
  property string variant: "outline"
  // Key shown in a chip before the label.
  property string keyLabel: ""

  readonly property bool dialog: variant === "dialog"
  readonly property bool solid: enabled && (pressed || (dialog ? false : hovered || variant === "primary"))
  readonly property bool marked: look === "focus" || look === "pressed" || (selected && enabled)
  readonly property real pad: Nc.px(dialog ? Tokens.shape.chamfer.md - Tokens.shape.stroke : Tokens.shape.rowPitch)
  readonly property color ink: !enabled ? Tokens.color.redDark
    : solid ? Tokens.color.bg
    : dialog ? (hovered || marked ? Tokens.color.cyan : Tokens.color.red)
    : Tokens.color.cyan

  implicitWidth: Nc.snap(content.implicitWidth + pad * 2 + (dialog ? pad * 2 : 0))
  implicitHeight: Nc.px(dialog ? Tokens.shape.controlHeight : Tokens.shape.rowPitch + Tokens.shape.chamfer.sm - Tokens.shape.stroke)

  NcGlow {
    anchors.fill: plate
    target: plate
    color: Tokens.color.cyan
    active: root.fx && (root.marked || root.solid)
  }

  NcCutRect {
    id: plate

    anchors.fill: parent
    fill: !root.enabled ? Tokens.color.bg
      : root.solid ? (root.pressed ? Tokens.color.cyanHot : root.hovered && root.variant === "primary" ? Tokens.color.cyanHot : Tokens.color.cyan)
      : root.dialog ? (root.hovered ? Tokens.color.panelRed2 : Tokens.color.redFaint)
      : Tokens.color.field
    fillEnd: root.enabled && !root.solid && !root.dialog ? Tokens.color.fieldAlt : fill
    outline: !root.enabled ? Tokens.color.panelRed1
      : root.marked || root.solid ? Tokens.color.cyan
      : root.dialog ? Tokens.color.cyanDim
      : Tokens.color.redDark
    outlineWidth: Nc.line(root.marked ? Tokens.shape.strokeStrong : Tokens.shape.stroke)

    Behavior on fill { ColorAnimation { duration: Commons.Style.duration(Tokens.motion.fast) } }
  }

  Row {
    id: content

    x: root.dialog ? root.pad : Nc.snap((parent.width - width) / 2)
    anchors.verticalCenter: parent.verticalCenter
    spacing: Nc.px(Tokens.shape.chamfer.sm + Tokens.shape.stroke)

    NcKeyChip {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.keyLabel !== ""
      label: root.keyLabel
      color: !root.enabled ? Tokens.color.cyanFaint : root.solid ? Tokens.color.bg : Tokens.color.cyan
    }

    NcLabel {
      // Caps sit a little under the centre line (confirm-save 1030,458).
      anchors.verticalCenter: parent.verticalCenter
      anchors.verticalCenterOffset: Nc.px(Tokens.shape.strokeStrong)
      text: root.text
      style: root.dialog ? "label" : "menu"
      color: root.ink
    }
  }
}
