// The confirm dialog live over the desktop instead of a page: what a surface
// that asks gets (backdrop over the real screen, keys, pointer), until one
// ships. The confirm-dialog scene drives it; by hand:
// omarchy-shell shell summon nc77.gallery '{"confirm":{"text":"Shut down now?","detail":"Unsaved work will be lost.","icon":"power-cell"}}'
// Keys absent from the payload take the gallery's sample strings. The gallery
// unloads once the dialog has closed, so each answer is also written to the
// shell's log ("nc77.gallery: confirm <tag> confirmed|canceled") for a test to
// read; "tag" comes from the payload.
import QtQuick
import "kit"

Item {
  id: root

  property var texts: null
  property bool fx: true
  readonly property NcConfirm dialog: box
  // How the last one was answered, kept after it closes.
  property string last: ""
  property string tag: ""

  signal done()

  function field(p: var, key: string, fallback: string): string {
    return p && typeof p[key] === "string" ? p[key] : fallback
  }

  function t(key: string): string {
    return root.texts ? root.texts.t(key) : ""
  }

  function answered(how: string) {
    root.last = how
    console.info("nc77.gallery: confirm " + root.tag + " " + how)
  }

  function start(p: var) {
    root.last = ""
    root.tag = root.field(p, "tag", "")
    box.text = root.field(p, "text", root.t("dialog.ask"))
    box.detail = root.field(p, "detail", "")
    box.kind = root.field(p, "kind", "destructive")
    box.icon = root.field(p, "icon", "")
    box.input = root.field(p, "input", "")
    box.placeholder = root.field(p, "placeholder", "")
    box.confirmText = root.field(p, "confirmText", root.t("sample.confirm"))
    box.cancelText = root.field(p, "cancelText", root.t("sample.cancel"))
    box.open()
  }

  NcConfirm {
    id: box

    anchors.fill: parent
    fx: root.fx
    onConfirmed: root.answered("confirmed")
    onCanceled: root.answered("canceled")
    onClosed: root.done()
  }
}
