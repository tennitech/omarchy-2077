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
  // Another fixed pattern of offsets for another number.
  property real seed: 0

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

  // One pass (shaders/glitch.frag): the bands, and under them red parted
  // one way and cyan the other, at the glow strength (the reference fringe
  // was not measured).
  ShaderEffect {
    width: root.width
    height: root.height
    visible: root.running

    property Item source: capture
    readonly property real pixelWidth: width * Nc.dpr
    readonly property real bands: Math.max(1, root.bands)
    readonly property real at: root.step
    readonly property real remain: root.remain
    readonly property real seed: root.seed
    readonly property real maxOffset: root.maxOffset * Nc.dpr
    readonly property real split: root.split * Nc.dpr
    readonly property real splitAlpha: Tokens.shape.glow.alpha
    readonly property color red: Tokens.color.red
    readonly property color cyan: Tokens.color.cyan

    fragmentShader: Qt.resolvedUrl("shaders/glitch.frag.qsb")
  }

  SequentialAnimation {
    id: glitch

    PropertyAction { target: track; property: "t"; value: 0 }
    NumberAnimation { target: track; property: "t"; to: 1; duration: Commons.Style.duration(Tokens.motion.glitchIn.ms) }
    ScriptAction { script: root.finished() }
  }
}
