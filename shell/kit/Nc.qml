// Scale and pixel snapping for the kit. Stateless (ADR-001: one copy per
// plugin): everything is derived from the focused monitor.
pragma Singleton
import QtQuick
import Quickshell.Hyprland

QtObject {
  readonly property var monitor: Hyprland.focusedMonitor
  // Device pixels per logical pixel, fractional scales included.
  readonly property real dpr: monitor && monitor.scale > 0 ? monitor.scale : 1
  // Logical pixels per canvas pixel: output height over the 1080 canvas.
  readonly property real s: monitor && monitor.height > 0 ? monitor.height / dpr / Tokens.canvas.h : 1

  // Values DESIGN.md section 4 gives that design/tokens.json does not hold yet.
  // They are derived from existing tokens here, in one place, until the T04
  // tokens: PR adds them; nothing else in the kit derives a size.
  readonly property real bracketArm: Tokens.shape.chamfer.md + Tokens.shape.strokeStrong
  readonly property real iconSize: Tokens.shape.keyChip.size
  readonly property real ruleNotch: Tokens.shape.chamfer.lg
  readonly property real grainAlpha: Tokens.fx.filmGrain.subtle

  // Snaps a logical length or position to whole device pixels.
  function snap(v) {
    return Math.round(v * dpr) / dpr
  }

  // Canvas px to logical px, on the device pixel grid.
  function px(n) {
    return snap(n * s)
  }

  // A line width: canvas px to logical px, never thinner than one device pixel.
  function line(n) {
    return Math.max(1, Math.round(n * s * dpr)) / dpr
  }
}
