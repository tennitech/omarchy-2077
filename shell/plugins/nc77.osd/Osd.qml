// The OSD (T11, docs/SURFACES.md S10): a clone of omarchy.osd, so everything
// that shows one still reaches it. It keeps upstream's IPC target ("osd":
// show, close, state, ping), its payload ({icon, message, value, max,
// progressText, duration}, as omarchy-osd and the shell's summon send it),
// OsdModel.js unchanged and the layer namespace (omarchy-osd, which Hyprland
// shows without a layer animation). The view is ours: a red card
// bottom-centre with a caps label over the settings slider (sound.png), the
// value centred in it; a muted output or microphone shows a toggle on OFF, a
// microphone turned on a toggle on ON, a message (an output's name, a track,
// a session action) the field with the text in it.
//
// The manifest records omarchy.clonedFrom, so enabling it (install) disables
// the built-in and routes calls for omarchy.osd here, and disabling it
// (uninstall) puts the built-in back.
//
// It appears at once, updates in place while it is up and, once the
// payload's duration has passed, collapses to a line about its middle
// (Tokens.motion.osd.exitMs). With animations off it simply goes.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons as Commons
import qs.Ui
import "kit"
import "OsdModel.js" as OsdModel

Item {
  id: root

  property string omarchyPath: ""
  property var shell: null
  property var manifest: null

  property bool opened: false
  property string icon: ""
  property string message: ""
  property string iconKey: ""
  property int value: 0
  property int maxValue: 100
  property bool hasProgress: true
  // The hold in ms (the payload's, upstream's default when it gives none); 0 holds.
  property int duration
  // Times it has come up from closed; an update while it is up does not count.
  property int appearances: 0
  // 1 while up, falling to 0 as it collapses.
  property real collapse: 1

  readonly property string home: Quickshell.env("HOME")
  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || root.home + "/.config"

  // ---- what the payload is about ----

  // The glyph OsdModel gives an icon name, to recognise a payload that sent
  // the glyph itself (the audio panel does).
  function glyph(name: string): string {
    return OsdModel.iconFor(name, 0)
  }

  // Glyphs other callers send that OsdModel has no name for: the audio
  // panel's headphones (nf-md-headphones) and yt-dlp's download
  // (nf-md-download).
  readonly property string headphonesGlyph: String.fromCodePoint(0xF02CB)
  readonly property string downloadGlyph: String.fromCodePoint(0xF01DA)
  readonly property bool volumeGlyph: [root.glyph("volume-muted"), root.glyph("volume-low"), root.glyph("volume-medium"), root.glyph("volume-high"), root.headphonesGlyph].indexOf(root.icon) >= 0
  readonly property string topic: {
    const k = root.iconKey
    if (k.indexOf("volume") === 0 || k === "mute" || k === "muted" || root.volumeGlyph) return "volume"
    if (k.indexOf("microphone") === 0 || k.indexOf("mic") === 0) return "microphone"
    if (k === "brightness" || k === "display") return "brightness"
    if (k === "keyboard") return "keyboard"
    if (k === "touchpad") return "touchpad"
    if (k === "touch" || k === "touchscreen") return "touchscreen"
    if (k.indexOf("media") === 0 || k.indexOf("player") === 0) return "media"
    if (k === "reboot" || k === "restart") return "restart"
    if (k === "shutdown" || k === "power" || k === "poweroff") return "shutdown"
    if (k === "logout" || k === "sign-out" || k === "leave") return "logout"
    if (root.icon === root.downloadGlyph) return "download"
    return root.hasProgress ? "level" : "system"
  }
  // Muted: the output (named, or by its glyph) or the microphone.
  readonly property bool muted: ["volume-muted", "volume-mute", "muted", "mute", "microphone-muted", "mic-muted"].indexOf(root.iconKey) >= 0
    || (root.topic === "volume" && root.icon === root.glyph("volume-muted"))
  readonly property bool micOn: root.iconKey === "microphone" || root.iconKey === "mic"
  // "toggle", "slider" or "text".
  readonly property string mode: root.muted || (root.micOn && !root.hasProgress) ? "toggle" : root.hasProgress ? "slider" : "text"
  readonly property int percent: Math.round(root.value * 100 / Math.max(1, root.maxValue))

  function show(iconName, rawMessage, rawValue, rawMax, rawProgressText, rawDuration) {
    const next = OsdModel.stateForShow(iconName, rawMessage, rawValue, rawMax, rawProgressText, rawDuration, Commons.I18n.formatNumber)
    root.iconKey = next.iconKey
    root.maxValue = next.maxValue
    root.hasProgress = next.hasProgress
    root.value = next.value
    root.message = next.message
    root.icon = next.icon
    root.duration = next.duration
    collapsing.stop()
    root.collapse = 1
    if (!root.opened) root.appearances++
    root.opened = true
    if (root.duration > 0) hideTimer.restart()
    else hideTimer.stop()
  }

  function open(payloadJson) {
    try {
      const p = JSON.parse(payloadJson || "{}")
      root.show(p.icon || "", p.message || "", p.value === undefined ? "" : String(p.value), p.max === undefined ? "100" : String(p.max), p.progressText || "", p.duration === undefined ? "1200" : String(p.duration))
    } catch (e) {}
  }

  function close() {
    hideTimer.stop()
    collapsing.stop()
    root.opened = false
    root.collapse = 1
  }

  // Collapses, then closes; at once with animations off.
  function leave() {
    if (Commons.Style.duration(Tokens.motion.osd.exitMs) <= 0) root.close()
    else collapsing.restart()
  }

  Timer {
    id: hideTimer

    interval: root.duration
    onTriggered: root.leave()
  }

  NumberAnimation {
    id: collapsing

    target: root
    property: "collapse"
    from: 1
    to: 0
    duration: Commons.Style.duration(Tokens.motion.osd.exitMs)
    easing.type: Easing.Bezier
    easing.bezierCurve: Tokens.motion.ease.concat([1, 1])
    onFinished: root.close()
  }

  // ---- effects: ~/.config/omarchy-2077/fx.json, level off, subtle or full ----

  property string fxLevel: Tokens.fx.initial
  readonly property bool fx: root.fxLevel !== "off"

  FileView {
    path: root.configHome + "/omarchy-2077/fx.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try {
        root.fxLevel = String(JSON.parse(text() || "{}").level || Tokens.fx.initial)
      } catch (e) {
        root.fxLevel = Tokens.fx.initial
      }
    }
    onLoadFailed: root.fxLevel = Tokens.fx.initial
  }

  Commons.Translations {
    id: strings

    directory: Qt.resolvedUrl("i18n")
  }

  Commons.ShellIpc {
    target: "osd"

    function show(payloadJson: string): string {
      root.open(payloadJson)
      return "ok"
    }
    function close(): string {
      root.close()
      return "ok"
    }
    function state(): string {
      return root.opened ? "open" : "closed"
    }
    function ping(): string {
      return "ok"
    }
    // Ours: what the card shows, for tests.
    function report(): string {
      return JSON.stringify({
        plugin: root.manifest && root.manifest.id ? root.manifest.id : "nc77.osd",
        opened: root.opened,
        appearances: root.appearances,
        topic: root.topic,
        label: label.text,
        mode: root.mode,
        value: root.value,
        max: root.maxValue,
        shown: root.mode === "slider" ? slider.valueText : root.mode === "toggle" ? (toggle.checked ? "ON" : "OFF") : root.message,
        duration: root.duration,
        card: [card.x, card.y, card.width, card.height]
      })
    }
  }

  OverlayWindow {
    id: panel

    shown: root.opened
    shownKeyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "omarchy-osd"
    // Visual only: an empty input region, so it never takes a click.
    mask: Region {}

    Item {
      id: card

      // The kit below takes its effects switch from here (Nc.fxOf).
      property bool fx: root.fx

      x: Nc.snap((parent.width - width) / 2)
      y: parent.height - height - Nc.px(Tokens.shape.osd.bottom)
      width: Nc.px(Tokens.shape.osd.w)
      height: Nc.px(Tokens.shape.osd.h)
      transform: Scale {
        origin.y: card.height / 2
        yScale: root.collapse
      }

      NcCard {
        anchors.fill: parent
        lip: 0
        fx: root.fx
      }

      NcLabel {
        id: label

        x: Nc.px(Tokens.shape.osd.pad)
        y: Nc.px(Tokens.shape.osd.labelBaseline) - baselineOffset
        width: parent.width - x * 2
        text: strings.t("topic." + root.topic)
        style: "label"
        elide: Text.ElideRight
      }

      NcSlider {
        id: slider

        x: Nc.px(Tokens.shape.osd.pad)
        y: Nc.px(Tokens.shape.osd.controlTop)
        width: parent.width - x * 2
        visible: root.mode === "slider"
        activeFocusOnTab: false
        from: 0
        to: root.maxValue
        value: root.value
        valueText: Commons.I18n.formatNumber(root.percent)
      }

      NcToggle {
        id: toggle

        x: Nc.px(Tokens.shape.osd.pad)
        y: Nc.px(Tokens.shape.osd.controlTop) + Nc.px(Tokens.shape.controlHeight - Tokens.shape.toggleHeight) / 2
        visible: root.mode === "toggle"
        activeFocusOnTab: false
        checked: !root.muted
      }

      NcField {
        x: Nc.px(Tokens.shape.osd.pad)
        y: Nc.px(Tokens.shape.osd.controlTop)
        width: parent.width - x * 2
        height: Nc.px(Tokens.shape.controlHeight)
        visible: root.mode === "text"

        NcLabel {
          anchors.centerIn: parent
          width: Math.min(implicitWidth, parent.width - Nc.px(Tokens.shape.chamfer.field) * 2)
          text: root.message
          style: "control"
          color: Tokens.color.cyan
          horizontalAlignment: Text.AlignHCenter
          elide: Text.ElideRight
        }
      }
    }
  }
}
