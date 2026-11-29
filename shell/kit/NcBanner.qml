// The solid banner of an achievement (level-up LEVEL UP!, street-cred): a
// flat block of colour cut at the bottom right, a bright line along its top,
// a dark mark at the left and dark caps text; an optional second text runs
// after the first, smaller. Not an NcControl.
import QtQuick

Item {
  id: root

  property string text: ""
  property string detail: ""
  // URL of the mark at the left; none draws no mark.
  property url icon
  property color fill: Tokens.color.cyanSoft
  // The line along the top edge.
  property color edge: Tokens.color.cyan
  // Text colour.
  property color ink: Tokens.color.cyanDim
  property color iconColor: Tokens.color.bgDeep
  property string style: "toastTitle"
  property bool fx: Nc.fxOf(root)

  readonly property real pad: Nc.px(Tokens.shape.toast.padX)
  readonly property bool marked: icon.toString() !== ""

  implicitWidth: Nc.px(Tokens.shape.toast.w)
  implicitHeight: Nc.px(Tokens.shape.toast.bannerH)

  NcCutRect {
    anchors.fill: parent
    chamfer: Nc.px(Tokens.shape.chamfer.md)
    fill: root.fill
    outlineWidth: 0
  }

  NcRule {
    width: parent.width - Nc.px(Tokens.shape.chamfer.md)
    color: root.edge
    bloom: false
  }

  NcIcon {
    id: mark

    x: root.pad
    anchors.verticalCenter: parent.verticalCenter
    visible: root.marked
    source: root.icon
    size: Nc.px(Tokens.shape.toast.chevron)
    color: root.iconColor
    fx: false
  }

  NcLabel {
    id: title

    x: root.marked ? mark.x + mark.width + root.pad : root.pad
    anchors.verticalCenter: parent.verticalCenter
    width: Math.min(implicitWidth, parent.width - x - root.pad - Nc.px(Tokens.shape.chamfer.md))
    text: root.text
    style: root.style
    color: root.ink
    elide: Text.ElideRight
    bloom: false
  }

  NcLabel {
    x: title.x + title.width + root.pad
    anchors.baseline: title.baseline
    width: Math.max(0, parent.width - x - root.pad - Nc.px(Tokens.shape.chamfer.md))
    visible: root.detail !== "" && width > 0
    text: root.detail
    style: "bodySm"
    color: root.ink
    elide: Text.ElideRight
    bloom: false
  }
}
