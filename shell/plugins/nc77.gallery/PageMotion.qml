// Motion: one specimen per kit motion component (DESIGN.md section 6,
// reference/motion/index.md), replaying on a slow loop so a 60 fps recording
// of the page shows each one (tests/scenes/gallery-motion.sh:
// MOTION_SECS=6 tools/shots motion gallery-motion). The first replay starts
// shortly after the page opens. With animations off nothing loops and every
// specimen shows its end state. Value changes (toggle, selector, slider step,
// settings tab) are instant and have no specimen.
pragma ComponentBehavior: Bound
import QtQuick
import qs.Commons as Commons
import "kit"

Sheet {
  id: root

  readonly property real margin: Nc.px(Tokens.shape.rowPitch)
  readonly property real gap: Nc.px(Tokens.shape.rowPitch / 2)
  readonly property real small: Nc.px(Tokens.shape.chamfer.sm)
  readonly property real cell: Nc.px(Tokens.shape.controlWidth)
  readonly property real wide: Nc.px(Tokens.shape.controlWidth + Tokens.shape.rowPitch * 4)
  // Replays: every two toast builds, so each motion has settled before the
  // next one starts.
  readonly property int period: Commons.Style.duration(Tokens.motion.toast.totalMs * 2)
  readonly property var tabStops: [0, 1, 3]

  property int cycle: 0
  property int menuCurrent: 0
  property int rowCurrent: 0
  // The preview specimen's build after its flash.
  property real built: 1

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  // One replay of every specimen.
  function replay() {
    cycle += 1
    menuCurrent = cycle % 3
    rowCurrent = cycle % 2
    tabs.currentIndex = tabStops[cycle % tabStops.length]
    opener.open()
    built = 0
    preview.play()
    reveal.play()
    glitch.play()
  }

  SequentialAnimation {
    // Only while the gallery is on screen; showing it again starts over.
    running: root.period > 0 && root.visible && root.Window.visibility !== Window.Hidden
    loops: Animation.Infinite

    PauseAnimation { duration: Commons.Style.duration(Tokens.motion.maxMs) }
    ScriptAction { script: root.replay() }
    PauseAnimation { duration: root.period / 2 }
    ScriptAction { script: opener.close() }
    PauseAnimation { duration: root.period / 2 }
  }

  Column {
    x: root.margin
    y: root.margin
    spacing: root.margin

    Column {
      spacing: root.small

      NcLabel {
        text: root.t("motion.title")
        style: "heading"
        color: Tokens.color.red
      }

      NcLabel {
        text: root.t("motion.note")
        style: "bodyMin"
        color: Tokens.color.redMid
      }
    }

    Row {
      spacing: root.margin

      Section {
        name: root.t("motion.select")
        width: root.cell

        Item {
          width: root.cell
          height: menuColumn.height

          Column {
            id: menuColumn

            spacing: root.small

            Repeater {
              id: menuItems

              model: 3

              NcMenuItem {
                id: menuItem

                required property int index

                text: root.t("menu." + index)
                selected: menuMover.settled !== null ? menuMover.settled === menuItem : index === root.menuCurrent
                fx: root.fx
                onActivated: root.menuCurrent = index
              }
            }
          }

          NcBracketMove {
            id: menuMover

            anchors.fill: parent
            target: menuItems.count > 0 ? menuItems.itemAt(root.menuCurrent) : null
          }
        }
      }

      Section {
        name: root.t("motion.rows")
        width: root.cell

        Item {
          width: root.cell
          height: rowColumn.height

          Column {
            id: rowColumn

            spacing: root.small

            Repeater {
              id: rowItems

              model: 2

              NcListRow {
                id: listRow

                required property int index

                width: root.cell
                text: root.t("list." + index)
                subtitle: root.t("list.sub." + index)
                selected: rowMover.settled !== null ? rowMover.settled === listRow : index === root.rowCurrent
                fx: root.fx
                onActivated: root.rowCurrent = index
              }
            }
          }

          NcBracketMove {
            id: rowMover

            anchors.fill: parent
            target: rowItems.count > 0 ? rowItems.itemAt(root.rowCurrent) : null
          }
        }
      }

      Column {
        spacing: root.margin

        Section {
          name: root.t("motion.reveal")
          width: root.cell

          NcBlockReveal {
            id: reveal

            text: root.t("motion.toast")
            style: "label"
            color: Tokens.color.gold
            fx: root.fx
            opacity: blink.off ? 0 : 1
            onFinished: blink.play()
          }

          NcBlink {
            id: blink
          }
        }

        Section {
          name: root.t("motion.glitch")
          width: root.cell

          NcLabel {
            id: mark

            text: root.t("motion.logo")
            style: "screenTitle"
            color: Tokens.color.red
            fx: root.fx
          }

          NcSliceGlitch {
            id: glitch

            anchors.fill: mark
            source: mark
            fx: root.fx
          }
        }
      }
    }

    Section {
      name: root.t("motion.tabs")
      width: root.wide * 2

      NcTabStrip {
        id: tabs

        model: [root.t("hub.tab.0"), root.t("hub.tab.1"), root.t("hub.tab.2"), root.t("hub.tab.3"), root.t("hub.tab.4")]
        labelStyle: "hubTab"
        currentStyle: "hubTabOn"
        // Draws the focus underline, as a focused strip does.
        hasCursor: true
        fx: root.fx
      }
    }

    Row {
      spacing: root.margin

      Section {
        name: root.t("motion.unfold")
        width: root.wide

        Item {
          width: root.wide
          height: dialog.height + buttons.height + root.gap + root.small * 2

          // Something behind the dialog, so the dimming shows.
          NcLabel {
            width: parent.width
            text: root.t("card.ask")
            style: "body"
            wrapMode: Text.WordWrap
            color: Tokens.color.redMid
          }

          // The page behind falls to about two thirds of its brightness (8a).
          NcCutRect {
            anchors.fill: parent
            chamfer: 0
            outlineWidth: 0
            fill: Tokens.color.bgDeep
            opacity: opener.dim * opener.fade / 3
          }

          NcCard {
            id: dialog

            x: root.gap
            y: root.small
            width: parent.width - root.gap * 2
            title: root.t("dialog.title")
            unfold: opener
            fx: root.fx

            NcLabel {
              width: parent.width
              text: root.t("dialog.ask")
              style: "message"
              wrapMode: Text.WordWrap
            }
          }

          Row {
            id: buttons

            anchors.right: dialog.right
            y: dialog.y + dialog.height + root.gap
            spacing: root.gap
            opacity: opener.buttons * opener.fade

            NcButton {
              variant: "dialog"
              keyLabel: "ENTER"
              text: root.t("sample.confirm")
              fx: root.fx
            }

            NcButton {
              variant: "dialog"
              keyLabel: "ESC"
              text: root.t("sample.cancel")
              fx: root.fx
            }
          }

          NcUnfold {
            id: opener
          }
        }
      }

      Section {
        name: root.t("motion.preview")
        width: root.cell

        NcCard {
          width: root.cell
          title: root.t("card.title")
          accent: "cyan"
          fx: root.fx
          opacity: preview.on ? 1 : root.built

          NcLabel {
            width: parent.width
            text: root.t("card.note")
            style: "body"
            wrapMode: Text.WordWrap
            color: Tokens.color.paper
          }
        }

        NcPreviewFlash {
          id: preview

          frames: Tokens.motion.toast.previewFlashFrames
          onFinished: build.start()
        }

        NumberAnimation {
          id: build

          target: root
          property: "built"
          from: 0
          to: 1
          duration: Commons.Style.duration(Tokens.motion.dialog.contentFadeMs)
        }
      }
    }
  }
}
