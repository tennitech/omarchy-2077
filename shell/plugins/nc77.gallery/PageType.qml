// Every text style of Tokens.type, at its resting colour.
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Item {
  id: root

  property var strings: null
  property bool fx: true

  readonly property var styles: [
    { name: "title", sample: "sample.caps", color: Tokens.color.red },
    { name: "stat", sample: "sample.number", color: Tokens.color.cyanHot },
    { name: "menu", sample: "sample.caps", color: Tokens.color.red },
    { name: "heading", sample: "sample.caps", color: Tokens.color.red },
    { name: "tab", sample: "sample.caps", color: Tokens.color.cyanHot, glow: true },
    { name: "section", sample: "sample.mixed", color: Tokens.color.paper },
    { name: "body", sample: "sample.body", color: Tokens.color.red },
    { name: "control", sample: "sample.mixed", color: Tokens.color.cyan },
    { name: "hint", sample: "sample.mixed", color: Tokens.color.red },
    { name: "bodySm", sample: "sample.body", color: Tokens.color.red },
    { name: "bodyMin", sample: "sample.body", color: Tokens.color.red },
    { name: "micro", sample: "sample.body", color: Tokens.color.redMid }
  ]

  Column {
    spacing: Nc.px(Tokens.shape.chamfer.lg)

    Repeater {
      model: root.styles

      Item {
        id: line

        required property var modelData
        readonly property var spec: Tokens.type[modelData.name]

        width: root.width
        height: Math.max(sample.implicitHeight, Nc.px(Tokens.shape.controlHeight))

        NcLabel {
          anchors.baseline: sample.baseline
          text: line.modelData.name + "  " + line.spec.px + " / " + line.spec.weight + (line.spec.caps ? "  caps" : "")
          style: "bodySm"
          color: Tokens.color.redMid
        }

        NcLabel {
          id: sample

          x: Nc.px(Tokens.shape.controlWidth)
          anchors.verticalCenter: parent.verticalCenter
          text: root.strings ? root.strings.t(line.modelData.sample) : ""
          style: line.modelData.name
          color: line.modelData.color
          glow: line.modelData.glow === true && root.fx
          glowColor: Tokens.color.cyan
        }
      }
    }
  }
}
