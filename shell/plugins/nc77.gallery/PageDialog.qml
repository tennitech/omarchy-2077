// Calibration: the `confirm-save` reference: the dimmed screen with its title
// and bowed rule, the dialog (NcConfirm: the card with its holo icon and two
// lines of text, the two dialog buttons under it) and the footer hints. `ref`
// holds the reference positions in canvas px (reference/measurements.md); the
// dialog's own layout is Tokens.shape.dialog.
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
    card: { y: 299 },  // nc77-lint: allow reference position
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

  // The dialog itself, at rest where the reference has its card; its own
  // backdrop is the page's. Answering it plays the close and opens it again.
  NcConfirm {
    id: dialog

    anchors.fill: parent
    cardY: Nc.px(root.ref.card.y)
    dim: 0
    shown: true
    icon: "storage-card"
    text: root.t("dialog.ask")
    confirmText: root.t("sample.confirm")
    cancelText: root.t("sample.cancel")
    fx: root.fx
    onClosed: Qt.callLater(dialog.open)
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
