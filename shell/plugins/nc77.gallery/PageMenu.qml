// Calibration: the left column of the `main-menu` reference: the glass
// column, five menu items with the first selected, the version line and the
// footer hint. `ref` holds the reference positions in canvas px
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
    version: { x: 151, rule: 888, w: 375, text: 916 },
    hints: { right: 1828, y: 1001 }  // nc77-lint: allow reference position
  })

  property int current: 0

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  NcCutRect {
    x: Nc.px(root.ref.glass.x)
    y: -outlineWidth
    width: Nc.px(root.ref.glass.w)
    height: parent.height + outlineWidth * 2
    chamfer: 0
    fill: Tokens.color.glassRed
    outline: Tokens.color.panelRed2
    scan: root.fx
  }

  Repeater {
    model: root.ref.items.y

    NcMenuItem {
      required property int modelData
      required property int index

      x: Nc.px(root.ref.items.x)
      y: Nc.px(modelData)
      text: root.t("menu.calibration." + index)
      selected: index === root.current
      fx: root.fx
      onActivated: root.current = index
    }
  }

  NcRule {
    x: Nc.px(root.ref.version.x)
    y: Nc.px(root.ref.version.rule)
    width: Nc.px(root.ref.version.w)
    thickness: Nc.line(Tokens.shape.strokeStrong)
    color: Tokens.color.redMid
  }

  NcLabel {
    x: Nc.px(root.ref.version.x)
    y: Nc.px(root.ref.version.text) - baselineOffset
    text: root.t("menu.version")
    style: "body"
    color: Tokens.color.redMid
  }

  NcHintBar {
    x: Nc.px(root.ref.hints.right) - width
    y: Nc.px(root.ref.hints.y) - height / 2
    fx: root.fx
    model: [{ icon: Qt.resolvedUrl("kit/icons/mouse.svg"), label: root.t("hint.select") }]
  }
}
