// One notification card (T10, docs/SURFACES.md S08): the game's HUD
// messages. Layout.js decides where it goes and the scene animates it there,
// as upstream's card is placed; the card draws one of five templates
// (Templates.js picks it from urgency, category and hints):
//
//   info      icon box with bracket corners, gold caps category (the app),
//             the title in cyan caps, one line of body in red
//             (entering-a-new-area)
//   message   portrait, the source in red caps over the sender's name box,
//             up to three lines of body in paper (incoming-call)
//   success   the solid cyan banner with dark caps (level-up)
//   critical  the red ATTENTION card: hazard-striped lip, strip, the title on
//             a solid red band, the body (attention); it waits for you
//   progress  info with the bar and its percent (the "value" hint)
//
// What the card does is upstream's Toast.qml (shell/plugins/notifications/
// at compat/pin), statement for statement: the contract Service.qml binds,
// the lifetime clock (remaining, paused, expired), the buttons in
// Delivery.deeds' order and what pressing one does, the copied-code tick, the
// icon chosen from the sender's picture, the icon theme or a desktop entry
// (Icons.candidates), and the click: left activates, any other dismisses.
// Upstream's `var`s are `let`s for tools/check's qmllint. Every text a sender
// wrote is drawn as plain text: the body is Markup.oneLine's (Store's
// bodyLine), so markup reads as the literal characters it is.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import "kit"

import "Security.js" as Security
import "Delivery.js" as Delivery
import "Store.js" as Store
import "Icons.js" as Icons
import "Templates.js" as Templates

Item {
  id: card

  // ---- upstream's card contract ----

  property var row: ({})
  property var place: ({ y: 0, scale: 1, opacity: 1, z: 1, front: true, hidden: false })
  property var scene: null                   // owns the clock; without it the card stands still
  property bool expanded: false
  property bool sole: false                  // the only card on screen
  property bool paused: false
  property bool hovered: false
  property bool selected: false              // the keyboard's card
  property double now: Date.now()
  property real cardWidth: Nc.px(Tokens.shape.toast.w)
  property var actions: []                   // what the sender put on the wire

  // The pointer in the deck's coordinates: the deck owns hover, so cards and
  // their buttons work out what is under it themselves.
  property real hoverX: -1
  property real hoverY: -1
  readonly property real localHoverX: hoverX - x
  readonly property real localHoverY: hoverY - y

  function pointerOver(item): bool {
    if (!hovered) return false
    let origin = item.mapToItem(card, 0, 0)
    return localHoverX >= origin.x && localHoverX <= origin.x + item.width
        && localHoverY >= origin.y && localHoverY <= origin.y + item.height
  }

  signal expired()
  signal activated()
  signal dismissed()
  signal codeCopied(string code)
  signal actionInvoked(string identifier)
  signal execInvoked(int index)
  signal linkOpened()

  readonly property bool critical: row.urgency === 2
  readonly property bool hasBody: String(row.body || "").length > 0
  readonly property bool redacted: Store.redacted(row)
  // Omarchy's own toasts and bare notify-send calls name no source worth a
  // letter, and a summary that opens with its own glyph already has its mark.
  readonly property bool anonymous: row.app === "omarchy-action" || row.app === "notify-send"
  readonly property bool glyphLed: Delivery.summaryStartsWithGlyph(row.summary)

  // Every code the body carried; two or more have to say which they copy.
  readonly property var foundCodes: {
    let all = String(row.codes || row.code || "").split(" ")
    let out = []
    for (let i = 0; i < all.length; i++) if (all[i]) out.push(all[i])
    return out
  }

  // Buttons an Omarchy sender asked for (--action), as commands the shell runs.
  readonly property var execActions: Security.parseExecActions(row.execActions) || []

  // Every button, in Delivery.deeds' order, with the code labels translated.
  readonly property var allDeeds: {
    let out = Delivery.deeds(row, actions)
    for (let i = 0; i < out.length; i++)
      if (out[i].kind === "code")
        out[i].label = foundCodes.length > 1 ? I18n.t("notifications.copyThisCode").arg(out[i].value)
                                             : I18n.t("notifications.copyCode")
    return out
  }

  function doDeed(deed) {
    let kind = String(deed.kind || "")
    if (kind === "action") { actionInvoked(String(deed.value)); return }
    if (kind === "exec") { execInvoked(Number(deed.value)); return }
    codeCopied(String(deed.value))
    copiedCode = String(deed.value)
    tick.restart()
  }

  // The code last copied, ticked for a moment: copying is silent.
  property string copiedCode: ""
  Timer { id: tick; interval: 1400; onTriggered: card.copiedCode = "" } // nc77-lint: allow upstream's value

  // Pausing holds the remaining time rather than restarting it.
  // An update (replaces_id) rewrites the row in place with a new arrival
  // time, and gets a fresh display period of its own duration. Its picture
  // may be new at the same path, so the image is read again too.
  property real remaining: Number(row.duration || 0)
  readonly property bool ticking: Number(row.duration || 0) > 0 && !paused
  readonly property string arrival: String(row.ts) + ":" + String(row.duration)
  property bool reloading: false
  onArrivalChanged: {
    remaining = Number(row.duration || 0)
    thumb.failed = 0
    reloading = true
    Qt.callLater(function() { card.reloading = false })
  }

  // Coarse: nothing draws the time left, only the expiry needs it.
  Timer {
    interval: 500 // nc77-lint: allow upstream's value
    repeat: true
    running: card.ticking && card.remaining > 0
    onTriggered: {
      card.remaining -= interval
      if (card.remaining <= 0) card.expired()
    }
  }

  // The sender's image, else the icon resolved for its source, else the
  // glyph an Omarchy sender asked for, else the first letter of the source.
  QtObject {
    id: thumb

    function entryIcon(icon): string {
      let value = String(icon || "")
      return value.charAt(0) === "/" ? Util.fileUrl(value) : value ? Quickshell.iconPath(value, true) : ""
    }

    // Only what the sender handed over and what is installed for its source:
    // Quickshell.iconPath answers "" for a missing icon when asked to check,
    // where a bare image://icon/ URL would draw a checkerboard.
    readonly property string sent: /^image:\/\/qsimage\/[0-9]+\/[0-9]+$/.test(String(card.row.image || ""))
                                   ? String(card.row.image) : Security.localImageUrl(card.row.image)

    // Best first: the sender's picture, then the icon theme, then a
    // desktop entry's icon (Icons.candidates has the names). A file that will not load gives way to the next.
    function firstOf(names, look): string {
      for (let i = 0; i < names.length; i++) {
        let found = look(names[i])
        if (found) return found
      }
      return ""
    }
    readonly property var sources: {
      let appsRevision = DesktopEntries.applications.values.length
      let want = Icons.candidates(card.row)
      let found = [sent,
        firstOf(want.themed, function(name) { return Quickshell.iconPath(name, true) }),
        firstOf(want.entries, function(name) {
          let entry = DesktopEntries.heuristicLookup(name)
          return entry ? thumb.entryIcon(entry.icon) : ""
        })]
      return found.filter(function(url, i) { return url && found.indexOf(url) === i })
    }
    readonly property string sourcesKey: sources.join("\n")
    property int failed: 0
    onSourcesKeyChanged: failed = 0
    readonly property string best: sources[failed] || ""
    readonly property bool photo: best !== "" && best === sent
    readonly property bool mono: !photo && Icons.isSymbolic(best)
    readonly property bool glyphed: String(card.row.glyph || "").length > 0
  }

  // ---- nc77: which template, and what it says ----

  // The live sender's hints (a restored card has none): the category and
  // the value and success hints choose the template.
  readonly property var sender: scene && scene.refsRevision >= 0 && scene.refs ? scene.refs[row.key] || null : null
  readonly property var hints: sender && sender.hints ? sender.hints : ({})
  readonly property string template: Templates.choose({ urgency: row.urgency, hints: card.hints, hasImage: thumb.sent !== "" })
  readonly property int percent: Templates.percentOf(card.hints)

  readonly property var strings: scene ? scene.strings : null
  // A token colour at a token alpha.
  function tint(c: color, a: real): color {
    return Qt.rgba(c.r, c.g, c.b, a)
  }
  function tr(key: string): string {
    return card.strings ? card.strings.t(key) : key
  }

  readonly property string source: card.anonymous ? card.tr("source.system") : String(row.source || row.app || "")
  readonly property string titleText: card.redacted ? I18n.t("notifications.redactedSummary") : String(row.summary || "")
  readonly property string bodyText: card.redacted ? I18n.t("notifications.redactedBody") : String(row.bodyLine || "")

  // ---- what the scene reads ----

  readonly property real padX: Nc.px(Tokens.shape.toast.padX)
  readonly property real padY: Nc.px(Tokens.shape.toast.padY)
  // The bottom of whatever the template draws, before its buttons.
  // The template drawn, read through a var: qmllint knows a Loader's item
  // only as a QObject.
  readonly property var faceItem: face.item
  // A card the stack does not draw (past the fourth) builds nothing.
  readonly property real contentBottom: card.faceItem ? card.faceItem.faceBottom : 0
  readonly property bool buttonsShown: card.allDeeds.length > 0 && !card.place.hidden
  readonly property real buttonsHeight: buttonsShown ? Nc.px(Tokens.shape.toast.buttonsTop) + buttons.implicitHeight + card.padY : 0

  // The height this card's *state* implies, a step function the stack lays
  // out from (upstream's name). Feeding a mid-animation height back into the
  // layout stalls the stack.
  readonly property real targetHeight: Nc.snap(contentBottom + buttonsHeight)

  // The height the scene says it is right now, on the way there.
  property real drawnHeight: targetHeight

  // ---- nc77: arrival and exit ----

  // The build: one frame of the finished card, then it steps in from the
  // right (Tokens.motion.toast slidePx in slideSteps over cardBuildMs), then
  // the label is uncovered by the block and blinks. With animations off it
  // is simply there.
  property real arrive: 1
  readonly property real slide: Nc.px(Tokens.motion.toast.slidePx)
    * (1 - Math.floor(card.arrive * Tokens.motion.toast.slideSteps) / Tokens.motion.toast.slideSteps)
  readonly property bool built: card.arrive >= 1 || flash.on

  function build() {
    if (Commons.Style.duration(Tokens.motion.toast.cardBuildMs) <= 0) {
      card.arrive = 1
      return
    }
    card.arrive = 0
    flash.play()
  }

  NcPreviewFlash {
    id: flash

    frames: Tokens.motion.toast.previewFlashFrames
    onFinished: arriving.restart()
  }

  NumberAnimation {
    id: arriving

    target: card
    property: "arrive"
    from: 0
    to: 1
    duration: Commons.Style.duration(Tokens.motion.toast.cardBuildMs)
    onFinished: if (card.faceItem) card.faceItem.facePlay()
  }

  NcBlink {
    id: blink
  }

  // Leaving, the card collapses to a line about its middle
  // (Tokens.motion.toast.outMs), inside the scene's own leave.
  property real fold: 1
  readonly property bool leaving: place.leaving === true
  onLeavingChanged: {
    if (card.leaving && Commons.Style.duration(Tokens.motion.toast.outMs) > 0) folding.restart()
  }

  NumberAnimation {
    id: folding

    target: card
    property: "fold"
    from: 1
    to: 0
    duration: Commons.Style.duration(Tokens.motion.toast.outMs)
    easing.type: Easing.Bezier
    easing.bezierCurve: Tokens.motion.ease.concat([1, 1])
  }

  Component.onCompleted: card.build()

  width: cardWidth
  height: drawnHeight

  y: scene ? scene.at(row.key, "y") : 0
  z: place.z
  opacity: place.hidden ? 0 : (scene ? scene.at(row.key, "opacity") : 1)

  // `visible` is deliberately unbound: anything derived from layout output
  // (opacity, place.hidden) closes a binding loop through `heights`. A hidden
  // card is at opacity 0 and costs no drawing; `enabled` refuses the pointer.
  enabled: !place.hidden && !place.leaving

  LayoutMirroring.enabled: Commons.I18n.rightToLeft
  LayoutMirroring.childrenInherit: true

  // What the scenes check (Service.qml report()): left is where the
  // surface's left edge is on the screen.
  function report(left: real): var {
    let at = card.mapToItem(null, 0, 0)
    return {
      key: String(row.key || ""),
      template: card.template,
      urgency: Number(row.urgency),
      category: card.faceItem ? card.faceItem.faceCategory : "",
      title: card.faceItem ? card.faceItem.faceTitle : "",
      body: card.faceItem ? card.faceItem.faceBody : "",
      bodyLines: card.faceItem ? card.faceItem.faceLines : 0,
      percent: card.template === "progress" ? card.percent : -1,
      buttons: card.allDeeds.map(function(d, i) { return (i < 2 ? String(i + 1) + " " : "") + String(d.label || "") }),
      hidden: place.hidden === true,
      rect: [Math.round(left + at.x), Math.round(at.y), Math.round(card.width), Math.round(card.height)]
    }
  }

  // ---- the card ----

  NcTilt {
    id: tilt

    x: card.slide
    width: card.width
    height: card.height
    lens: Tokens.shape.lens.menu
    opacity: card.built ? 1 : 0
    transform: Scale {
      origin.y: tilt.height / 2
      yScale: card.fold
    }

    // The dark haze the game draws its HUD messages over (info, message,
    // progress): plain on a desktop, where anything can be behind.
    NcCutRect {
      width: tilt.width
      height: card.contentBottom + card.buttonsHeight
      visible: card.faceItem !== null && (card.template === "info" || card.template === "message" || card.template === "progress")
      chamfer: Nc.px(Tokens.shape.chamfer.md)
      fill: card.tint(Tokens.color.bg, Tokens.shape.toast.backAlpha)
      outline: card.selected ? Tokens.color.cyan : Tokens.color.redDark
      outlineWidth: card.selected ? Nc.line(Tokens.shape.strokeStrong) : Nc.line(Tokens.shape.stroke)
    }

    // ---- the face: one template, built only while the stack draws the card ----

    Loader {
      id: face

      width: tilt.width
      active: !card.place.hidden
      sourceComponent: card.template === "critical" ? criticalView
        : card.template === "success" ? successView
        : card.template === "message" ? messageView
        : infoView
    }

    // ---- info and progress (entering-a-new-area) ----

    Component {
      id: infoView

    Item {
      readonly property real faceBottom: Math.max(iconBox.y + iconBox.height, card.template === "progress" ? progress.y + progress.height : card.hasBody ? infoBody.y + infoBody.height : title.y + title.height) + card.padY
      readonly property real faceButtonsX: catBox.x
      readonly property string faceCategory: categoryLabel.text
      readonly property string faceTitle: title.text
      readonly property string faceBody: card.hasBody ? infoBody.text : ""
      readonly property int faceLines: infoBody.wrapped
      function facePlay() { categoryLabel.play() }

      width: tilt.width
      height: faceBottom

      NcPortrait {
        id: iconBox

        x: card.padX
        y: card.padY
        size: Nc.px(Tokens.shape.toast.icon)
        frame: "brackets"
        color: Tokens.color.gold
        source: card.reloading || card.template === "message" ? "" : thumb.best
        photo: thumb.photo
        mono: thumb.mono
        glyph: String(card.row.glyph || "")
        glyphFamily: Delivery.omarchyGlyph(card.row.glyph) ? Tokens.font.family.glyph : Tokens.font.family.mono
        letter: card.anonymous || card.glyphLed ? "" : String(card.row.source || card.row.app || "?").toUpperCase()
        onStatusChanged: if (iconBox.status === Image.Error && thumb.failed < thumb.sources.length) thumb.failed += 1
      }

      // The small boxed mark before the category (entering-a-new-area 120..141).
      NcCutRect {
        id: catBox

        x: iconBox.x + iconBox.width + Nc.px(Tokens.shape.toast.iconGap)
        y: categoryLabel.y + categoryLabel.baselineOffset - height + Nc.px(Tokens.shape.stroke) * 2
        width: Nc.px(Tokens.shape.toast.catBox)
        height: Nc.px(Tokens.shape.toast.catBox)
        chamfer: Nc.px(Tokens.shape.chamfer.sm)
        topLeft: 0
        bottomLeft: chamfer
        bottomRight: 0
        outline: Tokens.color.gold

        NcIcon {
          anchors.centerIn: parent
          size: parent.width
          source: Qt.resolvedUrl("kit/icons/plus.svg")
          color: Tokens.color.gold
        }
      }

      NcBlockReveal {
        id: categoryLabel

        x: catBox.x + catBox.width + Nc.px(Tokens.shape.toast.catGap)
        y: Nc.px(Tokens.shape.toast.labelBaseline) - baselineOffset
        width: Math.min(implicitWidth, card.width - x - card.padX)
        opacity: blink.off ? 0 : 1
        text: card.source
        style: "toastLabel"
        color: Tokens.color.gold
        onFinished: blink.play()
      }

      NcLabel {
        id: title

        x: catBox.x
        y: Nc.px(Tokens.shape.toast.titleBaseline) - baselineOffset
        width: card.width - x - card.padX
        height: Math.min(implicitHeight, oneTitle.implicitHeight * 2)
        text: card.titleText
        style: "toastTitle"
        color: Tokens.color.cyan
        wrapMode: Text.Wrap
        elide: Text.ElideRight
      }

      NcLabel {
        id: oneTitle

        visible: false
        text: "X"
        style: "toastTitle"
      }

      NcLabel {
        id: infoBody

        readonly property int wrapped: card.hasBody ? 1 : 0

        x: title.x
        y: title.y + title.height + Nc.px(Tokens.shape.toast.lineGap)
        width: title.width
        visible: card.hasBody
        text: card.bodyText
        style: "bodySm"
        color: Tokens.color.red
        elide: Text.ElideRight
      }

      NcProgress {
        id: progress

        x: title.x
        y: (card.hasBody ? infoBody.y + infoBody.height : title.y + title.height) + Nc.px(Tokens.shape.toast.progressGap)
        width: title.width
        visible: card.template === "progress"
        from: 0
        to: 100
        value: Math.max(0, card.percent)
        showLabel: true
        color: Tokens.color.cyan
      }
    }

    }

    // ---- message (incoming-call) ----

    Component {
      id: messageView

    Item {
      readonly property real faceBottom: Math.max(portrait.y + portrait.height, card.hasBody ? messageBody.y + messageBody.height : nameBox.y + nameBox.height) + card.padY
      readonly property real faceButtonsX: nameLip.x
      readonly property string faceCategory: sourceLabel.text
      readonly property string faceTitle: nameLabel.text
      readonly property string faceBody: card.hasBody ? messageBody.text : ""
      readonly property int faceLines: messageBody.wrapped
      function facePlay() { sourceLabel.play() }

      width: tilt.width
      height: faceBottom

      NcPortrait {
        id: portrait

        x: card.padX
        y: card.padY
        size: Nc.px(Tokens.shape.toast.portrait)
        color: Tokens.color.red
        fill: Tokens.color.panelRed1
        source: card.reloading || card.template !== "message" ? "" : thumb.best
        photo: thumb.photo
        mono: thumb.mono
        glyph: String(card.row.glyph || "")
        glyphFamily: Delivery.omarchyGlyph(card.row.glyph) ? Tokens.font.family.glyph : Tokens.font.family.mono
        letter: String(card.row.summary || card.row.source || "?").toUpperCase()
        onStatusChanged: if (portrait.status === Image.Error && thumb.failed < thumb.sources.length) thumb.failed += 1
      }

      NcBlockReveal {
        id: sourceLabel

        x: portrait.x + portrait.width + Nc.px(Tokens.shape.toast.iconGap)
        y: Nc.px(Tokens.shape.toast.labelBaseline) - baselineOffset
        width: Math.min(implicitWidth, card.width - x - card.padX)
        opacity: blink.off ? 0 : 1
        text: card.source
        style: "toastLabel"
        color: Tokens.color.red
        onFinished: blink.play()
      }

      // The lip left of the name box (incoming-call 811..818), apart from it.
      NcCutRect {
        id: nameLip

        x: sourceLabel.x
        y: nameBox.y
        width: Nc.px(Tokens.shape.toast.nameLip)
        height: nameBox.height
        chamfer: 0
        fill: Tokens.color.redMid
        outlineWidth: 0
      }

      NcCutRect {
        id: nameBox

        x: nameLip.x + nameLip.width + Nc.px(Tokens.shape.toast.lipGap)
        y: sourceLabel.y + sourceLabel.height + Nc.px(Tokens.shape.toast.nameGap)
        width: Math.min(card.width - x - card.padX, Nc.snap(nameLabel.implicitWidth + Nc.px(Tokens.shape.toast.padX * 2)))
        height: Nc.px(Tokens.shape.toast.nameH)
        fill: Tokens.color.panelRed1
        outline: Tokens.color.red

        NcLabel {
          id: nameLabel

          x: Nc.px(Tokens.shape.toast.padX)
          anchors.verticalCenter: parent.verticalCenter
          width: Math.min(implicitWidth, parent.width - x - Nc.px(Tokens.shape.toast.padX))
          text: card.titleText
          style: "toastName"
          color: Tokens.color.red
          elide: Text.ElideRight
        }
      }

      NcLabel {
        id: messageBody

        readonly property int wrapped: card.hasBody ? Math.max(1, Math.round(height / Math.max(1, oneBody.implicitHeight))) : 0

        x: nameLip.x
        y: nameBox.y + nameBox.height + Nc.px(Tokens.shape.toast.lineGap)
        width: card.width - x - card.padX
        height: Math.min(implicitHeight, oneBody.implicitHeight * 3)
        visible: card.hasBody
        text: card.bodyText
        style: "bodySm"
        color: Tokens.color.paper
        wrapMode: Text.Wrap
        elide: Text.ElideRight
      }

      NcLabel {
        id: oneBody

        visible: false
        text: "X"
        style: "bodySm"
      }
    }

    }

    // ---- success (level-up) ----

    Component {
      id: successView

    NcBanner {
      readonly property real faceBottom: implicitHeight
      readonly property real faceButtonsX: 0
      readonly property string faceCategory: card.source
      readonly property string faceTitle: text
      readonly property string faceBody: detail
      readonly property int faceLines: 0
      function facePlay() {}

      width: tilt.width
      icon: Qt.resolvedUrl("kit/icons/chevron.svg")
      text: card.titleText
      detail: card.bodyText
    }

    }

    // ---- critical (attention) ----

    Component {
      id: criticalView

    Item {
      readonly property real faceBottom: (card.hasBody ? attentionBody.y + attentionBody.height : band.y + band.height) + card.padY
      readonly property real faceButtonsX: box.x + card.padX
      readonly property string faceCategory: attentionLabel.text
      readonly property string faceTitle: bandLabel.text
      readonly property string faceBody: card.hasBody ? attentionBody.text : ""
      readonly property int faceLines: attentionBody.wrapped
      function facePlay() {}

      width: tilt.width
      height: card.contentBottom + card.buttonsHeight

      NcHazard {
        id: lip

        width: Nc.px(Tokens.shape.toast.lip)
        height: card.contentBottom + card.buttonsHeight
        fill: card.tint(Tokens.color.red, Tokens.shape.toast.lipAlpha)
        stripe: card.tint(Tokens.color.bg, Tokens.shape.toast.lipAlpha)
      }

      NcCutRect {
        id: box

        x: lip.width + Nc.px(Tokens.shape.toast.lipGap)
        width: tilt.width - x
        height: lip.height
        chamfer: Nc.px(Tokens.shape.chamfer.md)
        fill: card.tint(Tokens.color.glassRed, Tokens.shape.toast.backAlpha)
        outline: card.selected ? Tokens.color.cyan : Tokens.color.red
        scan: true

        NcCutRect {
          id: strip

          width: parent.width
          height: Nc.px(Tokens.shape.toast.strip)
          chamfer: 0
          fill: card.tint(Tokens.color.red, Tokens.shape.toast.glassAlpha)
          outlineWidth: 0

          NcIcon {
            id: attentionMark

            x: card.padX
            anchors.verticalCenter: parent.verticalCenter
            size: Nc.px(Tokens.shape.iconSize)
            source: Qt.resolvedUrl("kit/icons/attention.svg")
            color: Tokens.color.red
          }

          NcLabel {
            id: attentionLabel

            x: attentionMark.x + attentionMark.width + Nc.px(Tokens.shape.toast.catGap)
            anchors.verticalCenter: parent.verticalCenter
            text: card.tr("attention")
            style: "toastLabel"
            color: Tokens.color.red
          }

          NcLabel {
            anchors.right: parent.right
            anchors.rightMargin: card.padX
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, parent.width - attentionLabel.x - attentionLabel.width - card.padX * 2)
            text: card.source
            style: "microLabel"
            color: Tokens.color.redMid
            elide: Text.ElideRight
          }
        }

        NcRule {
          y: strip.height
          width: parent.width
          color: Tokens.color.red
        }

        NcCutRect {
          id: band

          x: card.padX
          y: strip.height + Nc.px(Tokens.shape.toast.padY)
          width: parent.width - card.padX * 2
          height: Nc.px(Tokens.shape.toast.band)
          chamfer: Nc.px(Tokens.shape.chamfer.md)
          fill: Tokens.color.red
          outlineWidth: 0

          NcLabel {
            id: bandLabel

            x: card.padX
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - card.padX * 2
            text: card.titleText
            style: "toastTitle"
            color: Tokens.color.bg
            elide: Text.ElideRight
            bloom: false
          }
        }

        NcLabel {
          id: oneLine

          visible: false
          text: "X"
          style: "bodySm"
        }

        NcLabel {
          id: attentionBody

          readonly property int wrapped: card.hasBody ? Math.max(1, Math.round(height / Math.max(1, oneLine.implicitHeight))) : 0

          x: band.x
          y: band.y + band.height + Nc.px(Tokens.shape.toast.lineGap)
          width: band.width
          height: Math.min(implicitHeight, oneLine.implicitHeight * 3)
          visible: card.hasBody
          text: card.bodyText
          style: "bodySm"
          color: Tokens.color.red
          wrapMode: Text.Wrap
          elide: Text.ElideRight
        }
      }
    }
    }

    // ---- the buttons: NcButton, the first two with their number keys ----

    Flow {
      id: buttons

      x: card.faceItem ? card.faceItem.faceButtonsX : 0
      y: card.contentBottom + Nc.px(Tokens.shape.toast.buttonsTop) - (card.template === "success" ? 0 : card.padY)
      width: tilt.width - x - card.padX
      visible: card.buttonsShown && card.faceItem !== null
      spacing: Nc.px(Tokens.shape.toast.buttonGap)

      Repeater {
        model: card.allDeeds

        NcButton {
          required property var modelData
          required property int index

          variant: "dialog"
          activeFocusOnTab: false
          keyLabel: index < 2 ? String(index + 1) : ""
          // A tick rather than a past-tense verb, so the width does not change.
          text: modelData.kind === "code" && card.copiedCode === String(modelData.value) ? "\u{f012c}" : String(modelData.label || "")
          onActivated: card.doDeed(modelData)
        }
      }
    }
  }

  // Under the content (z: -1) so buttons get their clicks first; anything
  // that does not accept a click falls through to here.
  MouseArea {
    anchors.fill: parent
    z: -1
    // Not hoverEnabled: a card taking hover would starve the deck's region.
    hoverEnabled: false
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor

    onClicked: function(mouse) {
      if (mouse.button === Qt.LeftButton) card.activated()
      else card.dismissed()
    }
  }
}
