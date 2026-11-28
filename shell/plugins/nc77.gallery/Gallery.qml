// Kit gallery: every kit component on a 1920x1080 sheet, one page at a time.
// The last four pages are calibration pages: they fill the screen with one
// reference screen's layout and the gallery's own header steps aside.
// omarchy-shell shell summon nc77.gallery '{"page":3,"fx":"off"}'
pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.Commons as Commons
import qs.Ui
import "kit"

Item {
  id: root

  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null

  property bool opened: false
  property int page: 0
  property bool fx: true
  readonly property var pages: ["type", "colour", "primitives", "controls", "cards", "holo", "settings", "menu", "hub", "dialog"]
  readonly property var pageFiles: ["PageType.qml", "PageColour.qml", "PagePrimitives.qml", "PageControls.qml", "PageCards.qml", "PageHolo.qml", "PageSettings.qml", "PageMenu.qml", "PageHub.qml", "PageDialog.qml"]
  readonly property int specimenPages: 6
  readonly property bool calibration: page >= specimenPages

  function open(payloadJson) {
    var payload = {}
    try {
      payload = JSON.parse(payloadJson || "{}") || {}
    } catch (e) {
      payload = {}
    }
    var n = Math.floor(Number(payload.page))
    if (n >= 1 && n <= root.pages.length) root.page = n - 1
    root.fx = payload.fx !== "off"
    root.opened = true
    Qt.callLater(function() { keys.forceActiveFocus() })
  }

  function close() {
    root.opened = false
  }

  function dismiss() {
    root.opened = false
    if (root.shell && typeof root.shell.hide === "function")
      root.shell.hide((root.manifest && root.manifest.id) || "nc77.gallery")
  }

  function turn(by) {
    root.page = (root.page + by + root.pages.length) % root.pages.length
    keys.forceActiveFocus()
  }

  Commons.Translations {
    id: strings

    directory: Qt.resolvedUrl("i18n")
  }

  OverlayWindow {
    id: panel

    shown: root.opened
    WlrLayershell.namespace: "nc77-gallery"

    readonly property real margin: Nc.px(Tokens.shape.rowPitch)

    // The ground: a red wash from the top down to washEnd, then on to bgDeep.
    NcCutRect {
      id: wash

      width: parent.width
      height: Nc.px(Tokens.shape.washEnd)
      chamfer: 0
      outlineWidth: 0
      fill: Tokens.color.bgRedTop
      fillEnd: Tokens.color.bg
      fillVertical: true
    }

    NcCutRect {
      anchors.top: wash.bottom
      width: parent.width
      height: parent.height - wash.height
      chamfer: 0
      outlineWidth: 0
      fill: Tokens.color.bg
      fillEnd: Tokens.color.bgDeep
      fillVertical: true
    }

    Item {
      id: keys

      anchors.fill: parent
      focus: true
      Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Escape) root.dismiss()
        else if ((event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) && sheet.item instanceof Sheet) (sheet.item as Sheet).focusFirst()
        else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) root.turn(1)
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) root.turn(-1)
        else if (event.key === Qt.Key_F) root.fx = !root.fx
        else return
        event.accepted = true
      }
    }

    Row {
      id: header

      // The labels below take their effects switch from here (Nc.fxOf).
      property bool fx: root.fx

      visible: !root.calibration
      x: panel.margin
      y: Nc.px(Tokens.shape.controlHeight)
      spacing: Nc.px(Tokens.shape.controlHeight)

      NcLabel {
        text: strings.t("title")
        style: "heading"
        color: Tokens.color.red
      }

      Repeater {
        model: root.pages

        NcLabel {
          required property string modelData
          required property int index
          readonly property bool current: index === root.page

          anchors.baseline: parent.children[0].baseline
          text: strings.t("page." + modelData)
          style: "tab"
          color: current ? Tokens.color.cyanHot : Tokens.color.red
          glow: current && root.fx
          glowColor: Tokens.color.cyan
        }
      }
    }

    NcLabel {
      visible: !root.calibration
      anchors.right: parent.right
      anchors.rightMargin: panel.margin
      anchors.baseline: header.baseline
      text: strings.t(root.fx ? "fx.on" : "fx.off") + "    " + strings.t("hint")
      style: "bodyMin"
      color: Tokens.color.redMid
      fx: root.fx
    }

    NcRule {
      id: rule

      visible: !root.calibration
      x: panel.margin
      y: Nc.px(Tokens.shape.barRule.y)
      width: parent.width - panel.margin * 2
      thickness: Nc.line(Tokens.shape.barRule.thickness)
      sag: Nc.px(Tokens.shape.barRule.sagitta)
      fx: root.fx
      glow: root.fx
    }

    Loader {
      id: sheet

      x: root.calibration ? 0 : panel.margin
      y: root.calibration ? 0 : rule.y + Nc.px(Tokens.shape.rowPitch / 2)
      width: parent.width - x * 2
      height: root.calibration ? parent.height : parent.height - y - Nc.px(Tokens.shape.rowPitch / 2)
      source: Qt.resolvedUrl(root.pageFiles[root.page])
      // Keys a focused control does not use still turn the page or close.
      Keys.forwardTo: [keys]
    }

    Binding {
      target: sheet.item
      property: "strings"
      value: strings
      when: sheet.status === Loader.Ready
    }

    Binding {
      target: sheet.item
      property: "fx"
      value: root.fx
      when: sheet.status === Loader.Ready
    }
  }
}
