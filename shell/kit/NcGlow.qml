// Coloured blur of another item's silhouette. Place it before `target`, as a
// sibling filling the same bounds, so the light sits behind it.
import QtQuick
import QtQuick.Effects

Item {
  id: root

  property Item target: null
  property color color: Tokens.color.cyan
  // The FX-off path: no glow is drawn while false.
  property bool active: true
  // The tight halo of a bright stroke (Tokens.shape.bloom) instead of the
  // wide light of a lit control (Tokens.shape.glow).
  property bool soft: false
  // Distance from the silhouette at which the light is still visible.
  property real reach: Nc.px(soft ? Tokens.shape.bloom.reach : Tokens.shape.glow.reach)
  property real strength: soft ? Tokens.shape.bloom.alpha : Tokens.shape.glow.alpha

  MultiEffect {
    anchors.fill: parent
    visible: root.active && root.target !== null
    source: root.target
    autoPaddingEnabled: true
    blurEnabled: true
    blur: 1
    // A MultiEffect blur fades out at about half its blurMax.
    blurMax: Math.max(2, Math.round(root.reach * 2 * Nc.dpr))
    // Flatten the silhouette to white, then tint it: the light takes the
    // glow colour whatever the target is painted with.
    contrast: -1
    brightness: 0.5
    colorization: 1
    colorizationColor: root.color
    opacity: root.strength
  }
}
