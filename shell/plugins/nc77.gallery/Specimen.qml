// One gallery cell: a caption above whatever is being shown.
import QtQuick
import "kit"

Item {
  id: root

  property string caption: ""
  default property alias content: holder.data

  NcLabel {
    id: label

    text: root.caption
    style: "bodyMin"
    color: Tokens.color.redMid
  }

  Item {
    id: holder

    anchors.top: label.bottom
    anchors.topMargin: Nc.px(Tokens.shape.chamfer.sm)
    anchors.bottom: parent.bottom
    width: parent.width
  }
}
