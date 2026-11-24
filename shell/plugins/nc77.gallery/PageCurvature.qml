// Curvature: the curved screen (Tokens.shape.lens, NcTilt, NcRule.lens) as
// the calibration pages have it, one window per piece: the long rules that
// bow, the side columns and corner widgets that slope towards the screen
// centre, and the text near the left and right edges that leans. Each window
// shows a part of a calibration page at full size, drawn where it is on the
// screen so that it curves as it does there. crops.tsv has the same boxes,
// for the side-by-sides with the reference.
pragma ComponentBehavior: Bound
import QtQuick
import "kit"

// The windows are pictures: the page is not a Sheet, so Tab turns the page
// and does not walk the controls of the pages inside, most of them out of view.
Item {
  id: root

  property var strings: null
  property bool fx: true

  // Page layout, canvas px: where each heading and window sits on this page
  // (`at`) and the part of the screen the window shows (`part`: x, y, w, h).
  readonly property var ref: ({
    margin: 40,
    heads: [40, 450, 710],  // nc77-lint: allow page layout
    views: [
      { page: "PageHub.qml", at: [40, 110], part: [40, 15, 1840, 80] },  // nc77-lint: allow page layout
      { page: "PageSettings.qml", at: [40, 226], part: [40, 15, 1840, 85] },  // nc77-lint: allow page layout
      { page: "PageDialog.qml", at: [40, 347], part: [40, 30, 1840, 70] },  // nc77-lint: allow page layout
      { page: "PageMenu.qml", at: [40, 520], part: [130, 860, 480, 150] },  // nc77-lint: allow page layout
      { page: "PageSettings.qml", at: [560, 520], part: [1400, 960, 480, 70] },  // nc77-lint: allow page layout
      { page: "PageDialog.qml", at: [1080, 520], part: [1440, 960, 440, 90] },  // nc77-lint: allow page layout
      { page: "PageSettings.qml", at: [1560, 520], part: [1490, 460, 280, 140] },  // nc77-lint: allow page layout
      { page: "PageSettings.qml", at: [40, 780], part: [20, 20, 400, 70] },  // nc77-lint: allow page layout
      { page: "PageSettings.qml", at: [500, 780], part: [20, 985, 480, 60] }  // nc77-lint: allow page layout
    ]
  })

  function t(key) {
    return strings ? strings.t(key) : ""
  }

  Repeater {
    model: root.ref.heads

    Section {
      required property int modelData
      required property int index

      x: Nc.px(root.ref.margin)
      y: Nc.px(modelData)
      width: parent.width - x * 2
      name: root.t("curvature.head." + index)
    }
  }

  Repeater {
    model: root.ref.views

    Item {
      id: view

      required property var modelData
      required property int index

      x: Nc.px(modelData.at[0])
      y: Nc.px(modelData.at[1])
      width: Nc.px(modelData.part[2])
      height: Nc.px(modelData.part[3])

      NcLabel {
        anchors.bottom: parent.top
        anchors.bottomMargin: Nc.px(Tokens.shape.chamfer.sm)
        text: root.t("curvature.view." + view.index)
        style: "bodyMin"
        color: Tokens.color.redMid
      }

      Item {
        anchors.fill: parent
        clip: true

        Item {
          // The whole screen, of which the window shows one part: the blocks
          // of the page inside take their place on the lens from here.
          readonly property point lensOrigin: Qt.point(-Tokens.canvas.w / 2, -Tokens.canvas.h / 2)

          x: -Nc.px(view.modelData.part[0])
          y: -Nc.px(view.modelData.part[1])
          width: Nc.px(Tokens.canvas.w)
          height: Nc.px(Tokens.canvas.h)

          Ground {
            anchors.fill: parent
          }

          Loader {
            id: page

            anchors.fill: parent
            source: Qt.resolvedUrl(view.modelData.page)
          }

          Binding {
            target: page.item
            property: "strings"
            value: root.strings
            when: page.status === Loader.Ready
          }

          Binding {
            target: page.item
            property: "fx"
            value: root.fx
            when: page.status === Loader.Ready
          }
        }
      }
    }
  }
}
