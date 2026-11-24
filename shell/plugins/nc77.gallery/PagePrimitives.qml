// The drawing primitives of DESIGN.md section 4, one group each.
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

Item {
  id: root

  property var strings: null
  property bool fx: true

  readonly property int columns: 4
  readonly property real gap: Nc.px(Tokens.shape.rowPitch / 2)
  readonly property real cellWidth: Nc.snap((width - gap * (columns - 1)) / columns)
  readonly property real cellHeight: Nc.snap((height - gap * 2) / 3)
  readonly property real fieldWidth: Math.min(cellWidth, Nc.px(Tokens.shape.controlWidth))
  readonly property real fieldHeight: Nc.px(Tokens.shape.controlHeight)
  readonly property real toggleHeight: Nc.px(Tokens.shape.toggleHeight)
  readonly property real half: Nc.px((Tokens.shape.controlWidth - Tokens.shape.toggleGap) / 2)
  readonly property real pitch: Nc.px(Tokens.shape.rowPitch)
  readonly property real small: Nc.px(Tokens.shape.chamfer.sm)

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  component Group: Item {
    id: group

    property string name: ""
    default property alias content: body.data

    width: root.cellWidth
    height: root.cellHeight

    NcLabel {
      id: title

      text: group.name
      style: "section"
      color: Tokens.color.paper
    }

    NcRule {
      id: under

      anchors.top: title.bottom
      width: parent.width
      color: Tokens.color.cyanDim
      fade: Nc.px(Tokens.shape.rule.fadeLength)
    }

    Column {
      id: body

      anchors.top: under.bottom
      anchors.topMargin: root.small * 2
      width: parent.width
      spacing: root.small * 2
    }
  }

  Grid {
    columns: root.columns
    columnSpacing: root.gap
    rowSpacing: root.gap

    Group {
      name: "NcCutRect"

      Specimen {
        caption: root.t("cutrect.field")
        width: root.fieldWidth
        height: root.pitch + root.small

        NcCutRect {
          width: root.fieldWidth
          height: root.fieldHeight
          chamfer: Nc.px(Tokens.shape.chamfer.field)
          fill: Tokens.color.field
          fillEnd: Tokens.color.fieldAlt
          outline: Tokens.color.redDark
        }
      }

      Specimen {
        caption: root.t("cutrect.solid")
        width: root.fieldWidth
        height: root.pitch + root.small

        NcCutRect {
          width: root.half
          height: root.toggleHeight
          chamfer: Nc.px(Tokens.shape.chamfer.toggle)
          bottomRight: 0
          bottomLeft: chamfer
          fill: Tokens.color.redDim
          outline: Tokens.color.red
        }

        NcCutRect {
          x: root.half + Nc.px(Tokens.shape.toggleGap)
          width: root.half
          height: root.toggleHeight
          chamfer: Nc.px(Tokens.shape.chamfer.toggle)
          fill: Tokens.color.cyan
          outlineWidth: 0
        }
      }

      Specimen {
        caption: root.t("cutrect.corners")
        width: root.fieldWidth
        height: root.pitch * 2

        NcCutRect {
          width: root.half
          height: root.pitch + root.small * 2
          chamfer: Nc.px(Tokens.shape.chamfer.lg)
          topLeft: chamfer
          fill: Tokens.color.redFaint
          outline: Tokens.color.red
          outlineWidth: Nc.line(Tokens.shape.strokeStrong)
          scan: root.fx
        }

        NcCutRect {
          x: root.half + Nc.px(Tokens.shape.toggleGap)
          width: root.half
          height: root.pitch + root.small * 2
          chamfer: Nc.px(Tokens.shape.chamfer.sm)
          topLeft: chamfer
          topRight: chamfer
          bottomLeft: chamfer
          fill: Tokens.color.glassRed
          fillEnd: Tokens.color.bg
          fillVertical: true
          outline: Tokens.color.cyan
          scan: root.fx
        }
      }
    }

    Group {
      name: "NcFrame"

      Specimen {
        caption: root.t("frame.double")
        width: root.fieldWidth
        height: root.pitch * 2 - root.small

        NcFrame {
          width: root.fieldWidth
          height: root.pitch + root.small
          outline: Tokens.color.panelRed2
          doubleGap: Nc.px(Tokens.shape.chamfer.md - Tokens.shape.stroke)
          doubleCount: 2
          notchLength: Nc.px(Tokens.shape.chamfer.md * 2)
          notchDepth: Nc.px(Tokens.shape.strokeStrong)

          NcLabel {
            x: Nc.px(Tokens.shape.controlHeight)
            anchors.verticalCenter: parent.verticalCenter
            text: root.t("sample.caps")
            style: "heading"
          }
        }
      }

      Specimen {
        caption: root.t("frame.tab")
        width: root.fieldWidth
        height: root.pitch * 2 - root.small

        NcFrame {
          width: Nc.px(Tokens.shape.controlWidth / 2 + Tokens.shape.controlHeight)
          height: root.pitch
          outline: Tokens.color.redDark
          tabWidth: Nc.px(Tokens.shape.rowPitch + Tokens.shape.chamfer.lg)
          tabDepth: Nc.px(Tokens.shape.strokeStrong * 2)
          doubleGap: Nc.px(Tokens.shape.chamfer.sm)
          notchLength: Nc.px(Tokens.shape.chamfer.md * 2)
          notchDepth: Nc.px(Tokens.shape.strokeStrong)
          fill: Tokens.color.field
          fillEnd: Tokens.color.fieldAlt

          NcLabel {
            anchors.centerIn: parent
            text: root.t("sample.caps")
            style: "control"
            color: Tokens.color.cyan
          }
        }
      }

      Specimen {
        caption: root.t("frame.card")
        width: root.fieldWidth
        height: root.pitch * 2

        NcFrame {
          width: root.fieldWidth
          height: root.pitch + root.small * 2
          fill: Tokens.color.redFaint
          outline: Tokens.color.red
          outlineWidth: Nc.line(Tokens.shape.strokeStrong)
          bottomLeft: Nc.px(Tokens.shape.chamfer.sm)
          doubleGap: Nc.px(Tokens.shape.rowPitch)
          doubleWidth: Nc.line(Tokens.shape.stroke)
          lipFill: Tokens.color.redRow
        }
      }
    }

    Group {
      name: "NcBrackets"

      Row {
        spacing: root.pitch

        Specimen {
          caption: root.t("brackets.thin")
          width: root.pitch * 3
          height: root.pitch * 3

          NcBrackets {
            width: root.pitch * 2
            height: root.pitch * 2
            thickness: Nc.line(Tokens.shape.stroke)
          }
        }

        Specimen {
          caption: root.t("brackets.thick")
          width: root.pitch * 3
          height: root.pitch * 3

          NcBrackets {
            width: root.pitch * 2 + root.small * 2
            height: root.pitch * 2

            NcCutRect {
              anchors.fill: parent
              z: -1
              chamfer: Nc.px(Tokens.shape.chamfer.lg)
              fill: Tokens.color.panelRed1
              outline: Tokens.color.redDark
              scan: root.fx
            }
          }
        }
      }
    }

    Group {
      name: "NcRule"

      Repeater {
        model: [
          { key: "rule.plain" },
          { key: "rule.strong", strong: true, glow: true },
          { key: "rule.sag", strong: true, glow: true, sag: Tokens.shape.barRule.sagitta },
          { key: "rule.fade", fade: Tokens.shape.rule.fadeLength, cyan: true },
          { key: "rule.notch", notches: true }
        ]

        Specimen {
          id: ruleCell
          required property var modelData

          caption: root.t(ruleCell.modelData.key)
          width: root.cellWidth
          height: root.fieldHeight + root.small

          NcRule {
            width: parent.width
            color: ruleCell.modelData.cyan ? Tokens.color.cyanDim : Tokens.color.red
            thickness: Nc.line(ruleCell.modelData.strong ? Tokens.shape.strokeStrong : Tokens.shape.stroke)
            sag: Nc.px(ruleCell.modelData.sag || 0)
            fade: Nc.px(ruleCell.modelData.fade || 0)
            notches: ruleCell.modelData.notches === true
            glow: ruleCell.modelData.glow === true && root.fx
          }
        }
      }
    }

    Group {
      name: "NcScan"

      Row {
        spacing: root.small * 2

        Repeater {
          model: [
            { key: "scan.off", strength: 0 },
            { key: "scan.on", strength: 1 },
            { key: "scan.strong", strength: 3 },
            { key: "scan.glass", strength: 8, glass: true }
          ]

          Specimen {
            id: scanCell
            required property var modelData

            caption: root.t(scanCell.modelData.key)
            width: Nc.snap((root.cellWidth - root.small * 6) / 4)
            height: root.pitch * 4

            NcCutRect {
              width: parent.width
              height: root.pitch * 3
              fill: scanCell.modelData.glass ? Tokens.color.panelRed2 : Tokens.color.redFaint
              fillEnd: scanCell.modelData.glass ? Tokens.color.glassRed : Tokens.color.redFaint
              fillVertical: true
              outline: Tokens.color.redMid

              NcScan {
                active: root.fx && scanCell.modelData.strength > 0
                strength: scanCell.modelData.strength
                rows: scanCell.modelData.rows || 1
                lineColor: scanCell.modelData.glass ? Tokens.color.bgAlt : Tokens.color.bgDeep
              }
            }
          }
        }
      }
    }

    Group {
      name: "NcGlow"

      Specimen {
        caption: root.t("glow.text")
        width: root.cellWidth
        height: root.pitch * 2

        Row {
          spacing: root.pitch

          NcLabel {
            text: root.t("sample.caps")
            style: "tab"
            color: Tokens.color.cyanHot
            glow: root.fx
            glowColor: Tokens.color.cyan
          }

          NcLabel {
            text: root.t("sample.number")
            style: "stat"
            color: Tokens.color.cyanHot
            glow: root.fx
            glowColor: Tokens.color.cyan
          }
        }
      }

      Specimen {
        caption: root.t("glow.shape")
        width: root.cellWidth
        height: root.pitch * 2

        NcGlow {
          anchors.fill: lit
          target: lit
          color: Tokens.color.cyan
          active: root.fx
        }

        NcCutRect {
          id: lit

          x: root.small * 2
          y: root.small
          width: root.half
          height: root.fieldHeight
          fill: Tokens.color.cyan
          outlineWidth: 0
        }

        NcGlow {
          anchors.fill: litFrame
          target: litFrame
          color: Tokens.color.red
          active: root.fx
        }

        NcFrame {
          id: litFrame

          x: root.half + root.pitch
          y: root.small
          width: root.half - root.pitch
          height: root.fieldHeight
          outlineWidth: Nc.line(Tokens.shape.strokeStrong)
        }
      }
    }

    Group {
      name: "NcLabel"

      Repeater {
        model: [
          { style: "menu", sample: "sample.caps", color: Tokens.color.red },
          { style: "menu", sample: "sample.caps", color: Tokens.color.cyan },
          { style: "section", sample: "sample.mixed", color: Tokens.color.paper },
          { style: "body", sample: "sample.mixed", color: Tokens.color.red },
          { style: "control", sample: "sample.mixed", color: Tokens.color.cyan },
          { style: "micro", sample: "sample.mixed", color: Tokens.color.redMid }
        ]

        NcLabel {
          required property var modelData

          text: root.t(modelData.sample)
          style: modelData.style
          color: modelData.color
        }
      }
    }

    Group {
      name: "NcMicro"

      Specimen {
        caption: root.t("micro.text")
        width: root.cellWidth
        height: root.pitch + root.small * 2

        NcMicro {
          seed: "gallery-a"
          lines: 3
          chars: 44
        }
      }

      Specimen {
        caption: root.t("micro.bars")
        width: root.cellWidth
        height: root.pitch * 2

        Row {
          spacing: root.pitch / 2

          NcMicro {
            seed: "gallery-b"
            lines: 2
            chars: 30
            bars: 36
            color: Tokens.color.red
          }

          NcMicro {
            seed: "gallery-c"
            lines: 4
            chars: 18
            bars: 20
            color: Tokens.color.cyanDim
          }
        }
      }
    }

    Group {
      name: "NcIcon"

      Specimen {
        caption: root.t("icon.tint")
        width: root.cellWidth
        height: root.pitch * 3

        Row {
          spacing: root.small * 3

          Repeater {
            model: [
              { file: "arrow", color: Tokens.color.red, scale: 1 },
              { file: "signal", color: Tokens.color.cyan, scale: 1 },
              { file: "grid", color: Tokens.color.gold, scale: 1 },
              { file: "arrow", color: Tokens.color.cyan, scale: 2 },
              { file: "signal", color: Tokens.color.red, scale: 2 },
              { file: "grid", color: Tokens.color.green, scale: 3 }
            ]

            NcIcon {
              required property var modelData

              source: Qt.resolvedUrl("kit/icons/" + modelData.file + ".svg")
              color: modelData.color
              size: Nc.px(Tokens.shape.iconSize * modelData.scale)
            }
          }
        }
      }
    }
  }
}
