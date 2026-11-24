// Card: the tinted, outlined panel dialogs and tooltips sit on, cut
// bottom-right, with a lighter lip down the left edge and an optional title.
// Children go in the body, right of the lip and under the title.
import QtQuick

Item {
  id: root

  default property alias content: body.data
  property string title: ""
  // "red" for dialogs, "cyan" for informational cards (the title strip look).
  property string accent: "red"
  // Width of the left lip; 0 for none.
  property real lip: Nc.px(Tokens.shape.rowPitch)
  property real padding: Nc.px(Tokens.shape.chamfer.lg)
  property bool fx: Nc.fxOf(root)

  readonly property bool cyan: accent === "cyan"
  readonly property color line: !enabled ? Tokens.color.redDark : cyan ? Tokens.color.cyan : Tokens.color.red

  implicitWidth: Nc.px(Tokens.shape.controlWidth)
  implicitHeight: Nc.snap(body.y + body.childrenRect.height + padding)

  NcGlow {
    anchors.fill: plate
    target: plate
    color: root.line
    active: root.fx && root.enabled
    strength: Tokens.shape.glow.alpha / 2
  }

  NcFrame {
    id: plate

    anchors.fill: parent
    fill: root.cyan ? Tokens.color.cyanFaint : Tokens.color.redFaint
    outline: root.line
    outlineWidth: Nc.line(Tokens.shape.strokeStrong)
    doubleGap: root.lip
    doubleWidth: 0
    lipFill: root.lip <= 0 ? "transparent" : !root.enabled ? Tokens.color.panelRed1 : root.cyan ? Tokens.color.cyanDim : Tokens.color.redRow
    scan: root.fx
  }

  NcLabel {
    id: heading

    x: root.lip + root.padding
    y: root.padding
    width: parent.width - x - root.padding
    visible: root.title !== ""
    text: root.title
    style: "tab"
    elide: Text.ElideRight
    color: !root.enabled ? Tokens.color.redDark : Tokens.color.cyanHot
    glow: root.fx && root.enabled
  }

  NcRule {
    id: rule

    x: heading.x
    y: heading.y + heading.height + Nc.px(Tokens.shape.chamfer.sm)
    width: heading.width
    visible: heading.visible
    color: root.line
  }

  Item {
    id: body

    x: root.lip + root.padding
    y: heading.visible ? rule.y + rule.height + Nc.px(Tokens.shape.chamfer.md) : root.padding
    width: parent.width - x - root.padding
    height: parent.height - y - root.padding
  }
}
