// Calibration: the `confirm-save` reference: the dimmed screen with its title
// and bowed rule, the dialog card with its holo icon and two lines of text,
// the two dialog buttons under it and the footer hints. `ref` holds the reference
// positions in canvas px (reference/measurements.md).
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Sheet {
  id: root

  // Reference positions, not design values: where the screenshot has each
  // element. A line the token lint reads as a size says so.
  readonly property var ref: ({
    title: { x: 871, text: 916, baseline: 69 },
    rule: { x: 40, y: 47, w: 1835 },
    card: { x: 620, y: 299, w: 679, h: 122, lip: 46 },
    icon: { x: 707, y: 324, w: 108, h: 65 },
    text: { x: 870, baseline: 331, w: 424 },
    buttons: [{ x: 983, key: "ENTER", label: "sample.confirm" }, { x: 1151, key: "ESC", label: "sample.cancel" }],
    button: { y: 445, w: 163 },
    hints: { right: 1832, y: 1010, gap: 25 }  // nc77-lint: allow reference position
  })

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  // The modal backdrop: the screen behind the dialog goes to near-black.
  NcCutRect {
    anchors.fill: parent
    chamfer: 0
    outlineWidth: 0
    fill: Tokens.color.bgDeep
  }

  NcIcon {
    x: Nc.px(root.ref.title.x)
    anchors.verticalCenter: title.verticalCenter
    source: Qt.resolvedUrl("kit/icons/signal.svg")
    color: Tokens.color.redMid
  }

  NcLabel {
    id: title

    x: Nc.px(root.ref.title.text)
    y: Nc.px(root.ref.title.baseline) - baselineOffset
    text: root.t("dialog.title")
    style: "screenTitle"
    color: Tokens.color.redMid
  }

  NcRule {
    x: Nc.px(root.ref.rule.x)
    y: Nc.px(root.ref.rule.y)
    width: Nc.px(root.ref.rule.w)
    lens: Tokens.shape.lens.dialog
    color: Tokens.color.redMid
  }

  NcCard {
    id: card

    x: Nc.px(root.ref.card.x)
    y: Nc.px(root.ref.card.y)
    width: Nc.px(root.ref.card.w)
    height: Nc.px(root.ref.card.h)
    lip: Nc.px(root.ref.card.lip)
    fx: root.fx
  }

  // The storage card, centred on the reference icon (108x65 of ink in a
  // Tokens.shape.holo.size box).
  NcHoloIcon {
    x: Nc.snap(Nc.px(root.ref.icon.x + root.ref.icon.w / 2) - width / 2)
    y: Nc.snap(Nc.px(root.ref.icon.y + root.ref.icon.h / 2) - height / 2)
    name: "storage-card"
  }

  NcLabel {
    x: Nc.px(root.ref.text.x)
    y: Nc.px(root.ref.text.baseline) - baselineOffset
    width: Nc.px(root.ref.text.w)
    text: root.t("dialog.ask")
    style: "message"
    wrapMode: Text.WordWrap
  }

  Repeater {
    model: root.ref.buttons

    NcButton {
      required property var modelData

      x: Nc.px(modelData.x)
      y: Nc.px(root.ref.button.y)
      width: Nc.px(root.ref.button.w)
      text: root.t(modelData.label)
      variant: "dialog"
      keyLabel: modelData.key
      fx: root.fx
    }
  }

  NcHintBar {
    x: Nc.px(root.ref.hints.right) - width
    y: Nc.px(root.ref.hints.y) - height / 2
    spacing: Nc.px(root.ref.hints.gap)
    lens: Tokens.shape.lens.dialog
    fx: root.fx
    model: [
      { icon: Qt.resolvedUrl("kit/icons/mouse.svg"), label: root.t("hint.select") },
      { key: "X", label: root.t("dialog.hint.remove") },
      { key: "ESC", label: root.t("hint.close") }
    ]
  }
}
