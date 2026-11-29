// The title splash (docs/SURFACES.md S12): the game's title screen once per
// login, after the user is already authenticated. Cosmetic only: nothing
// here takes part in unlocking or signing in (AGENTS.md rule 2).
//
//   omarchy-shell shell summon nc77.title '{}'
//
// Stages: "title" (the OMARCHY art, the SYSTEM INIT tag and the framed
// PRESS ␣ TO CONTINUE. chip, press-to-continue) waits for any key or click,
// or goes on by itself after Tokens.motion.title.autoMs; "boot" (the strip
// of the title reference: SYSTEM / OMARCHY over a framed BOOTING... with its
// progress, ARCH LINUX with the running kernel, the Hyprland session with its
// version) runs for Tokens.motion.title.bootMs; "out" glitches the art away
// (NcSliceGlitch, on the wordmark) and the overlay closes. Esc skips straight
// to the desktop.
//
// Test payload: {"stage":"boot","hold":true,"progress":0.6} shows the boot
// strip standing still; {"hold":true} keeps the title from going on by
// itself. `omarchy-shell nc77.title state` reports the stage.
pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.Commons as Commons
import qs.Ui
import "kit"

Item {
  id: root

  // Injected by omarchy-shell.
  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null

  property bool opened: false
  property string stage: "title"
  // Test only: stay on the stage shown.
  property bool hold: false
  property real progress: 0
  property string kernel: ""
  property string session: ""
  readonly property var geo: Tokens.shape.title
  readonly property var timing: Tokens.motion.title

  function t(key: string): string {
    return strings.t(key)
  }

  function open(payloadJson) {
    let payload = {}
    try {
      payload = JSON.parse(payloadJson || "{}") || {}
    } catch (e) {
      payload = {}
    }
    autoTimer.stop()
    bootTimer.stop()
    bootRun.stop()
    glitch.stop()
    root.hold = payload.hold === true
    root.progress = 0
    root.stage = "title"
    root.opened = true
    info.running = true
    if (payload.stage === "boot") root.boot(Number(payload.progress))
    else if (!root.hold) autoTimer.restart()
    Qt.callLater(function() { keys.forceActiveFocus() })
  }

  function close() {
    autoTimer.stop()
    bootTimer.stop()
    bootRun.stop()
    root.opened = false
  }

  // Any key or click: the title goes on to the boot strip, the strip to the desktop.
  function proceed() {
    if (root.stage === "title") root.boot(-1)
    else if (root.stage === "boot" && !root.hold) root.finish()
  }

  function boot(at: real) {
    autoTimer.stop()
    root.stage = "boot"
    if (root.hold) {
      root.progress = at >= 0 && at <= 1 ? at : 0.5
      return
    }
    bootRun.restart()
    bootTimer.restart()
  }

  function finish() {
    if (root.stage === "out") return
    autoTimer.stop()
    bootTimer.stop()
    bootRun.stop()
    root.stage = "out"
    glitch.play()
  }

  // Hiding the overlay unloads it, so the shell is asked once the key or
  // click that closed it is done with it.
  function dismiss() {
    root.close()
    let shell = root.shell, id = (root.manifest && root.manifest.id) || "nc77.title"
    Qt.callLater(function() {
      if (shell && typeof shell.hide === "function") shell.hide(id)
    })
  }

  Commons.Translations {
    id: strings

    directory: Qt.resolvedUrl("i18n")
  }

  Commons.ShellIpc {
    target: "nc77.title"

    function state(): string {
      return JSON.stringify({
        opened: root.opened,
        stage: root.stage,
        progress: root.progress,
        ready: art.status === Image.Ready,
        kernel: root.kernel,
        session: root.session
      })
    }
  }

  // Not animations, so not through Style.duration: how long the title waits,
  // and how long the boot strip stands, with animations on or off.
  Timer {
    id: autoTimer

    interval: root.timing.autoMs
    onTriggered: root.proceed()
  }

  Timer {
    id: bootTimer

    interval: root.timing.bootMs
    onTriggered: root.finish()
  }

  NumberAnimation {
    id: bootRun

    target: root
    property: "progress"
    from: 0
    to: 1
    duration: Commons.Style.duration(root.timing.bootMs)
  }

  // The real strings of the boot strip: the running kernel and Hyprland's version.
  Process {
    id: info

    command: ["sh", "-c", "uname -r; hyprctl version -j 2>/dev/null | jq -r '.tag // .version // empty' 2>/dev/null"]
    stdout: StdioCollector {
      id: infoOut

      onStreamFinished: {
        let lines = String(infoOut.text).split("\n").filter(function(l) { return l.length > 0 })
        root.kernel = lines.length > 0 ? lines[0] : ""
        root.session = lines.length > 1 ? lines[1] : ""
      }
    }
  }

  OverlayWindow {
    id: panel

    shown: root.opened
    WlrLayershell.namespace: "nc77-title"

    Item {
      id: keys

      // The kit below takes its effects switch from here (Nc.fxOf).
      readonly property bool fx: true

      anchors.fill: parent
      focus: true
      Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Escape) root.finish()
        else root.proceed()
        event.accepted = true
      }

      Rectangle {
        anchors.fill: parent
        color: Tokens.color.bgDeep
      }

      // The title art, a little larger than the screen so it can drift.
      Item {
        id: plate

        readonly property real drift: Nc.px(root.timing.driftPx)

        x: -drift
        y: -drift
        width: parent.width + drift * 2
        height: parent.height + drift * 2

        Image {
          id: art

          width: parent.width
          height: parent.height
          // Decoded only while the splash is open: a login without it, and
          // every shell start or restart, never reads the art.
          source: root.opened ? Qt.resolvedUrl("title.png") : ""
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
          cache: false
          smooth: true
          mipmap: true
          sourceSize.width: Math.round(width * Nc.dpr)
          sourceSize.height: Math.round(height * Nc.dpr)

          SequentialAnimation on x {
            running: root.opened && root.stage === "title" && Commons.Style.duration(root.timing.driftMs) > 0
            loops: Animation.Infinite

            NumberAnimation {
              to: plate.drift
              duration: Commons.Style.duration(root.timing.driftMs / 2)
            }
            NumberAnimation {
              to: 0
              duration: Commons.Style.duration(root.timing.driftMs / 2)
            }
          }
        }

        NcSliceGlitch {
          id: glitch

          anchors.fill: art
          source: art
          onFinished: if (root.stage === "out") root.dismiss()
        }
      }

      // A click anywhere goes on, as a key does.
      TapHandler {
        onTapped: root.proceed()
      }

      // Top left: the SYSTEM INIT tag; top right: the small cyan mark.
      NcLabel {
        x: Nc.px(root.geo.tagX)
        y: Nc.px(root.geo.tagY)
        text: root.t("tag")
        style: "tag"
        color: Tokens.color.red
        transformOrigin: Item.TopLeft
        rotation: root.geo.tagTurn
        visible: root.stage !== "out"
      }

      NcFrame {
        x: Nc.px(root.geo.markX)
        y: Nc.px(root.geo.markY)
        width: Nc.px(root.geo.markSize)
        height: width
        chamfer: 0
        outline: Tokens.color.cyan
        visible: root.stage !== "out"

        NcIcon {
          anchors.centerIn: parent
          source: Qt.resolvedUrl("kit/icons/grid.svg")
          color: Tokens.color.cyan
          size: parent.width / 2
        }
      }

      // The long thin rule under the prompt.
      NcRule {
        x: Nc.px(root.geo.ruleX)
        y: Nc.px(root.geo.ruleY)
        width: Nc.px(root.geo.ruleW)
        color: Tokens.color.redMid
        fade: Nc.px(Tokens.shape.rule.fadeLength)
        visible: root.stage !== "out"
      }

      // The prompt: a red framed chip with the key in it.
      Item {
        id: prompt

        visible: root.stage === "title"
        anchors.fill: parent

        NcLabel {
          x: chip.x + Nc.px(root.geo.captionGap)
          y: chip.y - Nc.px(root.geo.captionGap) - height
          text: root.t("caption") + "  " + root.kernel
          style: "microLabel"
          color: Tokens.color.redMid
        }

        NcCutRect {
          anchors.fill: chip
          chamfer: 0
          outlineWidth: 0
          fill: Tokens.color.bgDeep
          opacity: root.geo.fillAlpha
        }

        NcFrame {
          id: chip

          x: Nc.px(root.geo.promptX)
          y: Nc.px(root.geo.promptY)
          width: Math.max(Nc.px(root.geo.promptW), words.width + Nc.px(root.geo.promptPad) * 2)
          height: Nc.px(root.geo.promptH)
          chamfer: 0
          outline: Tokens.color.red

          Row {
            id: words

            x: Nc.px(root.geo.promptPad)
            anchors.verticalCenter: parent.verticalCenter
            spacing: Nc.px(root.geo.promptGap)

            NcLabel {
              anchors.verticalCenter: parent.verticalCenter
              text: root.t("press")
              style: "prompt"
              color: Tokens.color.red
            }

            NcKeyChip {
              anchors.verticalCenter: parent.verticalCenter
              label: root.t("key.space")
              size: Nc.px(root.geo.keyChip)
            }

            NcLabel {
              anchors.verticalCenter: parent.verticalCenter
              text: root.t("continue")
              style: "prompt"
              color: Tokens.color.red
            }
          }
        }

        // The outlined block of small print under the chip, and the code under it.
        NcCutRect {
          x: Nc.px(root.geo.legalX)
          y: Nc.px(root.geo.legalY)
          width: Nc.px(root.geo.legalW)
          height: Nc.px(root.geo.legalH)
          chamfer: 0
          outline: Tokens.color.redMid

          NcMicro {
            anchors.verticalCenter: parent.verticalCenter
            x: Nc.px(root.geo.promptGap)
            seed: "title-legal"
            lines: 2
            chars: 48
            color: Tokens.color.redMid
          }
        }

        NcMicro {
          x: Nc.px(root.geo.codeX)
          y: Nc.px(root.geo.codeY)
          seed: "title-code"
          lines: 1
          chars: 24
          color: Tokens.color.redMid
        }
      }

      // The boot strip, in the chip's place.
      Item {
        id: strip

        visible: root.stage === "boot"
        anchors.fill: parent

        NcLabel {
          x: box.x
          y: box.y - Nc.px(root.geo.bootRowGap) - height
          text: root.t("system")
          style: "microLabel"
          color: Tokens.color.red
        }

        NcLabel {
          x: box.x + box.width - width
          y: box.y - Nc.px(root.geo.bootRowGap) - height
          text: root.t("name")
          style: "microLabel"
          color: Tokens.color.red
        }

        NcCutRect {
          anchors.fill: box
          chamfer: 0
          outlineWidth: 0
          fill: Tokens.color.bgDeep
          opacity: root.geo.fillAlpha
        }

        NcFrame {
          id: box

          x: Nc.px(root.geo.bootX)
          y: Nc.px(root.geo.promptY)
          width: Math.max(Nc.px(root.geo.bootW), status.width + Nc.px(root.geo.promptPad) * 2)
          height: Nc.px(root.geo.promptH)
          chamfer: 0
          outline: Tokens.color.red

          NcLabel {
            id: status

            anchors.centerIn: parent
            text: root.t("booting")
            style: "boot"
            color: Tokens.color.cyan
          }

          NcProgress {
            x: Nc.px(root.geo.bootRowGap)
            y: parent.height - height - Nc.px(root.geo.bootRowGap)
            width: parent.width - x * 2
            value: root.progress
            color: Tokens.color.cyan
            thickness: Nc.line(Tokens.shape.stroke)
          }
        }

        NcCutRect {
          x: Nc.px(root.geo.legalX)
          y: Nc.px(root.geo.legalY)
          width: Nc.px(root.geo.legalW)
          height: Nc.px(root.geo.legalH)
          chamfer: 0
          outline: Tokens.color.red

          NcLabel {
            anchors.verticalCenter: parent.verticalCenter
            x: Nc.px(root.geo.promptGap)
            width: parent.width - x * 2
            elide: Text.ElideRight
            text: root.t("os") + (root.kernel ? "  " + root.kernel : "")
            style: "bootSmall"
            color: Tokens.color.red
          }
        }

        NcLabel {
          x: Nc.px(root.geo.codeX)
          y: Nc.px(root.geo.codeY)
          text: root.t("session") + (root.session ? "  " + root.session : "")
          style: "bootSmall"
          color: Tokens.color.red
        }
      }
    }
  }
}
