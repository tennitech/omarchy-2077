// A small isometric object drawn as a hologram, for the large icon slot of a
// dialog or an info toast. The art is art/holo/<name>.svg, split by
// tools/gen-holo into icons/holo/: the whole drawing, the drawing without its
// scanlines (body), the edges alone (edge light and colour split) and the
// faces as a solid silhouette (halo, and mask for the moving scanlines).
//
// Effects on: a wide red halo around the object and light along its edges,
// scanlines drifting over the faces, and a colour split that closes when the
// icon appears. Effects off, or
// animations off: the drawing exactly as drawn, static scanlines included;
// with animations off the glow stays, nothing moves.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import qs.Commons as Commons

Item {
  id: root

  // One of `names`; anything else draws nothing.
  property string name: "storage-card"
  // Width and height of the square box the drawing fills.
  property real size: Nc.px(Tokens.shape.holo.size)
  // Colour of the light around the edges.
  property color glowColor: Tokens.color.red
  // Effects switch, taken from the nearest ancestor that has one.
  property bool fx: Nc.fxOf(root)

  readonly property var names: ["storage-card", "power-cell", "network-node", "package", "warning-beacon", "display-panel"]
  readonly property bool known: names.indexOf(name) >= 0
  readonly property int settleMs: Commons.Style.duration(Tokens.motion.holo.settleMs)
  readonly property int driftMs: Commons.Style.duration(Tokens.motion.holo.driftMs)
  // Effects on, animations on and on screen: the scanlines move.
  readonly property bool live: fx && known && driftMs > 0 && visible
  // Offset of the two colour copies: the split on appear, 0 once settled.
  property real split: 0
  readonly property real splitFrom: Math.max(Nc.line(Tokens.shape.stroke), Nc.px(Tokens.shape.holo.split))
  // One scanline period in device px, as NcScan draws it.
  readonly property real scanPeriod: Math.max(2, Math.round(Tokens.shape.scanline.period * Nc.s * Nc.dpr))

  function art(suffix) {
    return known ? Qt.resolvedUrl("icons/holo/" + name + suffix + ".svg") : ""
  }

  // Plays the colour split from the start; runs when the icon is created,
  // shown or given another object.
  function appear() {
    settle.stop()
    split = 0
    if (fx && known && settleMs > 0) settle.start()
  }

  implicitWidth: size
  implicitHeight: size

  Component.onCompleted: appear()
  onVisibleChanged: if (visible) appear()
  onNameChanged: appear()
  onFxChanged: if (!fx) appear()

  NumberAnimation {
    id: settle

    target: root
    property: "split"
    from: root.splitFrom
    to: 0
    duration: root.settleMs
    easing.type: Easing.OutCubic
  }

  // The edges alone: what the light and the colour split are made from.
  Image {
    id: edges

    anchors.fill: parent
    visible: false
    source: root.fx ? root.art("-edges") : ""
    sourceSize: Qt.size(Math.ceil(width * Nc.dpr), Math.ceil(height * Nc.dpr))
    fillMode: Image.PreserveAspectFit
  }

  // The halo: wide red light of the whole silhouette, the ground lit well
  // outside the object (Tokens.shape.holo.haloReach).
  NcGlow {
    anchors.fill: mask
    target: mask
    color: root.glowColor
    reach: Nc.px(Tokens.shape.holo.haloReach)
    strength: Tokens.shape.holo.haloAlpha
    active: root.fx && root.known && Nc.lit(root.glowColor)
  }

  // Over it, the light of the edges and the soft halo every bright stroke
  // carries (README: Bloom).
  NcGlow {
    anchors.fill: edges
    target: edges
    color: root.glowColor
    active: root.fx && root.known && Nc.lit(root.glowColor)
  }

  NcGlow {
    anchors.fill: edges
    target: edges
    color: root.glowColor
    soft: true
    active: root.fx && root.known && Nc.lit(root.glowColor)
  }

  // Colour split: a red copy of the edges to the left, a cyan one to the
  // right, closing on the drawing and fading as they go.
  Repeater {
    model: [{ side: -1, color: Tokens.color.red }, { side: 1, color: Tokens.color.cyan }]

    MultiEffect {
      required property var modelData

      x: modelData.side * root.split
      width: root.width
      height: root.height
      visible: root.fx && root.known && root.split > 0
      source: edges
      opacity: root.split / root.splitFrom
      contrast: -1
      brightness: 0.5
      colorization: 1
      colorizationColor: modelData.color
    }
  }

  // The drawing: without its own scanlines while they move, whole otherwise.
  Image {
    anchors.fill: parent
    source: root.art(root.live ? "-body" : "")
    sourceSize: Qt.size(Math.ceil(width * Nc.dpr), Math.ceil(height * Nc.dpr))
    fillMode: Image.PreserveAspectFit
  }

  // The faces as a solid silhouette: source of the halo, and the clip of the
  // moving scanlines.
  Image {
    id: mask

    anchors.fill: parent
    visible: false
    source: root.fx ? root.art("-mask") : ""
    sourceSize: Qt.size(Math.ceil(width * Nc.dpr), Math.ceil(height * Nc.dpr))
    fillMode: Image.PreserveAspectFit
  }

  Item {
    id: lines

    anchors.fill: parent
    visible: false
    layer.enabled: root.live

    NcScan {
      id: scan

      active: root.live
      grain: 0

      NumberAnimation on phase {
        running: root.live
        loops: Animation.Infinite
        from: root.scanPeriod
        to: 0
        duration: root.driftMs
      }
    }
  }

  MultiEffect {
    anchors.fill: parent
    visible: root.live
    source: lines
    maskEnabled: true
    maskSource: mask
    // The Qt pattern for an antialiased mask: full inside, soft at the edge.
    maskThresholdMin: 0.5
    maskSpreadAtMin: 1
  }
}
