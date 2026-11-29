// The left glass column of the main menu and the pause menu (main-menu,
// pause; DESIGN.md section 5): the screen behind dimmed, the glass pane down
// the full height, the brush wordmark at its top with its light and its
// glitch, and the version line at its foot, all where
// Tokens.shape.menuColumn puts them. nc77.menu and nc77.power both draw their
// column with it, so the two cannot drift; the list, the hints and the rest
// are the host's, drawn over it on the same canvas. Fill the host's window
// (or a gallery sheet) with it.
pragma ComponentBehavior: Bound
import QtQuick

Item {
  id: root

  // Width of the glass; a host whose rows need more widens it.
  property real glassWidth: Nc.px(Tokens.shape.menuColumn.glassWidth)
  // The brush wordmark (art/wordmark-brush.svg, as the host ships it); none
  // draws no wordmark.
  property url wordmark: ""
  // The version line at the foot; empty draws none. Its baseline in canvas px.
  property string version: ""
  property real versionBaseline: Tokens.shape.menuColumn.versionY
  // Opacity of the dim over the screen behind; 0 draws none and leaves
  // clicks outside the glass to the host.
  property real dim: Tokens.shape.menuColumn.scrimAlpha
  property bool fx: Nc.fxOf(root)

  // The glass pane, for hosts that place things against it.
  readonly property Item glass: card

  // A click on the dimmed screen outside the glass.
  signal dismissed()

  // The wordmark's glitch in (DESIGN.md section 6), on each open.
  function play() {
    glitch.play()
  }

  // The desktop behind, dimmed: the menu is all that is live.
  Rectangle {
    anchors.fill: parent
    visible: root.dim > 0
    color: Tokens.color.bgDeep
    opacity: root.dim
  }

  MouseArea {
    anchors.fill: parent
    enabled: root.dim > 0
    onClicked: root.dismissed()
  }

  Item {
    id: card

    x: Nc.px(Tokens.shape.menuColumn.glassX)
    width: root.glassWidth
    height: parent.height

    NcGlass {
      x: 0
      y: -Nc.line(Tokens.shape.stroke)
      width: parent.width
      height: parent.height + Nc.line(Tokens.shape.stroke) * 2
      fx: root.fx
    }

    // Clicks on the glass stay in the menu.
    MouseArea {
      anchors.fill: parent
      onClicked: {}
    }
  }

  // ---- the brush wordmark, with its own light behind it ----

  NcGlow {
    anchors.fill: mark
    target: mark
    color: Tokens.color.yellow
    active: root.fx && mark.visible
  }

  Image {
    id: mark

    x: Nc.px(Tokens.shape.menuColumn.wordmarkX)
    y: Nc.px(Tokens.shape.menuColumn.wordmarkY)
    width: Nc.px(Tokens.shape.menuColumn.wordmarkWidth)
    height: Math.round(width * sourceSize.height / Math.max(1, sourceSize.width)) || Nc.px(Tokens.shape.menuColumn.wordmarkWidth / 5)
    visible: root.wordmark.toString() !== ""
    source: root.wordmark
    sourceSize.width: Math.round(width * Nc.dpr)
    fillMode: Image.PreserveAspectFit
    smooth: true
  }

  NcSliceGlitch {
    id: glitch

    anchors.fill: mark
    source: mark
    fx: root.fx
  }

  // ---- the version line at the foot, on the curved screen ----

  NcTilt {
    x: Nc.px(Tokens.shape.menuColumn.versionX)
    y: Nc.px(root.versionBaseline) - versionLine.baselineOffset
    visible: root.version !== ""
    lens: Tokens.shape.lens.menu

    NcLabel {
      id: versionLine

      text: root.version
      style: "body"
      color: Tokens.color.redMid
    }
  }
}
