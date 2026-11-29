// Specimens for the hub's NETWORK tab: NcListRow with its value, lock mark
// and strength bars in every state, the bars at each level, and NcConfirm
// asking for a password (its `input` field) at rest.
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Sheet {
  id: root

  readonly property var looks: ["rest", "hover", "focus", "pressed", "selected", "disabled"]
  readonly property real pitch: Nc.px(Tokens.shape.rowPitch)
  readonly property real small: Nc.px(Tokens.shape.chamfer.sm)
  readonly property real gutter: pitch * 3
  readonly property real rowWidth: Nc.px(Tokens.shape.controlColumnX + Tokens.shape.controlWidth - Tokens.shape.settings.bandText)

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  function forced(name) {
    return name === "hover" || name === "focus" || name === "pressed" ? name : ""
  }

  Column {
    spacing: root.pitch

    Section {
      name: "NcListRow: value, lock, strength"
      width: root.gutter + root.rowWidth

      Column {
        spacing: root.small

        Repeater {
          model: root.looks

          Item {
            id: cell

            required property string modelData
            required property int index

            width: root.gutter + root.rowWidth
            height: Nc.px(Tokens.shape.controlHeight)

            NcLabel {
              anchors.verticalCenter: parent.verticalCenter
              text: root.t("state." + cell.modelData)
              style: "bodyMin"
              color: Tokens.color.redMid
            }

            NcListRow {
              x: root.gutter
              width: root.rowWidth
              height: parent.height
              text: root.t("network.row." + cell.index % 3)
              value: cell.index === 0 ? root.t("network.connected") : ""
              active: cell.index === 0
              locked: cell.index % 3 !== 2
              bars: 4 - cell.index % 5
              fx: root.fx
              showAs: root.forced(cell.modelData)
              selected: cell.modelData === "selected"
              enabled: cell.modelData !== "disabled"
            }
          }
        }
      }
    }

    Section {
      name: "NcSignal"
      width: root.gutter + root.rowWidth

      Row {
        x: root.gutter
        spacing: root.pitch

        Repeater {
          model: Tokens.shape.strength.bars + 1

          NcSignal {
            required property int index

            level: index
            color: Tokens.color.cyan
          }
        }
      }
    }

    Section {
      id: ask

      name: "NcConfirm: input"
      width: root.width

      Item {
        width: ask.width
        height: Nc.px(Tokens.shape.dialog.h + Tokens.shape.dialog.button.top + Tokens.shape.controlHeight)

        NcConfirm {
          anchors.fill: parent
          cardY: 0
          dim: 0
          shown: true
          kind: "confirm"
          icon: "network-node"
          input: "password"
          text: root.t("network.ask")
          placeholder: root.t("network.password")
          confirmText: root.t("network.connect")
          cancelText: root.t("sample.cancel")
          fx: root.fx
        }
      }
    }
  }
}
