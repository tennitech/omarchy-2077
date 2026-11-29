// Read-out: the settings field showing something it takes no input for,
// centred where a selector shows its value. Either a reading (text, with a
// level bar where a selector has its pips) or a key binding (key-bindings:
// the key's chip in the middle of the field). A binding is a list of chords,
// each a list of keys, { label } or { icon }; the chips of a chord stand side
// by side and chords are parted by a slash.
pragma ComponentBehavior: Bound
import QtQuick

Item {
  id: root

  property string text: ""
  // 0..1 draws the level bar; below 0 draws none.
  property real level: -1
  property var chords: []
  property bool fx: Nc.fxOf(root)

  readonly property bool binding: chords && chords.length > 0
  readonly property real gap: Nc.px(Tokens.shape.keyChip.gap)
  readonly property real pad: Nc.px(Tokens.shape.chamfer.field)

  implicitWidth: Nc.px(Tokens.shape.controlWidth)
  implicitHeight: Nc.px(Tokens.shape.controlHeight)

  NcField {
    anchors.fill: parent
    look: root.enabled ? "rest" : "disabled"
    fx: root.fx
  }

  NcLabel {
    anchors.centerIn: parent
    anchors.verticalCenterOffset: -Nc.px(Tokens.shape.strokeStrong)
    width: Math.min(implicitWidth, parent.width - root.pad * 2)
    visible: !root.binding
    text: root.text
    style: "control"
    elide: Text.ElideRight
    color: root.enabled ? Tokens.color.cyan : Tokens.color.cyanFaint
  }

  NcProgress {
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height - Nc.px(Tokens.shape.chamfer.sm + Tokens.shape.strokeStrong)
    width: parent.width - Nc.px(Tokens.shape.iconSize) * 4
    visible: !root.binding && root.level >= 0
    thickness: Nc.line(Tokens.shape.strokeStrong)
    value: Math.max(0, root.level)
    color: Tokens.color.cyan
    fx: root.fx
  }

  Row {
    id: chips

    anchors.centerIn: parent
    visible: root.binding
    spacing: root.gap
    // A chord too long for the field is drawn smaller rather than cut.
    scale: width > 0 ? Math.min(1, (root.width - root.pad * 2) / width) : 1

    Repeater {
      model: root.binding ? root.chords : []

      Row {
        id: chord

        required property var modelData
        required property int index

        spacing: root.gap

        NcLabel {
          anchors.verticalCenter: parent.verticalCenter
          visible: chord.index > 0
          text: "/"
          style: "control"
          color: Tokens.color.redMid
        }

        Repeater {
          model: chord.modelData

          NcKeyChip {
            required property var modelData

            anchors.verticalCenter: parent.verticalCenter
            label: String(modelData.label || "")
            icon: modelData.icon ? modelData.icon : ""
            color: root.enabled ? Tokens.color.cyan : Tokens.color.cyanFaint
            fx: root.fx
          }
        }
      }
    }
  }
}
