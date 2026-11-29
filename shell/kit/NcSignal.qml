// Strength bars: Tokens.shape.strength.bars bars rising left to right, the
// first `level` of them lit in `color`, the rest dim. A network row's
// strength (NcListRow bars).
pragma ComponentBehavior: Bound
import QtQuick

Item {
  id: root

  // Lit bars, 0 to Tokens.shape.strength.bars.
  property int level: 0
  property color color: Tokens.color.red
  property color dimColor: Tokens.color.redDark

  readonly property var spec: Tokens.shape.strength
  readonly property real barWidth: Nc.px(spec.w)
  readonly property real gap: Nc.px(spec.gap)

  // A strength 0..1 (or 0..100) as lit bars: any signal lights the first.
  function levelOf(strength: real): int {
    let s = strength > 1 ? strength / 100 : strength
    if (!(s > 0)) return 0
    return Math.max(1, Math.min(spec.bars, Math.ceil(s * spec.bars)))
  }

  implicitWidth: spec.bars * barWidth + (spec.bars - 1) * gap
  implicitHeight: Nc.px(spec.h)

  Repeater {
    model: root.spec.bars

    Rectangle {
      required property int index

      x: index * (root.barWidth + root.gap)
      width: root.barWidth
      height: Nc.snap(root.height * (index + 1) / root.spec.bars)
      y: root.height - height
      color: index < root.level ? root.color : root.dimColor
    }
  }
}
