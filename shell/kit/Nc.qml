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

  // Halfway between two token colours, for a fill that sits between them.
  function mix(a, b) {
    return Qt.rgba((a.r + b.r) / 2, (a.g + b.g) / 2, (a.b + b.b) / 2, (a.a + b.a) / 2)
  }

  // The effects switch a kit item inherits: the `fx` of its nearest ancestor
  // that has one (a control, a page); on when none does.
  function fxOf(item) {
    for (let p = item ? item.parent : null; p; p = p.parent) {
      if (p.fx !== undefined) return p.fx
    }
    return true
  }

  // Whether a colour is bright enough to bloom (Tokens.shape.bloom.floor).
  function lit(c) {
    return c.a > 0 && Math.max(c.r, c.g, c.b) >= Tokens.shape.bloom.floor
  }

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
