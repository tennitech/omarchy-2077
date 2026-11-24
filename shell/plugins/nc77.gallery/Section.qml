// A titled block of a gallery page: the component's name, a rule under it and
// whatever is laid out below.
import QtQuick
import "kit"

Item {
  id: root

  property string name: ""
  default property alias content: body.data
  readonly property real bodyHeight: body.childrenRect.height

  implicitHeight: body.y + bodyHeight

  NcLabel {
    id: title

    text: root.name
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

  Item {
    id: body

    anchors.top: under.bottom
    anchors.topMargin: Nc.px(Tokens.shape.chamfer.sm * 2)
    width: parent.width
  }
}
