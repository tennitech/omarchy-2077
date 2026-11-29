// Confirm dialog (confirm-save, DESIGN.md section 5): the screen behind dims,
// a red card holds a holo icon in its well and the message, and under the
// card, right-aligned past its edge, CONFIRM and CANCEL with their key chips
// (Enter, Esc). It fills its host's window; the host's layer blurs what the
// backdrop leaves see-through (theme hyprland.lua, namespace nc77-*).
//
// open() plays the unfold (NcUnfold: backdrop, lip, box, content, buttons)
// and takes the keyboard on the first frame, on CANCEL for a destructive
// question and on CONFIRM otherwise. Enter or a click answers with the button,
// Esc or a click on the backdrop cancels, Left, Right and Tab move between
// the two. The answer is signalled at once; the dialog then closes and
// closed() follows when nothing of it is left on screen.
//
// With `input` set the card asks for a line of text under the question (a
// network password): the field has the keyboard first, Enter in it confirms,
// Tab goes to the buttons. Read `inputText` in onConfirmed; the field is
// emptied when the dialog closes, so a secret is not kept.
pragma ComponentBehavior: Bound
import QtQuick

FocusScope {
  id: root

  // The question; a second line, if any, says what follows from it.
  property string text: ""
  property string detail: ""
  // "destructive" (focus starts on CANCEL) or "confirm" (on CONFIRM).
  property string kind: "destructive"
  // An NcHoloIcon object; empty takes the kind's own.
  property string icon: ""
  // "" (a question only), "text" or "password" (typed characters hidden).
  property string input: ""
  property string placeholder: ""
  readonly property string inputText: entry.text
  property string confirmText: "Confirm"
  property string cancelText: "Cancel"
  property bool fx: Nc.fxOf(root)
  // Opacity of the backdrop; 0 draws none and leaves clicks outside the
  // dialog to the host.
  property real dim: Tokens.shape.dialog.dim
  // Top of the card; negative centres the card and its buttons.
  property real cardY: -1
  // Whether it is on screen. open() and close() drive it; a sheet that shows
  // the dialog at rest sets it.
  property bool shown: false
  // The button the keyboard is on: 0 CONFIRM, 1 CANCEL.
  property int current: kind === "destructive" ? 1 : 0
  // "confirmed" or "canceled" once answered, "" while open.
  property string result: ""

  readonly property string iconName: icon !== "" ? icon : kind === "destructive" ? "warning-beacon" : "storage-card"
  readonly property real buttonHeight: Nc.px(Tokens.shape.controlHeight)
  // The card, the buttons and their centres in this item's coordinates.
  readonly property rect cardRect: Qt.rect(card.x, card.y, card.width, card.height)
  readonly property point confirmAt: Qt.point(confirmButton.x + confirmButton.width / 2, confirmButton.y + confirmButton.height / 2)
  readonly property point cancelAt: Qt.point(cancelButton.x + cancelButton.width / 2, cancelButton.y + cancelButton.height / 2)
  readonly property bool running: unfolding.running

  signal confirmed()
  signal canceled()
  signal closed()

  function open() {
    root.result = ""
    root.current = root.kind === "destructive" ? 1 : 0
    entry.text = ""
    root.shown = true
    unfolding.open()
    if (root.input !== "") entry.focusInput()
    else root.focusCurrent()
  }

  function close() {
    if (root.shown) unfolding.close()
  }

  function answer(confirm: bool) {
    if (!root.shown || root.result !== "") return
    root.result = confirm ? "confirmed" : "canceled"
    if (confirm) root.confirmed()
    else root.canceled()
    root.close()
  }

  function move(to: int) {
    root.current = Math.max(0, Math.min(1, to))
    root.focusCurrent()
  }

  function focusCurrent() {
    (root.current === 0 ? confirmButton : cancelButton).forceActiveFocus(Qt.OtherFocusReason)
  }

  visible: shown

  Keys.onPressed: function(event) {
    if (event.key === Qt.Key_Escape) root.answer(false)
    else if (event.key === Qt.Key_Left) root.move(0)
    else if (event.key === Qt.Key_Right) root.move(1)
    else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) root.move(1 - root.current)
    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.answer(root.current === 0)
    else return
    event.accepted = true
  }

  NcUnfold {
    id: unfolding

    onClosed: {
      root.shown = false
      entry.text = ""
      root.closed()
    }
  }

  // The backdrop: the screen behind goes towards black.
  NcCutRect {
    anchors.fill: parent
    visible: root.dim > 0
    opacity: root.dim * unfolding.dim
    chamfer: 0
    outlineWidth: 0
    fill: Tokens.color.bgDeep

    MouseArea {
      anchors.fill: parent
      enabled: root.dim > 0 && root.shown
      onClicked: root.answer(false)
    }
  }

  NcCard {
    id: card

    x: Nc.px(Math.floor((root.width / Nc.s - Tokens.shape.dialog.w) / 2))
    y: root.cardY >= 0 ? root.cardY : Nc.px(Math.floor((root.height / Nc.s - Tokens.shape.dialog.h - Tokens.shape.dialog.button.top - Tokens.shape.controlHeight) / 2))
    width: Nc.px(Tokens.shape.dialog.w)
    height: Nc.px(Tokens.shape.dialog.h)
    lip: Nc.px(Tokens.shape.dialog.lip)
    fx: root.fx
    unfold: unfolding
  }

  // What the card holds, cut to the part of it that has widened.
  Item {
    x: card.x
    y: card.y
    width: unfolding.widen >= 1 ? card.width : Nc.snap(card.lip + (card.width - card.lip) * unfolding.widen)
    height: card.height
    clip: unfolding.widen < 1
    opacity: card.shown

    // A press on the card is not a press on the backdrop.
    MouseArea {
      anchors.fill: parent
      enabled: root.shown
    }

    // The faint frame the icon sits in.
    NcCutRect {
      x: Nc.px(Tokens.shape.dialog.well.x)
      y: Nc.px(Tokens.shape.dialog.well.y)
      width: Nc.px(Tokens.shape.dialog.well.w)
      height: Nc.px(Tokens.shape.dialog.well.h)
      chamfer: 0
      outline: Nc.mix(Tokens.color.redFaint, Tokens.color.redRow)
    }

    NcHoloIcon {
      x: Nc.snap(Nc.px(Tokens.shape.dialog.icon.x) - width / 2)
      y: Nc.snap(Nc.px(Tokens.shape.dialog.icon.y) - height / 2)
      name: root.iconName
      fx: root.fx
    }

    NcLabel {
      x: Nc.px(Tokens.shape.dialog.text.x)
      y: Nc.px(Tokens.shape.dialog.text.baseline) - baselineOffset
      width: Nc.px(Tokens.shape.dialog.text.w)
      text: root.detail !== "" && root.input === "" ? root.text + "\n" + root.detail : root.text
      style: "message"
      wrapMode: Text.WordWrap
    }

    // The line to fill in, in the detail's place, its foot on the well's.
    NcTextField {
      id: entry

      x: Nc.px(Tokens.shape.dialog.text.x)
      y: Nc.px(Tokens.shape.dialog.well.y + Tokens.shape.dialog.well.h - Tokens.shape.controlHeight)
      width: Nc.px(Tokens.shape.dialog.text.w)
      visible: root.input !== ""
      enabled: root.shown && root.input !== ""
      echoMode: root.input === "password" ? TextInput.Password : TextInput.Normal
      placeholder: root.placeholder
      fx: root.fx
      onAccepted: root.answer(true)
    }
  }

  // The answers: a row under the card whose right end runs past the card's.
  NcButton {
    id: confirmButton

    x: card.x + Nc.px(Tokens.shape.dialog.w + Tokens.shape.dialog.button.overhang - Tokens.shape.dialog.button.gap - 2 * Tokens.shape.dialog.button.w)
    y: card.y + card.height + Nc.px(Tokens.shape.dialog.button.top)
    width: Nc.px(Tokens.shape.dialog.button.w)
    opacity: unfolding.buttons * unfolding.fade
    text: root.confirmText
    variant: "dialog"
    keyLabel: "ENTER"
    fx: root.fx
    onActiveFocusChanged: if (activeFocus) root.current = 0
    onActivated: root.answer(true)
  }

  NcButton {
    id: cancelButton

    x: card.x + Nc.px(Tokens.shape.dialog.w + Tokens.shape.dialog.button.overhang - Tokens.shape.dialog.button.w)
    y: confirmButton.y
    width: Nc.px(Tokens.shape.dialog.button.w)
    opacity: unfolding.buttons * unfolding.fade
    text: root.cancelText
    variant: "dialog"
    keyLabel: "ESC"
    fx: root.fx
    onActiveFocusChanged: if (activeFocus) root.current = 1
    onActivated: root.answer(false)
  }
}
