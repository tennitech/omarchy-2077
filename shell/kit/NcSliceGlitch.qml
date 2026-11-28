// Slice glitch with colour split: the source arrives cut into horizontal
// bands pushed sideways, with red and cyan copies parted behind it, settling
// whole after Tokens.motion.glitchIn.ms (reference/motion/index.md 1b, the
// pause-menu logo 44574 to 44581).
//
// FOR THE LOGO OR WORDMARK ONLY. The reference splits colour nowhere else:
// not on rows, tabs, dialogs, submenus or toasts (DESIGN.md section 6). Do not
// use it as a general "appear" effect.
//
// Place it as a sibling over the source with the same bounds and call play().
// While it plays the source is hidden and drawn here instead; at rest nothing
// is drawn and the source shows as it is. It is an effect: with effects off
// (fx) or animations off it does not play.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import qs.Commons as Commons

Item {
  id: root

  property Item source: null
  property bool fx: Nc.fxOf(root)
  // Horizontal bands the source is cut into, and how many times their
  // offsets change while it plays.
  property int bands: Tokens.motion.glitchIn.steps
  property int steps: Tokens.motion.glitchIn.steps
  property real maxOffset: Nc.px(Tokens.motion.glitchIn.maxOffsetPx)
  property real split: Nc.px(Tokens.motion.glitchIn.rgbSplitPx)

  readonly property bool running: glitch.running
  // Which step it is on; the offsets shrink to nothing over the steps.
  readonly property int step: Math.min(steps - 1, Math.floor(track.t * steps))
  readonly property real remain: 1 - step / steps

  signal finished()

  function play() {
    glitch.stop()
    track.t = 1
    if (fx && source && Commons.Style.duration(Tokens.motion.glitchIn.ms) > 0) glitch.start()
    else root.finished()
  }

  function stop() {
    glitch.stop()
    track.t = 1
  }

  // A fixed pseudo-random value in -1..1 for a band at a step, so the same
  // glitch plays every time.
  function jitter(band: int, at: int): real {
    const v = Math.sin((band + 1) * 12.9898 + (at + 1) * 78.233) * 43758.5453
    return (v - Math.floor(v)) * 2 - 1
  }

  QtObject {
    id: track

    property real t: 1
  }

  ShaderEffectSource {
    id: capture

    width: root.width
    height: root.height
    sourceItem: root.running ? root.source : null
    hideSource: root.running
    live: true
    visible: false
  }

  // Colour split: red parted one way, cyan the other, under the bands, at
  // the glow strength (the reference fringe was not measured).
  MultiEffect {
    x: -root.split * root.remain
    width: root.width
    height: root.height
    visible: root.running
    source: capture
    colorization: 1
    colorizationColor: Tokens.color.red
    opacity: Tokens.shape.glow.alpha
  }

  MultiEffect {
    x: root.split * root.remain
    width: root.width
    height: root.height
    visible: root.running
    source: capture
    colorization: 1
    colorizationColor: Tokens.color.cyan
    opacity: Tokens.shape.glow.alpha
  }

  Repeater {
    model: root.running ? root.bands : 0

    Item {
      id: slice

      required property int index

      y: Nc.snap(root.height * index / root.bands)
      width: root.width
      height: Nc.snap(root.height * (index + 1) / root.bands) - y
      clip: true

      ShaderEffect {
        // The default shaders draw `source` as it is.
        property Item source: capture

        x: Nc.snap(root.maxOffset * root.remain * root.jitter(slice.index, root.step))
        y: -slice.y
        width: root.width
        height: root.height
      }
    }
  }

  SequentialAnimation {
    id: glitch

    PropertyAction { target: track; property: "t"; value: 0 }
    NumberAnimation { target: track; property: "t"; to: 1; duration: Commons.Style.duration(Tokens.motion.glitchIn.ms) }
    ScriptAction { script: root.finished() }
  }
}
