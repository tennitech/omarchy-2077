// The 450x40 field that selectors, sliders and text fields sit on: gradient
// fill, 1px outline, cut bottom-right. The outline follows the control's look.
import QtQuick
import qs.Commons as Commons

Item {
  id: root

  // "disabled", "pressed", "focus", "hover", "selected" or "rest".
  property string look: "rest"
  property bool fx: Nc.fxOf(root)

  readonly property color line: look === "focus" || look === "pressed" ? Tokens.color.cyan : look === "selected" ? Tokens.color.cyanDim : look === "hover" ? Tokens.color.red : look === "disabled" ? Tokens.color.panelRed1 : Tokens.color.redDark

  NcGlow {
    anchors.fill: plate
    target: plate
    color: Tokens.color.cyan
    active: root.fx && (root.look === "focus" || root.look === "pressed")
  }

  NcCutRect {
    id: plate

    anchors.fill: parent
    chamfer: Nc.px(Tokens.shape.chamfer.field)
    fill: root.look === "pressed" ? Tokens.color.fieldAlt : Tokens.color.field
    fillEnd: Tokens.color.fieldAlt
    outline: root.line
    outlineWidth: Nc.line(root.look === "focus" || root.look === "pressed" ? Tokens.shape.strokeStrong : Tokens.shape.stroke)

    Behavior on outline { ColorAnimation { duration: Commons.Style.duration(Tokens.motion.fast) } }
  }
}
