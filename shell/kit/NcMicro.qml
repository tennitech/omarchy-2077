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
  property color color: Tokens.color.redDark
  // Changing it redraws the block with other digits (idle motion).
  property int salt: 0

  readonly property var content: {
    var next = Cut.rng(seed + ":" + salt), rows = [], i
    var blocks = Cut.microBars(next, bars)
    for (i = 0; i < lines; i++) rows.push(Cut.microLine(next, chars))
    return { bars: blocks, rows: rows }
  }

  // Lines sit at Tokens.shape.microPitch whatever the glyph height.
  readonly property real pitch: Nc.px(Tokens.shape.microPitch)

  Row {
    visible: root.bars > 0
    height: root.pitch

    Repeater {
      model: root.content.bars

      Item {
        id: bar

        required property var modelData

        width: Nc.line(Tokens.shape.stroke) * (modelData.w + modelData.gap)
        // The pitch, not parent.height: a bar made while the seed changes has
        // no parent yet.
        height: root.pitch

        Rectangle {
          visible: bar.modelData.on
          color: root.color
          width: Nc.line(Tokens.shape.stroke) * bar.modelData.w
          height: bar.height
        }
      }
    }
  }

  Repeater {
    model: root.content.rows

    Item {
      id: row

      required property string modelData

      width: label.width
      height: root.pitch

      NcLabel {
        id: label

        anchors.verticalCenter: parent.verticalCenter
        text: row.modelData
        style: "micro"
        color: root.color
      }
    }
  }
}
