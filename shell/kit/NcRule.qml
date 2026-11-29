// Horizontal rule: 1 or 2px, optionally bowed (a circular arc with the given
// sagitta, or the one the curved screen gives it), faded at the ends, notched
// at the ends, glowing.
pragma ComponentBehavior: Bound
import QtQuick
import "cut.js" as Cut

Item {
  id: root

  property color color: Tokens.color.red
  property real thickness: Nc.line(Tokens.shape.stroke)
  // Sagitta of the bow: positive sags at the centre, negative rises. With a
  // `lens` (one of Tokens.shape.lens) it is what the curved screen gives a
  // level line of this width at this height.
  property real sag: lens ? Nc.snap(Nc.lensBow(lens, Qt.point(0, ends), width)) : 0
  property var lens: null
  // Height from the screen centre of the centre line through the rule's
  // ends, the height lensBow takes. It is found without reading `sag`, so it
  // cannot loop: `level` is that line at the item's top. Above the centre
  // the band bows down from its ends, so they sit there. Below it the band
  // rises from its ends, drawn |sag| lower; solving ends = level + |sag| with
  // |sag| = ends * g / (1 + g) gives ends = level * (1 + g).
  readonly property real level: lens ? Nc.fromCentre(root, width / 2, thickness / 2).y : 0
  readonly property real ends: level > 0 ? level * (1 + Nc.lensK(lens) * width * width / 4) : level
  // Length at each end over which the line fades in from nothing; 0 is no
  // fade. Tokens.shape.rule.fadeLength is the section-rule value.
  property real fade: 0
  readonly property real fadeShare: width > 0 ? Math.min(0.5, fade / width) : 0
  // Short thicker blocks under both ends.
  property bool notches: false
  property real notchLength: Nc.px(Tokens.shape.rule.notch)
  // Effects switch, taken from the nearest ancestor that has one.
  property bool fx: Nc.fxOf(root)
  // The wide light of a lit control.
  property bool glow: false
  // The soft halo of a bright line: on for bright colours while effects are on.
  property bool bloom: fx && Nc.lit(color)

  readonly property var bandPoints: Cut.band(width, thickness, sag, Nc.px(Tokens.shape.chamfer.sm))
  readonly property color clear: Qt.rgba(color.r, color.g, color.b, 0)

  // A colour as the painter takes it, alpha kept.
  function css(c: color): string {
    return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + c.a + ")"
  }

  onBandPointsChanged: paint.requestPaint()
  onColorChanged: paint.requestPaint()
  onFadeShareChanged: paint.requestPaint()

  implicitHeight: thickness * (notches ? 3 : 1) + Math.abs(sag)

  NcGlow {
    anchors.fill: line
    target: line
    color: root.color
    soft: !root.glow
    active: root.glow || root.bloom
  }

  Item {
    id: line

    anchors.fill: parent

    // Painted, not a Shape. A rule bows a few px over hundreds, and along so
    // shallow a slope the curve renderer's edge smoothing leaves flat runs with
    // short blends between them (hub bands at 2px: the line's weight swung
    // between 360 and 480 along its length). The painter weighs every pixel
    // by the area the band covers, so the weight is even and the slope reads
    // as one curve, and a thickness between whole pixels is drawn as such.
    Canvas {
      id: paint

      // A whole number of rows and one to spare: the painter's surface has
      // whole pixels, and a rule 1.4px thick on a whole-pixel bow would
      // lose its lowest part-row exactly where the bow is deepest.
      width: parent.width
      height: Math.ceil(parent.height) + 1
      onPaint: {
        const ctx = paint.getContext("2d")
        const p = root.bandPoints
        ctx.reset()
        if (p.length < 3 || paint.width <= 0)
          return
        const g = ctx.createLinearGradient(0, 0, paint.width, 0)
        g.addColorStop(0, root.css(root.fade > 0 ? root.clear : root.color))
        g.addColorStop(root.fadeShare, root.css(root.color))
        g.addColorStop(1 - root.fadeShare, root.css(root.color))
        g.addColorStop(1, root.css(root.fade > 0 ? root.clear : root.color))
        ctx.fillStyle = g
        ctx.beginPath()
        ctx.moveTo(p[0].x, p[0].y)
        for (let i = 1; i < p.length; i++)
          ctx.lineTo(p[i].x, p[i].y)
        ctx.closePath()
        ctx.fill()
      }
    }

    Repeater {
      model: root.notches ? 2 : 0

      Rectangle {
        required property int index

        color: root.color
        x: index === 0 ? 0 : root.width - width
        y: root.sag < 0 ? -root.sag : 0
        width: root.notchLength
        height: root.thickness * 3
      }
    }
  }
}
