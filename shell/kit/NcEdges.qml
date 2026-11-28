// Frame ornaments of a full-screen surface (Gate A review 1, items 5 and 8):
// microtext running down both screen edges, a code turned to run beside the
// left one with a small mark, a boxed mark with microtext at the bottom left,
// and a code with an arrow at the bottom. Fill the screen with it, under the
// content. Decoration only: every character is generated from `seed`
// (NcMicro), never information. Places are Tokens.shape.settings edge*,
// foot* and code*.
pragma ComponentBehavior: Bound
import QtQuick
import "cut.js" as Cut

Item {
  id: root

  property string seed: "nc77"
  // The columns down the left and right edges, with the code and mark.
  property bool sides: true
  // The boxed mark and its microtext at the bottom left.
  property bool foot: true
  // The code and arrow at the bottom.
  property bool code: true
  property color color: Tokens.color.redDark
  // The brighter parts: the marks, the box and the arrow.
  property color accent: Nc.mix(Tokens.color.redDark, Tokens.color.redMid)
  // One of Tokens.shape.lens: the bottom blocks slope as the screen has them.
  property var lens: null

  readonly property var e: Tokens.shape.settings

  function codeOf(salt, chars) {
    return Cut.microLine(Cut.rng(root.seed + ":" + salt), chars)
  }

  // A block of microtext turned a quarter to the right, so it runs down.
  component Down: Item {
    id: down

    property string seed: ""
    property int lines: 1

    width: text.height
    clip: true

    NcMicro {
      id: text

      seed: down.seed
      lines: down.lines
      chars: Math.ceil(down.height / Nc.px(Tokens.shape.microPitch) * 2)
      color: root.color
      transform: [
        Rotation { angle: 90 },
        Translate { x: text.height }
      ]
    }
  }

  Down {
    visible: root.sides
    x: Nc.px(root.e.edgeLeft)
    height: parent.height
    seed: root.seed + ":left"
    lines: 2
  }

  Down {
    visible: root.sides
    x: Nc.px(root.e.edgeRight)
    height: parent.height
    seed: root.seed + ":right"
    lines: 2
  }

  NcCutRect {
    visible: root.sides
    x: Nc.px(root.e.edgeMarkX)
    y: Nc.px(root.e.edgeMarkY)
    width: Nc.px(root.e.edgeMark)
    height: width
    chamfer: 0
    outlineWidth: 0
    fill: root.accent
  }

  Item {
    visible: root.sides
    x: Nc.px(root.e.edgeLabelX)
    y: Nc.px(root.e.edgeLabelY)
    width: label.height
    height: label.width

    NcLabel {
      id: label

      text: root.codeOf("edge", root.e.edgeLabelChars)
      style: "microLabel"
      color: root.color
      transform: [
        Rotation { angle: 90 },
        Translate { x: label.height }
      ]
    }
  }

  NcTilt {
    visible: root.foot
    x: Nc.px(root.e.footMarkX)
    y: Nc.px(root.e.footMarkY)
    lens: root.lens

    Item {
      width: Nc.px(root.e.footTextX - root.e.footMarkX) + footLines.width
      height: Nc.px(root.e.footMark)

      NcCutRect {
        width: Nc.px(root.e.footMark)
        height: width
        chamfer: Nc.px(Tokens.shape.chamfer.sm)
        outline: root.accent
        outlineWidth: Nc.line(Tokens.shape.strokeStrong)

        NcMicro {
          anchors.centerIn: parent
          seed: root.seed + ":mark"
          lines: 2
          chars: 2
          color: root.accent
        }
      }

      NcMicro {
        id: footLines

        x: Nc.px(root.e.footTextX - root.e.footMarkX)
        y: Nc.px(root.e.footTextY - root.e.footMarkY)
        seed: root.seed + ":foot"
        lines: 3
        chars: 96
        color: root.color
      }
    }
  }

  NcTilt {
    visible: root.code
    x: Nc.px(root.e.codeX)
    y: Nc.px(root.e.codeY) - height / 2
    lens: root.lens

    Row {
      spacing: Nc.px(Tokens.shape.chamfer.sm)

      NcLabel {
        anchors.verticalCenter: parent.verticalCenter
        text: root.codeOf("code", root.e.codeChars)
        style: "microLabel"
        color: root.color
      }

      // A solid head pointing left and its tail.
      Item {
        anchors.verticalCenter: parent.verticalCenter
        width: Nc.px(root.e.codeArrow)
        height: Nc.px(Tokens.shape.chamfer.md)

        NcCutRect {
          width: Nc.px(Tokens.shape.chamfer.md)
          height: parent.height
          chamfer: 0
          topLeft: height / 2
          bottomLeft: height / 2
          bottomRight: 0
          outlineWidth: 0
          fill: root.accent
        }

        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          anchors.right: parent.right
          width: parent.width - Nc.px(Tokens.shape.chamfer.sm)
          height: Nc.line(Tokens.shape.strokeStrong)
          color: root.accent
        }
      }
    }
  }
}
