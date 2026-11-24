// The settings controls, each in every state: rest, hover, keyboard focus,
// pressed, selected, disabled. Hover, focus and pressed are forced with
// showAs so the sheet is the same with no pointer on it; Tab walks the real
// focus through every control.
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Sheet {
  id: root

  readonly property var looks: ["rest", "hover", "focus", "pressed", "selected", "disabled"]
  readonly property real gap: Nc.px(Tokens.shape.rowPitch / 2)
  readonly property real pitch: Nc.px(Tokens.shape.rowPitch)
  readonly property real small: Nc.px(Tokens.shape.chamfer.sm)
  readonly property real gutter: pitch * 2
  readonly property real field: Nc.px(Tokens.shape.controlWidth)
  readonly property real stateWidth: Nc.snap((width - gutter - gap * (looks.length - 1)) / looks.length)

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  function forced(name) {
    return name === "hover" || name === "focus" || name === "pressed" ? name : ""
  }

  function focusFirst() {
    firstControl.forceActiveFocus(Qt.TabFocusReason)
  }

  // The state names down the left edge, one per row of `step`.
  component StateNames: Column {
    id: names

    property real step: root.pitch

    Repeater {
      model: root.looks

      Item {
        id: cell

        required property string modelData

        width: root.gutter
        height: names.step

        NcLabel {
          anchors.verticalCenter: parent.verticalCenter
          anchors.verticalCenterOffset: -(cell.height - Nc.px(Tokens.shape.controlHeight)) / 2
          text: root.t("state." + cell.modelData)
          style: "bodyMin"
          color: Tokens.color.redMid
        }
      }
    }
  }

  // The state names across the top, one per column of stateWidth.
  component StateHeads: Row {
    x: root.gutter
    spacing: root.gap

    Repeater {
      model: root.looks

      NcLabel {
        required property string modelData

        width: root.stateWidth
        text: root.t("state." + modelData)
        style: "bodyMin"
        color: Tokens.color.redMid
      }
    }
  }

  component RowName: NcLabel {
    width: root.gutter
    style: "bodyMin"
    color: Tokens.color.redMid
    wrapMode: Text.WordWrap
  }

  Column {
    width: parent.width
    spacing: root.gap

    // Selector, toggle, slider and text field: a column each, a state per row.
    Row {
      spacing: root.gap

      Section {
        name: " "
        width: root.gutter - root.gap

        StateNames {}
      }

      Section {
        name: "NcSelector"
        width: root.field

        Column {
          Repeater {
            model: root.looks

            Item {
              id: selectorCell

              required property string modelData
              required property int index

              width: root.field
              height: root.pitch

              NcSelector {
                id: selector

                model: [root.t("sample.low"), root.t("sample.medium"), root.t("sample.high"), root.t("sample.ultra")]
                currentIndex: selectorCell.index % 4
                fx: root.fx
                showAs: root.forced(selectorCell.modelData)
                selected: selectorCell.modelData === "selected"
                enabled: selectorCell.modelData !== "disabled"
              }
            }
          }
        }
      }

      Section {
        name: "NcToggle"
        width: root.field

        Column {
          Repeater {
            model: root.looks

            Item {
              id: toggleCell

              required property string modelData
              required property int index

              width: root.field
              height: root.pitch

              NcToggle {
                checked: toggleCell.index % 2 === 1
                fx: root.fx
                showAs: root.forced(toggleCell.modelData)
                selected: toggleCell.modelData === "selected"
                enabled: toggleCell.modelData !== "disabled"
              }
            }
          }
        }
      }

      Section {
        name: "NcSlider"
        width: root.field

        Column {
          Repeater {
            model: root.looks

            Item {
              id: sliderCell

              required property string modelData
              required property int index

              width: root.field
              height: root.pitch

              NcSlider {
                value: [59, 0, 25, 80, 100, 40][sliderCell.index]
                fx: root.fx
                showAs: root.forced(sliderCell.modelData)
                selected: sliderCell.modelData === "selected"
                enabled: sliderCell.modelData !== "disabled"
              }
            }
          }
        }
      }

      Section {
        id: textSection

        name: "NcTextField"
        width: root.width - root.gutter - root.field * 3 - root.gap * 3

        Column {
          Repeater {
            model: root.looks

            Item {
              id: textCell

              required property string modelData
              required property int index

              width: textSection.width
              height: root.pitch

              NcTextField {
                width: parent.width
                text: textCell.index % 2 === 1 ? root.t("sample.text") : ""
                placeholder: root.t("sample.placeholder")
                fx: root.fx
                hasCursor: textCell.modelData === "focus"
                showAs: root.forced(textCell.modelData)
                selected: textCell.modelData === "selected"
                enabled: textCell.modelData !== "disabled"
              }
            }
          }
        }
      }
    }

    // Buttons: a row each, a state per column.
    Section {
      name: "NcButton, NcSideButton"
      width: parent.width

      Column {
        spacing: root.small * 2

        StateHeads {}

        Row {
          spacing: root.gap
          x: 0

          RowName { text: root.t("button.outline"); anchors.verticalCenter: parent.verticalCenter; width: root.gutter - root.gap }

          Repeater {
            model: root.looks

            Item {
              id: outlineCell

              required property string modelData
              required property int index

              width: root.stateWidth
              height: outline.height

              NcButton {
                id: outline

                text: root.t("sample.defaults")
                fx: root.fx
                showAs: root.forced(outlineCell.modelData)
                selected: outlineCell.modelData === "selected"
                enabled: outlineCell.modelData !== "disabled"
              }
            }
          }
        }

        Row {
          spacing: root.gap

          RowName { text: root.t("button.primary"); anchors.verticalCenter: parent.verticalCenter; width: root.gutter - root.gap }

          Repeater {
            model: root.looks

            Item {
              id: primaryCell

              required property string modelData

              width: root.stateWidth
              height: primary.height

              NcButton {
                id: primary

                text: root.t("sample.apply")
                variant: "primary"
                fx: root.fx
                showAs: root.forced(primaryCell.modelData)
                selected: primaryCell.modelData === "selected"
                enabled: primaryCell.modelData !== "disabled"
              }
            }
          }
        }

        Row {
          spacing: root.gap

          RowName { text: root.t("button.dialog"); anchors.verticalCenter: parent.verticalCenter; width: root.gutter - root.gap }

          Repeater {
            model: root.looks

            Item {
              id: dialogCell

              required property string modelData

              width: root.stateWidth
              height: dialog.height

              NcButton {
                id: dialog

                text: root.t("sample.confirm")
                variant: "dialog"
                keyLabel: "F"
                fx: root.fx
                showAs: root.forced(dialogCell.modelData)
                selected: dialogCell.modelData === "selected"
                enabled: dialogCell.modelData !== "disabled"
              }
            }
          }
        }

        Row {
          spacing: root.gap

          RowName { text: root.t("button.side"); anchors.verticalCenter: parent.verticalCenter; width: root.gutter - root.gap }

          Repeater {
            model: root.looks

            Item {
              id: sideCell

              required property string modelData
              required property int index

              width: root.stateWidth
              height: side.height

              NcSideButton {
                id: side

                width: Math.min(parent.width, Nc.px(Tokens.shape.controlWidth / 2 + Tokens.shape.controlHeight - Tokens.shape.chamfer.md))
                text: root.t("sample.side")
                keyLabel: "X"
                icon: sideCell.index % 2 === 1 ? Qt.resolvedUrl("kit/icons/grid.svg") : ""
                fx: root.fx
                showAs: root.forced(sideCell.modelData)
                selected: sideCell.modelData === "selected"
                enabled: sideCell.modelData !== "disabled"
              }
            }
          }
        }
      }
    }

    // Tabs, key hints, progress and scrollbars.
    Row {
      spacing: root.gap * 2

      Section {
        name: "NcTabStrip"
        width: tabs.width

        Column {
          id: tabs

          spacing: root.small * 2

          NcTabStrip {
            id: firstControl

            model: [root.t("tab.sound"), root.t("tab.display"), root.t("tab.keyboard"), root.t("tab.network")]
            currentIndex: 1
            fx: root.fx
          }

          NcTabStrip {
            model: [root.t("tab.sound"), root.t("tab.display"), root.t("tab.keyboard"), root.t("tab.network")]
            currentIndex: 2
            showAs: "focus"
            fx: root.fx
          }

          NcTabStrip {
            model: [root.t("tab.sound"), root.t("tab.display"), root.t("tab.keyboard"), root.t("tab.network")]
            enabled: false
            fx: root.fx
          }

          NcTabStrip {
            model: [
              { label: root.t("tab.apps"), icon: Qt.resolvedUrl("kit/icons/grid.svg") },
              { label: root.t("tab.network"), icon: Qt.resolvedUrl("kit/icons/signal.svg") },
              { label: root.t("tab.sound"), icon: Qt.resolvedUrl("kit/icons/arrow.svg"), enabled: false }
            ]
            prevKey: "Q"
            nextKey: "E"
            fx: root.fx
          }
        }
      }

      Section {
        name: "NcKeyChip, NcHintBar"
        width: hints.width

        Column {
          id: hints

          spacing: root.small * 3

          Row {
            spacing: root.small * 2

            NcKeyChip { label: "1" }
            NcKeyChip { label: "F" }
            NcKeyChip { label: "F1" }
            NcKeyChip { label: "ESC" }
            NcKeyChip { icon: Qt.resolvedUrl("kit/icons/mouse.svg") }
            NcKeyChip { label: "C"; pressed: true }
            NcKeyChip { label: "Z"; color: Tokens.color.cyanDim }
            NcKeyChip { label: "R"; color: Tokens.color.red }
          }

          NcHintBar {
            fx: root.fx
            model: [
              { key: "F1", label: root.t("hint.help") },
              { key: "C", label: root.t("hint.close") },
              { icon: Qt.resolvedUrl("kit/icons/mouse.svg"), label: root.t("hint.select") }
            ]
          }

          NcHintBar {
            fx: root.fx
            model: [
              { key: "F", label: root.t("hint.apply"), enabled: false },
              { key: "ESC", label: root.t("hint.close") }
            ]
          }

          NcHintBar {
            fx: root.fx
            enabled: false
            model: [
              { key: "F1", label: root.t("hint.help") },
              { key: "C", label: root.t("hint.close") }
            ]
          }
        }
      }

      Section {
        name: "NcProgress"
        width: Nc.px(Tokens.shape.controlWidth - Tokens.shape.rowPitch * 2)

        Column {
          width: parent.width
          spacing: root.small * 3

          NcProgress { width: parent.width; value: 0.35; fx: root.fx }
          NcProgress { width: parent.width; value: 0.62; showLabel: true; fx: root.fx }
          NcProgress { width: parent.width; value: 0.8; showLabel: true; caution: true; fx: root.fx }
          NcProgress { width: parent.width; value: 1; color: Tokens.color.green; showLabel: true; fx: root.fx }
          NcProgress { width: parent.width; value: 0.5; showLabel: true; enabled: false; fx: root.fx }
        }
      }

      Section {
        name: "NcScrollbar"
        width: bars.width

        Row {
          id: bars

          spacing: root.gap

          Repeater {
            model: root.looks

            Column {
              id: barCell

              required property string modelData
              required property int index

              spacing: root.small

              NcLabel {
                text: root.t("state." + barCell.modelData)
                style: "bodyMin"
                color: Tokens.color.redMid
              }

              NcScrollbar {
                height: root.pitch * 3
                position: barCell.index / 10
                size: 0.4
                fx: root.fx
                showAs: root.forced(barCell.modelData)
                selected: barCell.modelData === "selected"
                enabled: barCell.modelData !== "disabled"
              }
            }
          }
        }
      }
    }
  }
}
