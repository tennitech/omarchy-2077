// What every kit control shares: hover, press, keyboard focus, the selected
// flag and one name for the state to draw. A control is disabled through
// Item's own `enabled`.
import QtQuick
import qs.Commons as Commons

Item {
  id: root

  property bool selected: false
  // Effects switch: glow and scanlines are drawn only while true.
  property bool fx: Nc.fxOf(root)
  // A surface that moves its own keyboard cursor sets this instead of focus.
  property bool hasCursor: false
  // Whether a press anywhere on the control activates it.
  property bool tappable: true
  // Draws "hover", "pressed" or "focus" with no pointer or key involved, for
  // specimen sheets.
  property string showAs: ""

  readonly property bool hovered: enabled && (hover.hovered || showAs === "hover")
  readonly property bool pressed: enabled && (tap.pressed || keyDown || showAs === "pressed")
  readonly property bool focused: enabled && (activeFocus || hasCursor || showAs === "focus")
  // "disabled", "pressed", "focus", "hover", "selected" or "rest".
  readonly property string look: !enabled ? "disabled" : pressed ? "pressed" : focused ? "focus" : hovered ? "hover" : selected ? "selected" : "rest"
  readonly property int quick: Commons.Style.duration(Tokens.motion.fast)

  property bool keyDown: false

  signal activated()

  activeFocusOnTab: enabled
  onActiveFocusChanged: if (!activeFocus) keyDown = false

  function keyPress(event) {
    if (!event.isAutoRepeat) keyDown = true
    event.accepted = true
  }

  Keys.onReturnPressed: function(event) { keyPress(event) }
  Keys.onEnterPressed: function(event) { keyPress(event) }
  Keys.onSpacePressed: function(event) { keyPress(event) }
  Keys.onReleased: function(event) {
    if (!root.keyDown || event.isAutoRepeat) return
    if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter && event.key !== Qt.Key_Space) return
    root.keyDown = false
    root.activated()
    event.accepted = true
  }

  HoverHandler {
    id: hover

    enabled: root.enabled
    cursorShape: root.tappable ? Qt.PointingHandCursor : Qt.ArrowCursor
  }

  TapHandler {
    id: tap

    enabled: root.enabled && root.tappable
    gesturePolicy: TapHandler.ReleaseWithinBounds
    onTapped: {
      root.forceActiveFocus(Qt.MouseFocusReason)
      root.activated()
    }
  }
}
