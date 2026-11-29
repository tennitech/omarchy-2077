// The kit's line glyphs (icons/*.svg) at the hub tab and bar sizes, each in
// its resting and live colour, the pip row (NcPips) in each state, and the
// parts of a notification toast (NcHazard, NcBanner, NcPortrait, NcCountChip).
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Item {
  id: root

  property var strings: null
  property bool fx: true

  readonly property real pitch: Nc.px(Tokens.shape.rowPitch)
  readonly property real gap: Nc.px(Tokens.shape.rowPitch / 2)
  readonly property var kinds: ["terminal", "browser", "files", "editor", "media", "chat", "app", "empty"]
  readonly property var status: ["signal", "signal-off", "ethernet", "volume", "volume-mute", "battery", "battery-charge", "memory", "media", "update", "arrow", "grid", "chevron", "attention", "plus"]

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  component Glyph: Column {
    id: glyph

    property string file: ""
    property color ink: Tokens.color.red
    property real size: Nc.px(Tokens.shape.tabIconSize)

    width: root.pitch * 2
    spacing: Nc.px(Tokens.shape.chamfer.sm)

    NcIcon {
      source: Qt.resolvedUrl("kit/icons/" + glyph.file + ".svg")
      color: glyph.ink
      size: glyph.size
    }

    NcLabel {
      text: glyph.file
      style: "bodyMin"
      color: Tokens.color.redMid
    }
  }

  Column {
    width: parent.width
    spacing: root.gap

    Section {
      name: root.t("glyphs.tabs")
      width: parent.width
      height: implicitHeight

      Column {
        spacing: root.gap

        Row {
          Repeater {
            model: root.kinds

            Glyph {
              required property string modelData

              file: "ws-" + modelData
            }
          }
        }

        Row {
          Repeater {
            model: root.kinds

            Glyph {
              required property string modelData

              file: "ws-" + modelData + "-on"
              ink: Tokens.color.cyanHot
            }
          }
        }
      }
    }

    Section {
      name: root.t("glyphs.status")
      width: parent.width
      height: implicitHeight

      Row {
        Repeater {
          model: root.status

          Glyph {
            required property string modelData
            required property int index

            file: modelData
            size: Nc.px(Tokens.shape.iconSize)
            ink: modelData.indexOf("battery") === 0 ? Tokens.color.gold : index % 3 === 1 ? Tokens.color.cyan : Tokens.color.red
          }
        }
      }
    }

    Section {
      name: "NcPips"
      width: parent.width
      height: implicitHeight

      Row {
        spacing: root.pitch * 2

        Specimen {
          caption: root.t("pips.cyan")
          width: root.pitch * 6
          height: root.pitch

          NcPips {
            model: [1, 1, 2, 0, 0, 0, 0, 0]
          }
        }

        Specimen {
          caption: root.t("pips.stream")
          width: root.pitch * 6
          height: root.pitch

          NcPips {
            model: [1, 2, 0, 0, 0]
            color: Tokens.color.streetCred
            dimColor: Tokens.color.cyanDim
          }
        }

        Specimen {
          caption: root.t("pips.red")
          width: root.pitch * 6
          height: root.pitch

          NcPips {
            model: [2, 0, 1, 0, 1, 0]
            color: Tokens.color.red
            dimColor: Tokens.color.redMid
          }
        }
      }
    }

    Section {
      name: "NcHazard  NcBanner  NcPortrait  NcCountChip"
      width: parent.width
      height: implicitHeight

      Row {
        spacing: root.pitch

        Specimen {
          caption: "NcHazard"
          width: root.pitch * 3
          height: root.pitch * 4

          NcHazard {
            width: Nc.px(Tokens.shape.toast.lip)
            height: root.pitch * 3
          }
        }

        Specimen {
          caption: "NcBanner"
          width: Nc.px(Tokens.shape.toast.w) + root.pitch
          height: root.pitch * 4

          NcBanner {
            icon: Qt.resolvedUrl("kit/icons/chevron.svg")
            text: "Backup complete"
            detail: "1204 files"
          }
        }

        Specimen {
          caption: "NcPortrait"
          width: root.pitch * 6
          height: root.pitch * 4

          Row {
            spacing: root.gap

            NcPortrait {
              letter: "R"
            }

            NcPortrait {
              frame: "brackets"
              color: Tokens.color.gold
              size: Nc.px(Tokens.shape.toast.icon)
              glyph: "\u{f0e7}"
            }
          }
        }

        Specimen {
          caption: "NcCountChip"
          width: root.pitch * 3
          height: root.pitch * 4

          NcCountChip {
            count: 2
          }
        }
      }
    }
  }
}
