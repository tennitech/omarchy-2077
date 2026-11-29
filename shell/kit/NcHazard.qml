// Hazard stripes: a field of one colour crossed by slanted stripes of another
// (attention: the lip of the ATTENTION card; a critical toast). Clipped to
// its own bounds. Not an NcControl.
pragma ComponentBehavior: Bound
import QtQuick

Item {
  id: root

  // The field; transparent draws none.
  property color fill: Tokens.color.red
  // The stripes.
  property color stripe: Tokens.color.bg
  // Distance from one stripe to the next, across them.
  property real pitch: Nc.px(Tokens.shape.toast.hazard)
  // Share of the pitch a stripe covers.
  property real duty: 0.5
  // Slant of the stripes from the vertical, in degrees.
  property real angle: 45

  readonly property real reach: width + height

  clip: true

  Rectangle {
    anchors.fill: parent
    color: root.fill
  }

  Repeater {
    model: root.pitch > 0 ? Math.ceil(root.reach * 2 / root.pitch) + 1 : 0

    Rectangle {
      required property int index

      x: -root.reach / 2 + index * root.pitch
      y: (root.height - height) / 2
      width: Math.max(Nc.line(Tokens.shape.stroke), root.pitch * root.duty)
      height: root.reach * 2
      rotation: root.angle
      color: root.stripe
      antialiasing: true
    }
  }
}
