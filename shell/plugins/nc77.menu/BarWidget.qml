// Upstream's stock-bar menu button. Access the host through a var because
// qmllint sees BarWidget.bar as a plain QObject.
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
