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

  // Whether an item is drawn sheared: true when any ancestor has a `sheared`
  // that is true (an NcTilt on a lens). Read in a
  // binding, it follows the slope.
  function shearOf(item) {
    let any = false
    for (let p = item ? item.parent : null; p; p = p.parent) {
      if (p.sheared === true) any = true
    }
    return any
  }

  // Whether a colour is bright enough to bloom (Tokens.shape.bloom.floor).
  function lit(c) {
    return c.a > 0 && Math.max(c.r, c.g, c.b) >= Tokens.shape.bloom.floor
  }

  // The curved screen (Tokens.shape.lens): a point keeps its x, and its
  // height from the screen centre grows by lensK * x * x. Logical px.
  function lensK(lens) {
    return lens ? lens.sagitta / (Tokens.canvas.h / 2 * Math.pow(Tokens.canvas.w / 2, 2)) / (s * s) : 0
  }

  // Where the point (x, y) of an item sits from the centre of the screen, in
  // logical px. The window is taken for the screen; an ancestor that is
  // drawn elsewhere says where its own corner is with a `lensOrigin` point
  // (canvas px from the screen centre). Read in a binding, it follows moves.
  function fromCentre(item, x, y) {
    let p = item
    for (; p.parent; p = p.parent) {
      if (p.lensOrigin !== undefined) return Qt.point(x + px(p.lensOrigin.x), y + px(p.lensOrigin.y))
      x += p.x
      y += p.y
    }
    return Qt.point(x - p.width / 2, y - p.height / 2)
  }

  // Slope of a horizontal stroke at a place on the curved screen.
  function lensSlope(lens, at) {
    return 2 * lensK(lens) * at.x * at.y
  }

  // How far the curve moves a place up or down from where a flat layout
  // puts it: away from the centre line, more towards the sides.
  function lensLift(lens, at) {
    return at.y * lensK(lens) * at.x * at.x
  }

  // The bow of a level line of the given width whose ends sit at `at.y`:
  // positive sags at the centre (above the centre line), negative rises.
  function lensBow(lens, at, width) {
    const g = lensK(lens) * width * width / 4
    return -at.y * g / (1 + g)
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
