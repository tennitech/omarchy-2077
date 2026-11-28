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
  // Opens and closes in the reference's order (NcUnfold): the lip grows
  // down, the box widens from it, the title and body fade in. None, or one at
  // rest, draws the card as it is.
  property NcUnfold unfold: null

  readonly property real bar: root.unfold ? root.unfold.bar : 1
  readonly property real widen: root.unfold ? root.unfold.widen : 1
  readonly property real shown: root.unfold ? root.unfold.content * root.unfold.fade : 1

  readonly property bool cyan: accent === "cyan"
  readonly property color line: !enabled ? Tokens.color.redDark : cyan ? Tokens.color.cyan : Tokens.color.red

  implicitWidth: Nc.px(Tokens.shape.controlWidth)
  implicitHeight: Nc.snap(body.y + body.childrenRect.height + padding)

  NcFrame {
    id: plate

    // While it unfolds: as tall as the lip has grown, as wide as the lip
    // plus the part of the box that has widened.
    width: root.widen >= 1 ? root.width : Nc.snap(root.lip + (root.width - root.lip) * root.widen)
    height: root.bar >= 1 ? root.height : Nc.snap(root.height * root.bar)
    visible: root.bar > 0
    opacity: root.unfold ? root.unfold.fade : 1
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
    opacity: root.shown
  }

  NcRule {
    id: rule

    x: heading.x
    y: heading.y + heading.height + Nc.px(Tokens.shape.chamfer.sm)
    width: heading.width
    visible: heading.visible
    color: root.line
    opacity: root.shown
  }

  Item {
    id: body

    x: root.lip + root.padding
    y: heading.visible ? rule.y + rule.height + Nc.px(Tokens.shape.chamfer.md) : root.padding
    width: parent.width - x - root.padding
    height: parent.height - y - root.padding
    opacity: root.shown
  }
}
