// Calibration: the settings screen, every element where the `graphics`
// reference has it, so the capture can be blended with the screenshot. `ref`
// holds the reference positions in canvas px (reference/measurements.md);
// what is drawn there, and how big it is, is the kit's.
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Sheet {
  id: root

  // Reference positions, not design values: where the screenshot has each
  // element. A line the token lint reads as a size says so.
  readonly property var ref: ({
    // The strip's centre line where it crosses the middle of the screen: the
    // lens lifts its ends (capitals from y 42 at VIDEO, 38 at SOUND; chips 30).
    tabs: { x: 436, y: 51 },  // nc77-lint: allow reference position
    rows: [162, 210, 314, 361, 409, 456, 503, 551, 655, 702, 750, 796],
    labelBaseline: 21,
    bands: [260, 600],
    band: { x: 484, w: 926, text: 495, baseline: 28 },
    scrollbar: { x: 1442, y: 169, h: 661 },
    side: { x: 1489, y: [466, 539], w: 256 },
    defaults: { x: 860, y: 918, w: 200 },
    topRule: { x: 40, y: 70, w: 1840 },  // nc77-lint: allow reference position
    hints: { right: 1828, y: 998 },  // nc77-lint: allow reference position
    micro: [{ x: 40, y: 70 }, { x: 50, y: 1000 }]  // nc77-lint: allow reference position
  })

  // One entry per row of ref.rows: "selector" with its values (translation
  // keys, or the text itself when a single character) and the one shown,
  // "toggle" with on, or "slider" with value in percent.
  readonly property var rows: [
    { kind: "selector", values: ["settings.value.off"].concat(root.levels, ["sample.ultra"]), at: 2 },
    { kind: "selector", values: root.levels, at: 2 },
    { kind: "slider", value: 34 },
    { kind: "toggle", on: false },
    { kind: "toggle", on: false },
    { kind: "toggle", on: false },
    { kind: "toggle", on: true },
    { kind: "selector", values: ["settings.value.off"].concat(root.levels.slice(0, 2)), at: 0 },
    { kind: "toggle", on: false },
    { kind: "toggle", on: false },
    { kind: "selector", values: ["1", "2", "4", "8"], at: 2 },
    { kind: "selector", values: root.levels, at: 0 }
  ]
  readonly property var levels: ["sample.low", "sample.medium", "sample.high"]

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  // The screen is curved (Tokens.shape.lens.menu): the rule across the top
  // bows, and what sits towards the corners slopes.
  NcRule {
    x: Nc.px(root.ref.topRule.x)
    y: Nc.px(root.ref.topRule.y)
    width: Nc.px(root.ref.topRule.w)
    lens: Tokens.shape.lens.menu
    color: Tokens.color.redDark
  }

  NcTilt {
    x: Nc.px(root.ref.micro[0].x)
    y: Nc.px(root.ref.micro[0].y)
    lens: Tokens.shape.lens.menu

    NcMicro {
      seed: "settings"
      lines: 4
      bars: 12
    }
  }

  NcTabStrip {
    lens: Tokens.shape.lens.menu
    x: Nc.px(root.ref.tabs.x)
    y: Nc.px(root.ref.tabs.y) - height / 2
    model: [0, 1, 2, 3, 4, 5, 6, 7].map(function(n) { return root.t("settings.tab." + n) })
    currentIndex: 3
    fx: root.fx
  }

  Repeater {
    model: root.ref.bands

    Item {
      id: band

      required property int modelData
      required property int index

      x: Nc.px(root.ref.band.x)
      y: Nc.px(modelData)
      width: Nc.px(root.ref.band.w)
      height: Nc.px(Tokens.shape.sectionBandHeight)

      NcCutRect {
        anchors.fill: parent
        chamfer: 0
        outlineWidth: 0
        fill: Tokens.color.band
      }

      NcRule {
        width: parent.width
        thickness: Nc.line(Tokens.shape.strokeStrong)
        color: Tokens.color.cyanDim
        fade: Nc.px(Tokens.shape.rule.fadeLength)
      }

      NcLabel {
        x: Nc.px(root.ref.band.text - root.ref.band.x)
        y: Nc.px(root.ref.band.baseline) - baselineOffset
        text: root.t("settings.band." + band.index)
        style: "section"
        color: Tokens.color.paper
      }
    }
  }

  Repeater {
    model: root.rows

    Item {
      id: row

      required property var modelData
      required property int index

      y: Nc.px(root.ref.rows[index])
      width: root.width
      height: Nc.px(Tokens.shape.controlHeight)

      NcLabel {
        x: Nc.px(Tokens.shape.labelColumnX)
        y: Nc.px(root.ref.labelBaseline) - baselineOffset
        text: root.t("settings.row." + row.index)
        style: "body"
      }

      NcSelector {
        x: Nc.px(Tokens.shape.controlColumnX)
        visible: row.modelData.kind === "selector"
        model: (row.modelData.values || []).map(function(key) { return key.length > 1 ? root.t(key) : key })
        currentIndex: row.modelData.at || 0
        fx: root.fx
      }

      NcToggle {
        x: Nc.px(Tokens.shape.controlColumnX)
        visible: row.modelData.kind === "toggle"
        checked: row.modelData.on === true
        fx: root.fx
      }

      NcSlider {
        x: Nc.px(Tokens.shape.controlColumnX)
        visible: row.modelData.kind === "slider"
        from: 60
        to: 120
        value: 60 + (row.modelData.value || 0) / 100 * 60
        fx: root.fx
      }
    }
  }

  NcScrollbar {
    x: Nc.px(root.ref.scrollbar.x)
    y: Nc.px(root.ref.scrollbar.y)
    height: Nc.px(root.ref.scrollbar.h)
    position: 0
    size: 0.36
    fx: root.fx
  }

  Repeater {
    model: root.ref.side.y

    NcTilt {
      id: side

      required property int modelData
      required property int index

      x: Nc.px(root.ref.side.x)
      y: Nc.px(modelData)
      width: Nc.px(root.ref.side.w)
      lens: Tokens.shape.lens.menu

      NcSideButton {
        width: side.width
        text: root.t("settings.side." + side.index)
        keyLabel: side.index === 0 ? "Z" : "X"
        fx: root.fx
      }
    }
  }

  NcButton {
    x: Nc.px(root.ref.defaults.x)
    y: Nc.px(root.ref.defaults.y)
    width: Nc.px(root.ref.defaults.w)
    text: root.t("sample.defaults")
    fx: root.fx
  }

  // The frame ornaments: edge columns, the boxed mark and microtext at the
  // bottom left, the code and arrow at the bottom.
  NcEdges {
    anchors.fill: parent
    seed: "settings"
    lens: Tokens.shape.lens.menu
  }

  NcHintBar {
    lens: Tokens.shape.lens.menu
    x: Nc.px(root.ref.hints.right) - width
    y: Nc.px(root.ref.hints.y) - height / 2
    fx: root.fx
    model: [
      { key: "ESC", label: root.t("hint.close") },
      { key: "F1", label: root.t("settings.hint.restore") },
      { icon: Qt.resolvedUrl("kit/icons/mouse.svg"), label: root.t("hint.select") }
    ]
  }
}
