// The gallery's ground: a red wash from the top down to washEnd, then on to
// bgDeep.
import QtQuick
import "kit"

Item {
  NcCutRect {
    id: wash

    width: parent.width
    height: Nc.px(Tokens.shape.washEnd)
    chamfer: 0
    outlineWidth: 0
    fill: Tokens.color.bgRedTop
    fillEnd: Tokens.color.bg
    fillVertical: true
  }

  NcCutRect {
    anchors.top: wash.bottom
    width: parent.width
    height: parent.height - wash.height
    chamfer: 0
    outlineWidth: 0
    fill: Tokens.color.bg
    fillEnd: Tokens.color.bgDeep
    fillVertical: true
  }
}
