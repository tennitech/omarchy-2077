import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import qs.Commons as Commons

Item {
  property color tint: Commons.Color.accent
  Shape {}
  MultiEffect {}
  Process { command: ["true"] }
  PanelWindowTypo {}
  Component.onCompleted: console.log(Commons.Style.duration(100), Quickshell.env("HOME"))
}
