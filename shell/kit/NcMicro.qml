// Decorative microtext: lines of pseudo-text and a block of barcode bars,
// generated from `seed` so a given block looks the same on every run.
pragma ComponentBehavior: Bound
import QtQuick
import "cut.js" as Cut

Column {
  id: root

  property string seed: "nc77"
  property int lines: 3
  property int chars: 28
  // Number of bars in the block above the text; 0 draws none.
  property int bars: 0
  property color color: Tokens.color.redMid
  // Changing it redraws the block with other digits (idle motion).
  property int salt: 0

  readonly property var content: {
    var next = Cut.rng(seed + ":" + salt), rows = [], i
    var blocks = Cut.microBars(next, bars)
    for (i = 0; i < lines; i++) rows.push(Cut.microLine(next, chars))
    return { bars: blocks, rows: rows }
  }

  spacing: Nc.line(Tokens.shape.strokeStrong)

  Row {
    visible: root.bars > 0
    height: Nc.px(Tokens.type.micro.px)

    Repeater {
      model: root.content.bars

      Item {
        id: bar

        required property var modelData

        width: Nc.line(Tokens.shape.stroke) * (modelData.w + modelData.gap)
        height: parent.height

        Rectangle {
          visible: bar.modelData.on
          color: root.color
          width: Nc.line(Tokens.shape.stroke) * bar.modelData.w
          height: parent.height
        }
      }
    }
  }

  Repeater {
    model: root.content.rows

    NcLabel {
      required property string modelData

      text: modelData
      style: "micro"
      color: root.color
    }
  }
}
