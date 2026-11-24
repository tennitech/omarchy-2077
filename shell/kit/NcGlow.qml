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
  property real blur: Nc.px(Tokens.shape.glow.blur)
  property real strength: Tokens.shape.glow.alpha

  MultiEffect {
    anchors.fill: parent
    visible: root.active && root.target !== null
    source: root.target
    autoPaddingEnabled: true
    blurEnabled: true
    blur: 1
    blurMax: Math.max(2, Math.round(root.blur * Nc.dpr))
    // Flatten the silhouette to white, then tint it: the light takes the
    // glow colour whatever the target is painted with.
    contrast: -1
    brightness: 0.5
    colorization: 1
    colorizationColor: root.color
    opacity: root.strength
  }
}
