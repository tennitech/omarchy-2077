// Upstream's menu button for the stock bar (shell/plugins/menu/BarWidget.qml
// at compat/pin), kept so the clone carries every kind of its source. The
// only change: the bar is called through an untyped reference, because the
// host types BarWidget.bar as QObject and qmllint cannot see its run().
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
      else root.host.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
    }
  }
}
