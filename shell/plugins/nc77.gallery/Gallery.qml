// Kit gallery: every kit component on a 1920x1080 sheet, one page at a time.
// The pages after the first five are calibration pages: they fill the screen
// with one reference screen's layout (Curvature with the curved parts of all
// four) and the gallery's own header steps aside. The pages after those (Holo,
// then Motion, the last) are specimen pages again, added at the end so the
// others keep their numbers; Glyphs, after Motion, came later still.
// omarchy-shell shell summon nc77.gallery '{"page":3,"fx":"off"}'
// With "confirm" ({"confirm":{"text":"..."}}) it shows no page: the confirm
// dialog live over the desktop (LiveConfirm.qml), and `omarchy-shell
// nc77.gallery state` reports it.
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
  readonly property var pages: ["type", "colour", "primitives", "controls", "cards", "settings", "menu", "hub", "dialog", "curvature", "holo", "motion", "glyphs", "network"]
  readonly property var pageFiles: ["PageType.qml", "PageColour.qml", "PagePrimitives.qml", "PageControls.qml", "PageCards.qml", "PageSettings.qml", "PageMenu.qml", "PageHub.qml", "PageDialog.qml", "PageCurvature.qml", "PageHolo.qml", "PageMotion.qml", "PageGlyphs.qml", "PageNetwork.qml"]
  readonly property int specimenPages: 5
  // Specimen pages added after the calibration pages, so their numbers stay put.
  readonly property var laterSpecimens: ["holo", "motion", "glyphs", "network"]
  readonly property bool calibration: page >= specimenPages && laterSpecimens.indexOf(pages[page]) < 0
  // The payload's "confirm" while the live dialog is up, else null.
  property var confirm: null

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
    root.confirm = payload.confirm && typeof payload.confirm === "object" ? payload.confirm : null
    root.opened = true
    if (root.confirm) Qt.callLater(function() { live.start(root.confirm) })
    else Qt.callLater(function() { keys.forceActiveFocus() })
  }

  function close() {
    root.opened = false
    root.confirm = null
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

    Ground {
      anchors.fill: parent
      visible: !root.confirm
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

      visible: !root.calibration && !root.confirm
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
      visible: !root.calibration && !root.confirm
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

      visible: !root.calibration && !root.confirm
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
      visible: !root.confirm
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

    LiveConfirm {
      id: live

      anchors.fill: parent
      visible: !!root.confirm
      texts: strings
      fx: root.fx
      onDone: root.dismiss()
    }
  }

  Commons.ShellIpc {
    target: "nc77.gallery"

    // What is up, and for the live dialog where it is and how it was answered.
    function state(): string {
      const d = live.dialog
      return JSON.stringify({
        opened: root.opened,
        page: root.page + 1,
        confirm: {
          shown: d.shown,
          focus: d.current === 0 ? "confirm" : "cancel",
          activeFocus: d.activeFocus,
          result: live.last,
          card: [d.cardRect.x, d.cardRect.y, d.cardRect.width, d.cardRect.height],
          confirmAt: [Math.round(d.confirmAt.x), Math.round(d.confirmAt.y)],
          cancelAt: [Math.round(d.cancelAt.x), Math.round(d.cancelAt.y)]
        }
      })
    }
  }
}
