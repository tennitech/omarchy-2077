// Menu rows, list rows, tiles and cards, each in every state. Hover, focus
// and pressed are forced with showAs; Tab walks the real focus through them.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "kit"

Sheet {
  id: root

  readonly property var looks: ["rest", "hover", "focus", "pressed", "selected", "disabled"]
  readonly property real gap: Nc.px(Tokens.shape.rowPitch / 2)
  readonly property real pitch: Nc.px(Tokens.shape.rowPitch)
  readonly property real small: Nc.px(Tokens.shape.chamfer.sm)
  readonly property real gutter: pitch * 2
  readonly property real field: Nc.px(Tokens.shape.controlWidth)
  readonly property real rowWidth: field + Nc.px(Tokens.shape.controlHeight - Tokens.shape.chamfer.sm)

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  function forced(name) {
    return name === "hover" || name === "focus" || name === "pressed" ? name : ""
  }

  component StateName: NcLabel {
    width: root.gutter - root.gap
    style: "bodyMin"
    color: Tokens.color.redMid
  }

  Row {
    spacing: root.gap * 2

    Column {
      spacing: root.gap

      Section {
        name: "NcMenuItem"
        width: root.gutter + menu.width

        Column {
          id: menu

          x: root.gutter
          spacing: root.small

          Repeater {
            model: root.looks

            NcMenuItem {
              id: item

              required property string modelData
              required property int index

              text: root.t("menu." + index)
              fx: root.fx
              showAs: root.forced(modelData)
              selected: modelData === "selected"
              enabled: modelData !== "disabled"

              StateName {
                x: -root.gutter
                anchors.verticalCenter: parent.verticalCenter
                text: root.t("state." + item.modelData)
              }
            }
          }

          // A checked choice: the ON tag at rest and selected.
          Repeater {
            model: ["rest", "selected"]

            NcMenuItem {
              id: tagged

              required property string modelData

              text: root.t("menu.tag")
              tag: root.t("tag.on")
              fx: root.fx
              selected: modelData === "selected"

              StateName {
                x: -root.gutter
                anchors.verticalCenter: parent.verticalCenter
                text: root.t("state.tag." + tagged.modelData)
              }
            }
          }
        }
      }

      Section {
        name: "NcTile"
        width: tiles.width

        Row {
          id: tiles

          spacing: root.gap

          Repeater {
            model: root.looks

            Column {
              id: tileCell

              required property string modelData
              required property int index

              spacing: root.small

              NcLabel {
                text: root.t("state." + tileCell.modelData)
                style: "bodyMin"
                color: Tokens.color.redMid
              }

              NcTile {
                icon: tileCell.index === 1 ? "" : Qt.resolvedUrl(tileCell.index % 2 ? "kit/icons/signal.svg" : "kit/icons/grid.svg")
                // Hover shows a full-colour image (an app's own icon) instead.
                image: tileCell.index === 1 ? Qt.resolvedUrl("kit/icons/holo/package.svg") : ""
                text: tileCell.index < 3 ? "" : root.t("tile.caption")
                badge: tileCell.index === 2 || tileCell.index === 4 ? "x2" : ""
                fx: root.fx
                showAs: root.forced(tileCell.modelData)
                selected: tileCell.modelData === "selected"
                enabled: tileCell.modelData !== "disabled"
              }
            }
          }
        }
      }

      // The current wallpaper, as the hub's Graphics tab shows it.
      Section {
        name: "NcThumb"
        width: thumbs.width

        Row {
          id: thumbs

          spacing: root.gap

          Repeater {
            model: ["rest", "hover", "focus", "disabled"]

            Column {
              id: thumbCell

              required property string modelData

              spacing: root.small

              NcLabel {
                text: root.t("state." + thumbCell.modelData)
                style: "bodyMin"
                color: Tokens.color.redMid
              }

              NcThumb {
                source: "file://" + Quickshell.env("HOME") + "/.local/state/omarchy/current/background"
                fx: root.fx
                showAs: root.forced(thumbCell.modelData)
                enabled: thumbCell.modelData !== "disabled"
              }
            }
          }
        }
      }
    }

    Column {
      spacing: root.gap

      Section {
        name: "NcListRow"
        width: root.gutter + root.rowWidth

        Column {
          x: root.gutter
          spacing: root.small

          Repeater {
            model: root.looks

            NcListRow {
              id: row

              required property string modelData
              required property int index

              width: root.rowWidth
              text: root.t("list." + index % 3)
              subtitle: root.t("list.sub." + index % 3)
              tag: index === 4 || index === 1 ? root.t("list.tag") : ""
              icon: index % 2 ? Qt.resolvedUrl("kit/icons/signal.svg") : ""
              fx: root.fx
              showAs: root.forced(modelData)
              selected: modelData === "selected"
              enabled: modelData !== "disabled"

              StateName {
                x: -root.gutter
                anchors.verticalCenter: parent.verticalCenter
                text: root.t("state." + row.modelData)
              }
            }
          }

          // One-line rows in a scrolling list with its scrollbar.
          Item {
            width: root.rowWidth
            height: root.pitch * 3 + root.small * 2

            Flickable {
              id: list

              property int current: 1

              // Scroll just far enough to show a row that took keyboard focus.
              function reveal(row) {
                if (row.y < contentY) contentY = row.y
                else if (row.y + row.height > contentY + height) contentY = row.y + row.height - height
              }

              width: parent.width - root.gap
              height: parent.height
              contentHeight: rows.height
              clip: true
              boundsBehavior: Flickable.StopAtBounds

              Column {
                id: rows

                spacing: root.small

                Repeater {
                  model: 6

                  NcListRow {
                    required property int index

                    width: list.width
                    text: root.t("list." + index % 3)
                    selected: index === list.current
                    fx: root.fx
                    onActivated: list.current = index
                    onActiveFocusChanged: if (activeFocus) list.reveal(this)
                  }
                }
              }
            }

            NcScrollbar {
              anchors.right: parent.right
              height: parent.height
              flickable: list
              fx: root.fx
            }
          }

          // A message list (messages-2): titles cyan at rest, a group's gold
          // count after its name, the tag right after the title.
          NcListRow {
            width: root.rowWidth
            text: root.t("list.0")
            count: "3"
            cool: true
            fx: root.fx
          }

          NcListRow {
            width: root.rowWidth
            text: root.t("list.1")
            tag: root.t("list.tag")
            tagAfter: true
            cool: true
            selected: true
            fx: root.fx
          }
        }
      }

      // Readings and key bindings, as the hub's Power and Key Bindings tabs
      // show them: a reading with its level, one key, a chord with an
      // alternative, and a reading disabled.
      Section {
        name: "NcReadout"
        width: root.gutter + root.rowWidth

        Column {
          x: root.gutter
          spacing: root.small

          NcReadout { text: "87%"; level: 0.87; fx: root.fx }
          NcReadout { chords: [[{ label: "E" }]]; fx: root.fx }
          NcReadout { chords: [[{ label: "SUPER" }, { label: "W" }], [{ label: "SUPER" }, { label: "Q" }]]; fx: root.fx }
          NcReadout { text: "40%"; level: 0.4; enabled: false; fx: root.fx }
        }
      }
    }

    Section {
      id: cards

      name: "NcCard"
      width: root.width - x

      Column {
        width: parent.width
        spacing: root.gap

        NcCard {
          id: ask

          width: parent.width
          fx: root.fx

          NcLabel {
            width: parent.width
            text: root.t("card.ask")
            style: "body"
            wrapMode: Text.WordWrap
          }
        }

        Row {
          anchors.right: parent.right
          spacing: Nc.px(Tokens.shape.toggleGap)

          NcButton {
            variant: "dialog"
            keyLabel: "F"
            text: root.t("sample.confirm")
            fx: root.fx
          }

          NcButton {
            variant: "dialog"
            keyLabel: "C"
            text: root.t("sample.cancel")
            fx: root.fx
          }
        }

        NcCard {
          width: parent.width
          title: root.t("card.title")
          accent: "cyan"
          fx: root.fx

          NcLabel {
            width: parent.width
            text: root.t("card.note")
            style: "bodySm"
            color: Tokens.color.paper
            wrapMode: Text.WordWrap
          }
        }

        NcCard {
          width: parent.width
          title: root.t("card.title")
          lip: 0
          fx: root.fx

          Column {
            width: parent.width
            spacing: root.small * 2

            NcLabel {
              width: parent.width
              text: root.t("card.note")
              style: "bodySm"
              wrapMode: Text.WordWrap
            }

            NcProgress {
              width: parent.width
              value: 0.62
              showLabel: true
              fx: root.fx
            }
          }
        }

        NcCard {
          width: parent.width
          title: root.t("card.title")
          enabled: false
          fx: root.fx

          NcLabel {
            width: parent.width
            text: root.t("card.off")
            style: "bodySm"
            color: Tokens.color.redDark
            wrapMode: Text.WordWrap
          }
        }
      }
    }
  }
}
