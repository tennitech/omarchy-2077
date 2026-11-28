// A block on the curved screen: its content is drawn sloped the way the
// screen curves at that place (Tokens.shape.lens), as a small turn about the
// Y axis towards the screen centre would. One wrapper per block (a rule, a
// label, a key hint, a corner widget): the slope depends on where the block
// sits, and inside one wrapper it is the same everywhere. Input is mapped
// through. With effects on, bright edges part into red and blue by the
// lens's fringe.
pragma ComponentBehavior: Bound
import QtQuick

Item {
  id: root

  default property alias content: pane.data
  // One of Tokens.shape.lens; none draws the content flat.
  property var lens: null
  // The flat layout this block is one part of (a row of tabs, a hint bar):
  // the block is moved up or down by as much as the curve differs between
  // its own place and the middle of that layout, so the row follows the
  // curve and its middle stays where it was put. None leaves the block where
  // it is, for one placed by a position read off the curved screen.
  property Item group: null
  // Effects switch, taken from the nearest ancestor that has one.
  property bool fx: Nc.fxOf(root)

  // Centre of the block from the centre of the screen.
  readonly property point at: lens ? Nc.fromCentre(root, width / 2, height / 2) : Qt.point(0, 0)
  readonly property real slope: Nc.lensSlope(lens, at)
  // Whether the content may be drawn sheared: any block on a curved lens.
  // Kit text inside reads it through Nc.shearOf() and draws its glyphs as
  // outlines (Text.QtRendering), which stay smooth under a shear; native
  // glyphs stair-step there. It is not `slope !== 0` on purpose: the slope
  // depends on the block's width, which depends on how its text is drawn,
  // and that would be a binding loop.
  readonly property bool sheared: Nc.lensK(lens) !== 0
  readonly property real rise: group ? Nc.snap(Nc.lensLift(lens, at) - Nc.lensLift(lens, Nc.fromCentre(group, group.width / 2, group.height / 2))) : 0
  // What the block's corner is short of a whole device pixel: the fringe's
  // texture is drawn on the pixel grid, so it is not resampled.
  readonly property point nudge: Qt.point(Nc.snap(at.x - width / 2) - (at.x - width / 2), Nc.snap(at.y - height / 2) - (at.y - height / 2))
  // Red and blue each move half the fringe, in logical px.
  readonly property real split: lens && fx ? lens.fringe / 2 : 0
  // Room around the block for what the slope and the glows push outside it.
  readonly property real pad: Nc.px(Tokens.shape.glow.reach) + Math.ceil(Math.abs(slope) * width / 2)

  implicitWidth: pane.childrenRect.x + pane.childrenRect.width
  implicitHeight: pane.childrenRect.y + pane.childrenRect.height

  Item {
    id: body

    x: -root.pad
    y: -root.pad
    width: root.width + root.pad * 2
    height: root.height + root.pad * 2
    // The fringe is drawn from a texture of the block; without it the
    // content is drawn sheared directly. The shear is applied inside the
    // texture (by `bend`) and the texture itself is only moved, onto the
    // device pixel grid, so the content is rasterised once, already sheared,
    // and never resampled afterwards.
    layer.enabled: root.split > 0
    layer.smooth: true
    layer.effect: ShaderEffect {
      // How far the red channel is read towards the screen edge and the blue
      // towards its centre, in texture coordinates.
      readonly property vector2d shift: Qt.vector2d(root.split * root.at.x / body.width, root.split * root.at.y / body.height)

      fragmentShader: Qt.resolvedUrl("shaders/fringe.frag.qsb")
    }
    transform: Translate {
      x: body.layer.enabled ? root.nudge.x : 0
      y: (body.layer.enabled ? root.nudge.y : 0) + root.rise
    }

    Item {
      id: bend

      width: body.width
      height: body.height
      // Vertical shear about the block's centre: verticals stay vertical.
      transform: Matrix4x4 {
        matrix: Qt.matrix4x4(1, 0, 0, 0,
                             root.slope, 1, 0, -root.slope * body.width / 2,
                             0, 0, 1, 0,
                             0, 0, 0, 1)
      }

      Item {
        id: pane

        x: root.pad
        y: root.pad
        width: root.width
        height: root.height
      }
    }
  }
}
