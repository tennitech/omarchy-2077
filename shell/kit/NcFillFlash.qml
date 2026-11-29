// Fill flash: the cyan full-row fill that follows a selection's arrival
// (DESIGN.md section 6; reference/motion/index.md 2a and 2d). It belongs to
// hover: it plays over the row and never delays it. Put it over the row's
// plate and under its text, filling the row, and call play() when the row
// becomes the selected one. Nothing is drawn at rest, with animations off
// (Style.duration returns 0) or once it has played.
pragma ComponentBehavior: Bound
import QtQuick
import qs.Commons as Commons

Item {
  id: root

  // "menu": fills top-down in 2 frames, holds, gives way to a dim tint, then
  // clears top-down with the lowest band last (2a). "settings": full in one
  // frame, then fades out to the row's own selected look (2d).
  property string variant: "menu"
  property color color: Tokens.color.cyanSoft
  // The row's corner cuts and raised tab, so the fill keeps its shape.
  property real chamfer: Nc.px(Tokens.shape.chamfer.md)
  property real topLeft: 0
  property real topRight: 0
  property real bottomRight: chamfer
  property real bottomLeft: 0
  property real tabWidth: 0
  property real tabDepth: 0

  readonly property bool running: flash.running

  signal finished()

  // Starts the flash from the beginning (the delay after the arrival first).
  function play() {
    flash.stop()
    band.reset()
    if (Commons.Style.duration(Tokens.motion.fill.delayMs) > 0) flash.start()
  }

  // Ends it at once: nothing drawn.
  function stop() {
    flash.stop()
    band.reset()
  }

  QtObject {
    id: band

    readonly property bool settings: root.variant === "settings"
    // The covered band of the row, as shares of its height from the top,
    // and the strength of the fill.
    property real top: 0
    property real bottom: 0
    property real strength: 0

    function reset() {
      top = 0
      bottom = 0
      strength = 0
    }
  }

  Item {
    id: cover

    y: Nc.snap(band.top * root.height)
    width: root.width
    height: Math.max(0, Nc.snap(band.bottom * root.height) - y)
    visible: band.strength > 0 && height > 0
    opacity: band.strength
    clip: true

    NcCutRect {
      y: -cover.y
      width: root.width
      height: root.height
      chamfer: root.chamfer
      topLeft: root.topLeft
      topRight: root.topRight
      bottomRight: root.bottomRight
      bottomLeft: root.bottomLeft
      tabWidth: root.tabWidth
      tabDepth: root.tabDepth
      fill: root.color
      outlineWidth: 0
      bloom: false
    }
  }

  // Linear throughout: no ease-in anywhere (DESIGN.md section 6).
  SequentialAnimation {
    id: flash

    PauseAnimation { duration: Commons.Style.duration(Tokens.motion.fill.delayMs) }
    PropertyAction { target: band; property: "strength"; value: Tokens.motion.fill.brightAlpha }
    NumberAnimation {
      target: band
      property: "bottom"
      from: 0
      to: 1
      duration: Commons.Style.duration(band.settings ? Tokens.motion.fill.riseSettingsMs : Tokens.motion.fill.riseMs)
    }
    PauseAnimation { duration: Commons.Style.duration(band.settings ? 0 : Tokens.motion.fill.holdMs) }
    // Menu: the bright fill gives way to the dim tint. Settings: it fades out.
    NumberAnimation {
      target: band
      property: "strength"
      to: band.settings ? 0 : Tokens.motion.fill.tintAlpha
      duration: Commons.Style.duration(band.settings ? Tokens.motion.fill.drainSettingsMs : Tokens.motion.fill.tintMs)
    }
    PauseAnimation {
      duration: Commons.Style.duration(band.settings ? 0
        : Tokens.motion.fill.drainMs - Tokens.motion.fill.tintMs - Tokens.motion.fill.clearMs)
    }
    // The tint clears from the top down, the lowest band last.
    NumberAnimation {
      target: band
      property: "top"
      to: 1
      duration: Commons.Style.duration(band.settings ? 0 : Tokens.motion.fill.clearMs)
    }
    ScriptAction {
      script: {
        band.reset()
        root.finished()
      }
    }
  }
}
