// Text field: the settings field with cyan text, a cyan block caret and a dim
// placeholder. accepted() fires on Enter.
pragma ComponentBehavior: Bound
import QtQuick
import qs.Commons as Commons

NcControl {
  id: root

  property alias text: input.text
  property string placeholder: ""
  property alias echoMode: input.echoMode
  property alias maximumLength: input.maximumLength
  property alias readOnly: input.readOnly

  // Whether the text takes the keys (the field itself never holds the focus).
  readonly property bool inputFocus: input.activeFocus
  readonly property var spec: Tokens.type.control
  readonly property real pad: Nc.px(Tokens.shape.chamfer.field)
  readonly property real fontPx: Math.max(Math.ceil(Tokens.type.bodyMin.px / Nc.dpr), Math.round(spec.px * Nc.s))

  signal accepted()
  signal edited(string text)

  // Gives the keys to the text, for a surface that moves its own cursor.
  function focusInput() {
    input.forceActiveFocus(Qt.TabFocusReason)
  }

  implicitWidth: Nc.px(Tokens.shape.controlWidth)
  implicitHeight: Nc.px(Tokens.shape.controlHeight)
  tappable: false
  activeFocusOnTab: false

  NcField {
    anchors.fill: parent
    look: !root.enabled ? "disabled" : input.activeFocus || root.hasCursor ? "focus" : root.hovered ? "hover" : root.selected ? "selected" : "rest"
    fx: root.fx
  }

  NcLabel {
    x: root.pad
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width - root.pad * 2
    visible: input.text === "" && input.preeditText === ""
    text: root.placeholder
    style: "control"
    elide: Text.ElideRight
    color: root.enabled ? Tokens.color.redMid : Tokens.color.redDark
  }

  TextInput {
    id: input

    x: root.pad
    width: parent.width - root.pad * 2
    height: parent.height
    enabled: root.enabled
    activeFocusOnTab: root.enabled
    verticalAlignment: TextInput.AlignVCenter
    clip: true
    selectByMouse: true
    color: root.enabled ? Tokens.color.cyan : Tokens.color.cyanFaint
    selectionColor: Tokens.color.cyan
    selectedTextColor: Tokens.color.bg
    font.family: root.spec.family
    font.pixelSize: root.fontPx
    font.weight: root.spec.weight
    font.letterSpacing: root.spec.tracking * root.fontPx
    renderType: Text.NativeRendering
    onAccepted: root.accepted()
    onTextEdited: root.edited(text)

    cursorDelegate: Rectangle {
      id: caret

      width: Nc.px(Tokens.shape.microPitch)
      color: Tokens.color.cyan
      visible: input.activeFocus && !input.readOnly

      SequentialAnimation on opacity {
        running: caret.visible && Commons.Style.duration(Tokens.motion.slow) > 0
        loops: Animation.Infinite
        alwaysRunToEnd: true

        PauseAnimation { duration: Commons.Style.duration(Tokens.motion.slow * 2) }
        PropertyAction { value: 0 }
        PauseAnimation { duration: Commons.Style.duration(Tokens.motion.slow * 2) }
        PropertyAction { value: 1 }
      }
    }
  }

  HoverHandler { cursorShape: Qt.IBeamCursor }
}
