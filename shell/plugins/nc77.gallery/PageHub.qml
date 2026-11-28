// Calibration: the top bar and the list of the `journal` reference: two
// stats, the icon tabs between key chips, the resources, the bar rule, the
// list header and its rows with the first selected. `ref` holds the reference
// positions in canvas px (reference/measurements.md).
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Sheet {
  id: root

  // Reference positions, not design values: where the screenshot has each
  // element. A line the token lint reads as a size says so.
  readonly property var ref: ({
    stats: [{ x: 80, numeral: "1", w: 70 }, { x: 219, numeral: "1", w: 149 }],
    statBaseline: 53,
    statBar: 62,
    tabs: { x: 518, y: 41, w: 887, stops: [0, 161, 324, 483, 649] },
    resources: { weight: 1586, weightText: 1614, count: 1725, countText: 1764, baseline: 58 },
    rule: { x: 51, y: 74, w: 1821 },
    header: { x: 136, y: 225, w: 616, h: 52, lip: 9, text: 167, baseline: 258, arrow: 700 },
    rows: { x: 266, y: [296, 377, 458], w: 485 },
    hints: { right: 1867, y: 1042 }  // nc77-lint: allow reference position
  })

  property int current: 0

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  Repeater {
    model: root.ref.stats

    Item {
      id: stat

      required property var modelData
      required property int index
      readonly property color ink: index === 0 ? Tokens.color.cyanHot : Tokens.color.green

      x: Nc.px(modelData.x)

      NcLabel {
        id: numeral

        y: Nc.px(root.ref.statBaseline) - baselineOffset
        text: stat.modelData.numeral
        style: "stat"
        color: stat.ink
      }

      NcLabel {
        anchors.left: numeral.right
        anchors.leftMargin: Nc.px(Tokens.shape.chamfer.sm)
        // The label's capitals start level with the numeral's top.
        anchors.baseline: numeral.baseline
        anchors.baselineOffset: Nc.snap(capHeight - numeral.capHeight)
        text: root.t("hub.stat." + stat.index)
        style: "heading"
        color: stat.index === 0 ? Tokens.color.cyanSoft : Tokens.color.green
      }

      NcProgress {
        y: Nc.px(root.ref.statBar)
        width: Nc.px(stat.modelData.w)
        value: 0.1
        color: stat.ink
        thickness: Nc.line(Tokens.shape.strokeStrong)
        fx: root.fx
      }
    }
  }

  NcTabStrip {
    x: Nc.px(root.ref.tabs.x)
    y: Nc.px(root.ref.tabs.y) - height / 2
    model: [
      { label: root.t("hub.tab.0"), icon: Qt.resolvedUrl("kit/icons/signal.svg") },
      { label: root.t("hub.tab.1"), icon: Qt.resolvedUrl("kit/icons/grid.svg") },
      { label: root.t("hub.tab.2"), icon: Qt.resolvedUrl("kit/icons/signal.svg") },
      { label: root.t("hub.tab.3"), icon: Qt.resolvedUrl("kit/icons/signal.svg") },
      { label: root.t("hub.tab.4"), icon: Qt.resolvedUrl("kit/icons/signal.svg") }
    ]
    currentIndex: 2
    labelStyle: "hubTab"
    currentStyle: "hubTabOn"
    stops: root.ref.tabs.stops.map(x => Nc.px(x))
    span: Nc.px(root.ref.tabs.w)
    lens: Tokens.shape.lens.hub
    fx: root.fx
  }

  NcIcon {
    id: weight

    x: Nc.px(root.ref.resources.weight)
    anchors.bottom: weightText.baseline
    source: Qt.resolvedUrl("kit/icons/signal.svg")
  }

  NcLabel {
    id: weightText

    x: Nc.px(root.ref.resources.weightText)
    y: Nc.px(root.ref.resources.baseline) - baselineOffset
    text: root.t("hub.weight")
    style: "resource"
  }

  NcIcon {
    id: coin

    x: Nc.px(root.ref.resources.count)
    anchors.bottom: weightText.baseline
    source: Qt.resolvedUrl("kit/icons/grid.svg")
    color: Tokens.color.gold
  }

  NcLabel {
    x: Nc.px(root.ref.resources.countText)
    anchors.baseline: weightText.baseline
    text: root.t("hub.count")
    style: "resource"
  }

  NcRule {
    x: Nc.px(root.ref.rule.x)
    y: Nc.px(root.ref.rule.y)
    width: Nc.px(root.ref.rule.w)
    thickness: Nc.line(Tokens.shape.barRule.thickness)
    lens: Tokens.shape.lens.hub
    glow: root.fx
  }

  NcFrame {
    id: header

    x: Nc.px(root.ref.header.x)
    y: Nc.px(root.ref.header.y)
    width: Nc.px(root.ref.header.w)
    height: Nc.px(root.ref.header.h)
    outline: Tokens.color.panelRed2
    doubleGap: Nc.px(root.ref.header.lip)
    fill: Tokens.color.band

    NcLabel {
      x: Nc.px(root.ref.header.text - root.ref.header.x)
      y: Nc.px(root.ref.header.baseline - root.ref.header.y) - baselineOffset
      text: root.t("hub.header")
      style: "heading"
    }

    NcIcon {
      x: Nc.px(root.ref.header.arrow - root.ref.header.x)
      anchors.verticalCenter: parent.verticalCenter
      source: Qt.resolvedUrl("kit/icons/arrow.svg")
      color: Tokens.color.panelRed2
      rotation: 90
    }
  }

  Repeater {
    id: rows

    model: root.ref.rows.y

    NcListRow {
      id: row

      required property int modelData
      required property int index

      x: Nc.px(root.ref.rows.x)
      y: Nc.px(modelData)
      width: Nc.px(root.ref.rows.w)
      text: root.t("hub.row." + index)
      subtitle: root.t("hub.row.sub." + index)
      tag: index === 0 ? root.t("list.tag") : ""
      icon: Qt.resolvedUrl("kit/icons/signal.svg")
      // The selected look swaps in once the brackets have arrived.
      selected: mover.settled !== null ? mover.settled === row : index === root.current
      fx: root.fx
      onActivated: root.current = index
    }
  }

  // The selection travels between the rows; drawn only while it moves.
  NcBracketMove {
    id: mover

    anchors.fill: parent
    target: rows.count > 0 ? rows.itemAt(root.current) : null
  }

  NcHintBar {
    x: Nc.px(root.ref.hints.right) - width
    y: Nc.px(root.ref.hints.y) - height / 2
    lens: Tokens.shape.lens.hub
    fx: root.fx
    model: [{ key: "ESC", label: root.t("hint.close") }]
  }
}
