// Calibration: the left column of the `main-menu` reference: the glass
// column, five menu items with the first selected, the version line with
// its microtext and the footer hint. `ref` holds the reference positions in canvas px
// (reference/measurements.md). The wordmark is art, not kit, and is not here.
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Sheet {
  id: root

  // Reference positions, not design values: where the screenshot has each
  // element. A line the token lint reads as a size says so.
  readonly property var ref: ({
    glass: { x: 137, w: 463 },
    items: { x: 178, y: [438, 493, 549, 604, 660] },
    version: { x: 151, rule: 888, w: 439, text: 916, code: 884 },
    micro: [{ x: 150, y: 997, chars: [38, 12] }, { x: 150, y: 1028, chars: [20, 12, 11, 3] }],
    hints: { right: 1828, y: 1001 }  // nc77-lint: allow reference position
  })

  property int current: 0

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  NcGlass {
    x: Nc.px(root.ref.glass.x)
    y: -Nc.line(Tokens.shape.stroke)
    width: Nc.px(root.ref.glass.w)
    height: parent.height + Nc.line(Tokens.shape.stroke) * 2
  }

  Repeater {
    id: items

    model: root.ref.items.y

    NcMenuItem {
      id: item

      required property int modelData
      required property int index

      x: Nc.px(root.ref.items.x)
      y: Nc.px(modelData)
      text: root.t("menu.calibration." + index)
      // The selected look swaps in once the brackets have arrived.
      selected: mover.settled !== null ? mover.settled === item : index === root.current
      fx: root.fx
      onActivated: root.current = index
    }
  }

  // The selection travels between the items; drawn only while it moves.
  NcBracketMove {
    id: mover

    anchors.fill: parent
    target: items.count > 0 ? items.itemAt(root.current) : null
  }

  // The column sits left of the screen centre and below it, so the curved
  // screen (Tokens.shape.lens.menu) has its lines climb to the right. Each
  // line is its own block: the slope grows with the distance from the centre.
  NcTilt {
    x: Nc.px(root.ref.version.x)
    y: Nc.px(root.ref.version.rule)
    width: Nc.px(root.ref.version.w)
    lens: Tokens.shape.lens.menu

    NcRule {
      width: parent.width
      thickness: Nc.line(Tokens.shape.strokeStrong)
      color: Tokens.color.redRow
    }
  }

  NcTilt {
    x: Nc.px(root.ref.version.x)
    y: Nc.px(root.ref.version.text) - version.baselineOffset
    lens: Tokens.shape.lens.menu

    NcLabel {
      id: version

      text: root.t("menu.version")
      style: "body"
      color: Tokens.color.redMid
    }
  }

  NcTilt {
    x: Nc.px(root.ref.version.x)
    y: Nc.px(root.ref.version.code) - code.baselineOffset
    lens: Tokens.shape.lens.menu

    NcLabel {
      id: code

      text: root.t("menu.code")
      style: "microLabel"
      color: Tokens.color.redRow
    }
  }

  // The first block is two lines, the second one line in four groups.
  NcTilt {
    x: Nc.px(root.ref.micro[0].x)
    y: Nc.px(root.ref.micro[0].y)
    lens: Tokens.shape.lens.menu

    Column {
      Repeater {
        model: root.ref.micro[0].chars

        NcMicro {
          required property int modelData
          required property int index

          seed: "menu-a" + index
          lines: 1
          chars: modelData
          color: Tokens.color.redRow
        }
      }
    }
  }

  NcTilt {
    x: Nc.px(root.ref.micro[1].x)
    y: Nc.px(root.ref.micro[1].y)
    lens: Tokens.shape.lens.menu

    Row {
      spacing: Nc.px(Tokens.shape.microPitch)

      Repeater {
        model: root.ref.micro[1].chars

        NcMicro {
          required property int modelData
          required property int index

          seed: "menu-b" + index
          lines: 1
          chars: modelData
        }
      }
    }
  }

  // The reference's footer hint is level: it is not on the curved layer.
  NcHintBar {
    x: Nc.px(root.ref.hints.right) - width
    y: Nc.px(root.ref.hints.y) - height / 2
    fx: root.fx
    model: [{ icon: Qt.resolvedUrl("kit/icons/mouse.svg"), label: root.t("hint.select") }]
  }
}
