// Progress: a thin track with a brighter fill and an optional percent label
// at the right. `caution` draws the fill gold with hazard stripes.
pragma ComponentBehavior: Bound
import QtQuick
import qs.Commons as Commons

Item {
  id: root

  property real from: 0
  property real to: 1
  property real value: 0
  property bool showLabel: false
  property bool caution: false
  property color color: caution ? Tokens.color.gold : Tokens.color.red
  // Track thickness.
  property real thickness: Nc.line(Tokens.shape.strokeStrong * 2)
  property bool fx: Nc.fxOf(root)

  readonly property real position: to !== from ? Math.max(0, Math.min(1, (value - from) / (to - from))) : 0
  readonly property color ink: enabled ? color : Tokens.color.redDark

  implicitWidth: Nc.px(Tokens.shape.controlWidth)
  implicitHeight: Math.max(thickness, percent.visible ? percent.implicitHeight : 0)

  Rectangle {
    id: track

    anchors.verticalCenter: parent.verticalCenter
    width: parent.width - (percent.visible ? percent.width + Nc.px(Tokens.shape.chamfer.md) : 0)
    height: root.thickness
    color: root.enabled ? Tokens.color.redDark : Tokens.color.panelRed1
  }

  NcGlow {
    anchors.fill: bar
    target: bar
    color: root.ink
    active: root.fx && root.enabled && bar.width > 0
  }

  Rectangle {
    id: bar

    anchors.verticalCenter: track.verticalCenter
    width: Nc.snap(track.width * root.position)
    height: root.thickness
    color: root.ink
    clip: true

    Behavior on width { NumberAnimation { duration: Commons.Style.duration(Tokens.motion.base) } }

    // Hazard stripes: dark slanted cuts through the fill.
    Repeater {
      model: root.caution ? Math.ceil(track.width / (root.thickness * 2)) + 1 : 0

      Rectangle {
        required property int index

        x: index * root.thickness * 2
        y: -root.thickness / 2
        width: root.thickness / 2
        height: root.thickness * 2
        rotation: Tokens.shape.rowPitch - Tokens.shape.strokeStrong
        color: Tokens.color.bg
      }
    }
  }

  NcLabel {
    id: percent

    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    visible: root.showLabel
    text: Math.round(root.position * 100) + "%"
    style: "control"
    color: root.enabled ? Tokens.color.cyan : Tokens.color.cyanFaint
  }
}
