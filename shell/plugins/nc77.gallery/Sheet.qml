// A gallery page whose controls take the keyboard: Tab from the gallery calls
// focusFirst(), which focuses the page's first control; from there Tab walks
// the rest.
import QtQuick

Item {
  property var strings: null
  property bool fx: true

  function focusFirst() {
    var first = nextItemInFocusChain(true)
    if (first) first.forceActiveFocus(Qt.TabFocusReason)
  }
}
