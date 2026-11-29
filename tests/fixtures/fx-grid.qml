// Test pattern for the fx-* scenes (T14), run in the test VM only with
// `quickshell -p`: black over the whole output, above the bar, with a white
// 1px dot in each corner and on a grid (x 80 + 160 i, y 60 + 160 j), the
// points tests/scenes/fx-measure.py looks for.
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
  PanelWindow {
    id: win

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "fx-grid-test"
    color: "black"

    readonly property var points: {
      let out = [Qt.point(0, 0), Qt.point(width - 1, 0), Qt.point(0, height - 1), Qt.point(width - 1, height - 1)]
      for (let x = 80; x < width - 40; x += 160)
        for (let y = 60; y < height - 40; y += 160) out.push(Qt.point(x, y))
      return out
    }

    Repeater {
      model: win.points

      Rectangle {
        required property point modelData

        x: modelData.x
        y: modelData.y
        width: 1
        height: 1
        color: "white"
      }
    }
  }
}
