// Upstream's stock-bar menu button. BarWidget.bar is declared as QObject,
// so use a var to access the host's menu methods.
import QtQuick
import qs.Ui

BarWidget {
  id: root
  moduleName: "omarchy.menu"

  readonly property var host: root.bar

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    fontFamily: "omarchy"
    onPressed: function(button) {
      if (!root.host) return
      if (button === Qt.RightButton) root.host.run("xdg-terminal-exec")
      else if (!root.host.shell || typeof root.host.shell.toggle !== "function"
               || !root.host.shell.toggle("omarchy.menu", JSON.stringify({ menu: "root" })))
        root.host.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
    }
  }
}
