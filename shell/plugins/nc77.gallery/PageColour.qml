// Every colour token as a swatch with its name and value.
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Item {
  id: root

  property var strings: null
  property bool fx: true

  readonly property var names: [
    "red", "redHot", "redMid", "redDim", "redRow", "redDark", "redFaint", "glassRed",
    "cyan", "cyanHot", "cyanSoft", "cyanDim", "cyanFaint", "paper", "grey", "gold",
    "yellow", "green", "streetCred", "orange", "magenta", "lime", "teal", "bg",
    "bgDeep", "bgAlt", "bgViolet", "bgRedTop", "field", "fieldAlt", "band", "panelRed1",
    "panelRed2"
  ]
  readonly property int columns: 6
  readonly property real gap: Nc.px(Tokens.shape.chamfer.lg)
  readonly property real cell: Nc.snap((width - gap * (columns - 1)) / columns)

  Grid {
    columns: root.columns
    columnSpacing: root.gap
    rowSpacing: root.gap

    Repeater {
      model: root.names

      Item {
        id: swatch

        required property string modelData
        readonly property color value: Tokens.color[modelData]

        width: root.cell
        height: Nc.px(Tokens.shape.rowPitch * 2 + Tokens.shape.controlHeight)

        NcCutRect {
          id: chip

          width: parent.width
          height: Nc.px(Tokens.shape.rowPitch * 2)
          fill: swatch.value
          outline: Tokens.color.redDark
        }

        NcLabel {
          anchors.top: chip.bottom
          anchors.topMargin: Nc.px(Tokens.shape.chamfer.sm)
          text: swatch.modelData
          style: "bodySm"
          color: Tokens.color.red
        }

        NcLabel {
          anchors.top: chip.bottom
          anchors.topMargin: Nc.px(Tokens.shape.chamfer.sm)
          anchors.right: parent.right
          text: String(swatch.value).toUpperCase()
          style: "bodySm"
          color: Tokens.color.redMid
        }
      }
    }
  }
}
