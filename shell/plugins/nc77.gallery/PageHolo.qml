// The holographic object icons (NcHoloIcon): the six objects with the page's
// effects switch, with effects off, and on a dialog card. Turning to the page
// plays the colour split; F toggles the first and last rows. Against the
// reference: the Dialog page and crops.tsv (holo-icon).
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Item {
  id: root

  property var strings: null
  property bool fx: true

  readonly property var names: ["storage-card", "power-cell", "network-node", "package", "warning-beacon", "display-panel"]
  readonly property real pitch: Nc.px(Tokens.shape.rowPitch)
  readonly property real small: Nc.px(Tokens.shape.chamfer.sm)
  readonly property real box: Nc.px(Tokens.shape.holo.size)

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  component Caption: NcLabel {
    style: "bodyMin"
    color: Tokens.color.redMid
  }

  // The six objects in a row, each with its name under it.
  component Objects: Row {
    id: objects

    property bool fx: true

    spacing: root.pitch

    Repeater {
      model: root.names

      Column {
        id: cell

        required property string modelData

        spacing: root.small

        NcHoloIcon {
          name: cell.modelData
          fx: objects.fx
        }

        Caption {
          width: root.box
          horizontalAlignment: Text.AlignHCenter
          text: cell.modelData
        }
      }
    }
  }

  Section {
    name: "NcHoloIcon"
    width: root.width

    Column {
      spacing: root.pitch

      Column {
        spacing: root.small

        Caption {
          text: root.t("holo.fx")
        }

        Objects {
          fx: root.fx
        }
      }

      Column {
        spacing: root.small

        Caption {
          text: root.t("holo.off")
        }

        Objects {
          fx: false
        }
      }

      Column {
        spacing: root.small

        Caption {
          text: root.t("holo.card")
        }

        NcCard {
          id: card

          width: Nc.snap(card.lip + card.padding * 2 + root.box * root.names.length + root.pitch * (root.names.length - 1))
          fx: root.fx

          Objects {
            fx: root.fx
          }
        }
      }
    }
  }
}
