// One screen's bar: the hub's top strip (inventory, journal) in a 40px band
// (Tokens.shape.hubBar). Left, the workspace as the hub's big cyan stat with
// its pips, then the focused app as the second stat; in the middle the
// workspaces as hub tabs between their key chips; right, the resource slots
// and the clock; under it all the bowed, glowing red rule with its notches
// and microtext. Everything is drawn by the kit.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import qs.Commons as Commons
import "kit"
import "Model.js" as Model

// The layer-shell window itself (Quickshell.Wayland), which PanelWindow
// stands for on Wayland: qmllint reads PanelWindow as not creatable.
WlrLayershell {
  id: win

  // The shared state (Bar.qml).
  required property var bar

  readonly property bool atBottom: win.bar.position === "bottom"
  // Rows a camera cutout covers above the band.
  readonly property real cutout: win.bar.cutoutFor(win.screen)
  readonly property real band: Nc.px(Tokens.shape.hubBar.h)
  readonly property int thickness: win.bar.thicknessFor(win.screen)
  readonly property real edge: Nc.px(Tokens.shape.hubBar.edge)
  readonly property real inset: Nc.px(Tokens.shape.hubBar.edge + Tokens.shape.hubBar.pad)

  // ---- this screen's workspaces ----

  readonly property var monitor: Hyprland.monitorFor(win.screen)
  readonly property string monitorName: win.monitor ? win.monitor.name : ""
  readonly property int activeId: win.monitor && win.monitor.activeWorkspace ? win.monitor.activeWorkspace.id : -1
  readonly property int block: win.activeId > 0 ? Model.blockOf(win.activeId) : 0
  readonly property var ids: Model.workspaceIds(Hyprland.workspaces ? Hyprland.workspaces.values : [], win.block, win.monitorName)
  readonly property int activeIndex: win.ids.indexOf(win.activeId)
  readonly property var toplevels: Hyprland.toplevels ? Hyprland.toplevels.values : []

  function windowsOf(id) {
    const out = []
    for (let i = 0; i < win.toplevels.length; i++) {
      const t = win.toplevels[i]
      if (t && t.workspace && t.workspace.id === id) out.push(t)
    }
    return out
  }

  function workspace(id) {
    const list = Hyprland.workspaces ? Hyprland.workspaces.values : []
    for (let i = 0; i < list.length; i++) {
      if (list[i] && list[i].id === id) return list[i]
    }
    return null
  }

  // The window a workspace is known by: the focused one if it is there, else
  // the one last focused there, else the first.
  function mainOf(id) {
    const windows = win.windowsOf(id)
    if (windows.length === 0) return null
    const active = Hyprland.activeToplevel
    if (active && windows.indexOf(active) !== -1) return active
    const ws = win.workspace(id)
    const last = ws && ws.lastIpcObject ? ws.lastIpcObject.lastwindow : ""
    for (let i = 0; i < windows.length; i++) {
      if (Model.sameAddress(windows[i].address, last)) return windows[i]
    }
    return windows[0]
  }

  function classOf(toplevel) {
    if (!toplevel) return ""
    if (toplevel.wayland && toplevel.wayland.appId) return String(toplevel.wayland.appId)
    return toplevel.lastIpcObject ? String(toplevel.lastIpcObject["class"] || "") : ""
  }

  readonly property var tabs: {
    const out = []
    for (let i = 0; i < win.ids.length; i++) {
      const id = win.ids[i]
      const app = win.classOf(win.mainOf(id))
      const current = id === win.activeId
      out.push({
        label: app !== "" ? Model.shortName(app, Tokens.shape.hubBar.tabNameCount) : String(Model.slotOf(id)).padStart(2, "0"),
        icon: Qt.resolvedUrl("kit/icons/ws-" + Model.kindOf(app) + (current ? "-on" : "") + ".svg")
      })
    }
    return out
  }

  readonly property var activeWindows: win.windowsOf(win.activeId)
  readonly property var activeMain: win.mainOf(win.activeId)
  readonly property string appName: win.activeMain ? Model.shortName(win.classOf(win.activeMain), Tokens.shape.hubBar.nameCount) : win.bar.t("desktop")

  // Pips under the workspace stat: one per tab; the current one bright, the
  // ones with windows filled.
  readonly property var workspacePips: {
    const out = []
    for (let i = 0; i < win.ids.length; i++)
      out.push(win.ids[i] === win.activeId ? 2 : win.windowsOf(win.ids[i]).length > 0 ? 1 : 0)
    return out
  }

  // Pips under the app stat: one per window of the workspace, the focused
  // one bright.
  readonly property var windowPips: {
    const out = []
    for (let i = 0; i < win.activeWindows.length; i++) out.push(win.activeWindows[i] === win.activeMain ? 2 : 1)
    return out.length > 0 ? out : [0]
  }

  function step(by) {
    if (win.ids.length === 0) return
    const at = Math.max(0, win.activeIndex)
    const next = Math.max(0, Math.min(win.ids.length - 1, at + by))
    if (next !== at || win.activeIndex < 0) win.bar.focusWorkspace(win.ids[next])
  }

  // ---- the window ----

  anchors {
    top: !win.atBottom
    bottom: win.atBottom
    left: true
    right: true
  }
  // The band, the rule and the wash under it; windows keep clear of the band
  // and the rule only.
  implicitHeight: win.thickness + Nc.px(Tokens.shape.hubBar.wash) + Nc.px(Tokens.shape.glow.reach)
  exclusionMode: win.bar.barHidden ? ExclusionMode.Ignore : ExclusionMode.Normal
  exclusiveZone: win.bar.barHidden ? 0 : win.thickness
  color: "transparent"
  visible: !win.bar.barHidden
  namespace: "nc77-bar"
  layer: WlrLayer.Top
  keyboardFocus: WlrKeyboardFocus.None
  // Input on the band and rule only: the wash below passes clicks through.
  mask: Region { item: ground }

  Item {
    id: frame

    // The kit's curve and effects read these (Nc.fromCentre, Nc.fxOf): the
    // window's corner on its screen, in canvas px from the screen centre.
    readonly property point lensOrigin: Qt.point(-width / 2 / Nc.s, win.atBottom ? (win.screen.height / 2 - height) / Nc.s : -win.screen.height / 2 / Nc.s)
    readonly property bool fx: win.bar.fx

    width: parent.width
    height: parent.height
    // A bottom bar is the top one turned over: band at the bottom, rule and
    // wash above it. Kit items are not mirrored; only their places are.
    readonly property real bandTop: win.atBottom ? height - win.thickness + rule.height : win.cutout

    // ---- ground: the hub's red ground behind the band, fading out under
    // the rule ----

    NcCutRect {
      id: ground

      y: win.atBottom ? frame.height - win.thickness : 0
      width: parent.width
      height: win.thickness
      bottomRight: 0
      outlineWidth: 0
      fill: Tokens.color.bgRedTop
      scan: frame.fx
      visible: win.bar.background !== "none"
      // Glassy: see-through, as the stock bar's glassy look.
      opacity: win.bar.background === "glassy" ? Tokens.shape.glass.fadeFrom : 1
    }

    NcCutRect {
      readonly property color clear: Qt.rgba(Tokens.color.bgRedTop.r, Tokens.color.bgRedTop.g, Tokens.color.bgRedTop.b, 0)

      y: win.atBottom ? ground.y - height : ground.height
      width: parent.width
      height: Nc.px(Tokens.shape.hubBar.wash)
      bottomRight: 0
      outlineWidth: 0
      fillVertical: true
      fill: win.atBottom ? clear : Tokens.color.bgRedTop
      fillEnd: win.atBottom ? Tokens.color.bgRedTop : clear
      visible: ground.visible
      opacity: ground.opacity
    }

    // ---- the rule ----

    NcRule {
      id: rule

      x: win.edge
      y: win.atBottom ? ground.y : win.cutout + win.band
      width: parent.width - win.edge * 2
      thickness: Nc.line(Tokens.shape.barRule.thickness)
      lens: Tokens.shape.lens.hub
      notches: true
      glow: frame.fx
    }

    NcMicro {
      x: rule.x
      y: win.atBottom ? rule.y - height - Nc.px(Tokens.shape.hubBar.microGap) : rule.y + rule.height + Nc.px(Tokens.shape.hubBar.microGap)
      seed: "nc77-bar-" + win.monitorName + "-l"
      lines: 1
      chars: 26
      color: Tokens.color.redMid
    }

    NcMicro {
      x: rule.x + rule.width - width
      y: win.atBottom ? rule.y - height - Nc.px(Tokens.shape.hubBar.microGap) : rule.y + rule.height + Nc.px(Tokens.shape.hubBar.microGap)
      seed: "nc77-bar-" + win.monitorName + "-r"
      lines: 1
      chars: 18
      color: Tokens.color.redMid
    }

    // ---- left: the workspace stat and the app stat ----

    Stat {
      id: workspaceStat

      x: win.inset
      y: frame.bandTop
      height: win.band
      numeral: win.activeId > 0 ? String(Model.slotOf(win.activeId)) : "-"
      label: win.bar.t("workspace")
      ink: Tokens.color.cyanHot
      labelInk: Tokens.color.cyanSoft
      pips: win.workspacePips
      pipInk: Tokens.color.cyan
      onClicked: win.bar.openHub("display")
      onWheel: by => win.step(by)
    }

    Stat {
      id: appStat

      x: workspaceStat.x + workspaceStat.width + Nc.px(Tokens.shape.hubBar.blockGap)
      y: frame.bandTop
      height: win.band
      numeral: String(win.activeWindows.length)
      label: win.appName
      ink: Tokens.color.streetCred
      labelInk: Tokens.color.streetCred
      pips: win.windowPips
      pipInk: Tokens.color.streetCred
      onClicked: if (win.activeMain && win.activeMain.wayland) win.activeMain.wayland.activate()
      onWheel: by => win.step(by)
    }

    // ---- middle: the workspaces as hub tabs ----

    // Where the strip may go: between the left stats and the right slots.
    readonly property real tabLeft: appStat.x + appStat.width + Nc.px(Tokens.shape.hubBar.blockGap)
    readonly property real tabRight: slots.x - Nc.px(Tokens.shape.hubBar.blockGap)
    // Centred on the screen when it fits either side of the centre, as the
    // hub's strip is; else in the middle of what there is.
    readonly property real tabRoom: 2 * Math.min(width / 2 - tabLeft, tabRight - width / 2)

    // Each tab's label as the strip would draw it, measured, so the tabs can
    // stand apart by what is left (journal: uneven stops, 78px between one
    // tab's label and the next one's glyph at most).
    Repeater {
      id: measure

      model: win.tabs

      NcLabel {
        required property var modelData
        required property int index

        visible: false
        text: modelData.label
        style: index === win.activeIndex ? "hubTabOn" : "hubTab"
      }
    }

    // The tabs' layout: which labels are drawn and each tab's left edge. A
    // crowded bar (a track playing, many workspaces) first drops the labels
    // of empty workspaces, then those of all but the current one, keeping
    // their glyphs.
    readonly property var tabLayout: {
      const n = measure.count
      if (n === 0) return { stops: [], shown: [], width: 0, centred: true }
      const glyph = Nc.px(Tokens.shape.tabIconSize + Tokens.shape.strokeStrong * 2)
      const gapMin = Nc.px(Tokens.shape.tabGap)
      const labels = []
      for (let i = 0; i < n; i++) {
        const label = measure.itemAt(i) as NcLabel
        labels.push(label ? label.implicitWidth : 0)
      }
      const empty = i => win.windowsOf(win.ids[i]).length === 0
      const levels = [
        i => true,
        i => i === win.activeIndex || !empty(i),
        i => i === win.activeIndex
      ]
      const wide = Math.max(0, frame.tabRight - frame.tabLeft) - strip.chips
      const centred = frame.tabRoom - strip.chips
      let pick = null
      for (let l = 0; l < levels.length && !pick; l++) {
        const shown = []
        let total = 0
        for (let i = 0; i < n; i++) {
          shown.push(levels[l](i))
          total += glyph + (shown[i] ? labels[i] : 0)
        }
        const fits = room => total + gapMin * (n - 1) <= room
        if (fits(centred) || fits(wide) || l === levels.length - 1)
          pick = { shown: shown, total: total, room: fits(centred) ? centred : wide, centred: fits(centred) }
      }
      const gap = n > 1 ? Math.max(gapMin, Math.min(Nc.px(Tokens.shape.hubBar.tabPitch / 2), (pick.room - pick.total) / (n - 1))) : 0
      const stops = []
      let at = 0
      for (let i = 0; i < n; i++) {
        stops.push(Nc.snap(at))
        at += glyph + (pick.shown[i] ? labels[i] : 0) + gap
      }
      return { stops: stops, shown: pick.shown, centred: pick.centred }
    }
    readonly property var tabStops: tabLayout.stops

    NcTabStrip {
      id: strip

      readonly property real chips: Nc.px(Tokens.shape.keyChip.size + Tokens.shape.controlHeight + Tokens.shape.chamfer.md) * 2

      x: Math.round(frame.tabLayout.centred ? (frame.width - width) / 2 : (frame.tabLeft + frame.tabRight - width) / 2)
      y: frame.bandTop + Nc.px(Tokens.shape.hubBar.line) - height / 2
      model: win.tabs.map((tab, i) => frame.tabLayout.shown[i] === false ? { label: "", icon: tab.icon } : tab)
      currentIndex: win.activeIndex
      prevKey: win.ids.length > 1 ? Model.keyOf(win.ids[(Math.max(0, win.activeIndex) - 1 + win.ids.length) % win.ids.length]) : ""
      nextKey: win.ids.length > 1 ? Model.keyOf(win.ids[(Math.max(0, win.activeIndex) + 1) % win.ids.length]) : ""
      labelStyle: "hubTab"
      currentStyle: "hubTabOn"
      stops: frame.tabStops
      lens: Tokens.shape.lens.hub
      fx: frame.fx
      activeFocusOnTab: false
      onMoved: index => {
        win.bar.focusWorkspace(win.ids[index])
        // The tab follows Hyprland, not the click, and a click leaves no
        // keyboard focus line under it.
        strip.currentIndex = Qt.binding(() => win.activeIndex)
        frame.forceActiveFocus()
      }

      WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => win.step(event.angleDelta.y > 0 ? -1 : 1)
      }
    }

    // ---- right: media, network, volume, battery, memory, clock, tray,
    // update ----

    Row {
      id: slots

      x: frame.width - win.inset - width
      y: frame.bandTop
      height: win.band
      spacing: Nc.px(Tokens.shape.hubBar.slotPitch)

      Slot {
        id: mediaSlot

        visible: win.bar.playing
        icon: "media"
        label: win.bar.track
        style: "hubTab"
        marquee: true
        onClicked: win.bar.playPause()
      }

      Slot {
        id: networkSlot

        icon: win.bar.network === "wired" ? "ethernet" : win.bar.network === "wifi" ? "signal" : "signal-off"
        iconInk: win.bar.network === "" ? Tokens.color.redMid : Tokens.color.red
        onClicked: win.bar.openHub("network")
        onContext: win.bar.toggleWifi()
      }

      // The currency slot holds the battery when there is one, else volume
      // (SURFACES.md S03).
      Slot {
        id: volumeSlot

        readonly property bool currency: !win.bar.hasBattery

        visible: win.bar.hasSink
        icon: win.bar.muted ? "volume-mute" : "volume"
        iconInk: currency ? Tokens.color.gold : Tokens.color.red
        label: String(win.bar.volume)
        style: currency ? "resource" : "hubTab"
        labelInk: win.bar.muted ? Tokens.color.redMid : Tokens.color.red
        onClicked: win.bar.openHub("sound")
        onContext: win.bar.toggleMute()
        onWheel: by => win.bar.setVolume(-by * 0.05)
      }

      Slot {
        id: batterySlot

        visible: win.bar.hasBattery
        icon: win.bar.charging ? "battery-charge" : "battery"
        iconInk: Tokens.color.gold
        label: String(win.bar.battery)
        style: "resource"
        onClicked: win.bar.openHub("power")
      }

      Slot {
        id: memorySlot

        visible: win.bar.memory !== null
        icon: "memory"
        label: Model.memoryText(win.bar.memory)
        style: "resource"
        onClicked: Quickshell.execDetached(["omarchy-launch-or-focus-tui", "btop"])
      }

      Slot {
        id: clockSlot

        label: Qt.formatTime(win.bar.now, "HH:mm")
        style: "resource"
        onClicked: win.bar.openHub("time")

        Column {
          // Weekday over date, together as tall as the clock's capitals.
          x: clockSlot.textRight + Nc.px(Tokens.shape.hubBar.dateGap)
          y: clockSlot.valueLine - height + Nc.line(Tokens.shape.strokeStrong)

          NcLabel {
            text: Qt.formatDate(win.bar.now, "ddd").toUpperCase()
            style: "barDate"
            color: Tokens.color.red
          }

          NcLabel {
            text: Qt.formatDate(win.bar.now, "d MMM").toUpperCase()
            style: "barDate"
            color: Tokens.color.redMid
          }
        }

        extra: Nc.px(Tokens.shape.hubBar.dateGap) + Math.max(dayWidth.implicitWidth, dateWidth.implicitWidth)

        NcLabel {
          id: dayWidth

          visible: false
          text: Qt.formatDate(win.bar.now, "ddd").toUpperCase()
          style: "barDate"
        }

        NcLabel {
          id: dateWidth

          visible: false
          text: Qt.formatDate(win.bar.now, "d MMM").toUpperCase()
          style: "barDate"
        }
      }

      // The tray: a chevron that opens a drawer of the apps' icons.
      Row {
        id: traySlot

        property bool open: false

        visible: SystemTray.items.values.length > 0
        height: win.band
        spacing: Nc.px(Tokens.shape.chamfer.md)

        Repeater {
          model: traySlot.open ? SystemTray.items.values : []

          Item {
            id: trayItem

            required property var modelData

            anchors.verticalCenter: parent.verticalCenter
            width: Nc.px(Tokens.shape.tabIconSize)
            height: width

            Image {
              anchors.fill: parent
              source: trayItem.modelData.icon
              sourceSize: Qt.size(Math.ceil(width * Nc.dpr), Math.ceil(height * Nc.dpr))
              fillMode: Image.PreserveAspectFit
            }

            MouseArea {
              anchors.fill: parent
              acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
              cursorShape: Qt.PointingHandCursor
              onClicked: mouse => {
                const item = trayItem.modelData
                if (mouse.button === Qt.MiddleButton) item.secondaryActivate()
                else if (mouse.button === Qt.RightButton || item.onlyMenu) {
                  const at = trayItem.mapToItem(frame, mouse.x, mouse.y)
                  if (item.hasMenu) item.display(win, at.x, at.y)
                } else item.activate()
              }
              onWheel: wheel => trayItem.modelData.scroll(wheel.angleDelta.y, false)
            }
          }
        }

        Slot {
          icon: "arrow"
          iconInk: traySlot.open ? Tokens.color.cyan : Tokens.color.red
          iconTurn: traySlot.open ? 0 : 180
          onClicked: traySlot.open = !traySlot.open
        }
      }

      Slot {
        visible: win.bar.updateAvailable
        icon: "update"
        iconInk: Tokens.color.gold
        onClicked: win.bar.runUpdate()
      }
    }
  }

  // ---- parts ----

  // A hub stat: big numeral, caps label whose capitals start level with the
  // numeral's, and a pip row under the label (inventory LEVEL, STREET CRED).
  component Stat: Item {
    id: stat

    property string numeral: ""
    property string label: ""
    property color ink: Tokens.color.cyanHot
    property color labelInk: Tokens.color.cyanSoft
    property var pips: []
    property color pipInk: Tokens.color.cyan

    signal clicked()
    signal wheel(int by)

    width: caption.x + Math.max(caption.width, meter.width)

    NcLabel {
      id: big

      y: Nc.px(Tokens.shape.hubBar.statBaseline) - baselineOffset
      text: stat.numeral
      style: "stat"
      color: stat.ink
    }

    NcLabel {
      id: caption

      anchors.left: big.right
      anchors.leftMargin: Nc.px(Tokens.shape.hubBar.statGap) - Nc.px(Tokens.shape.stroke) * 2
      anchors.baseline: big.baseline
      anchors.baselineOffset: Nc.snap(capHeight - big.capHeight)
      text: stat.label
      style: "heading"
      color: stat.labelInk
    }

    NcPips {
      id: meter

      x: caption.x - Nc.px(Tokens.shape.strokeStrong)
      y: Nc.px(Tokens.shape.hubBar.pipTop)
      model: stat.pips
      color: stat.pipInk
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: stat.clicked()
      onWheel: wheel => stat.wheel(wheel.angleDelta.y > 0 ? -1 : 1)
    }
  }

  // A resource slot: glyph, then a value standing on the slot baseline
  // (inventory 37/200, 786). `extra` leaves room after the value for
  // something drawn there (the clock's date).
  component Slot: Item {
    id: slot

    property string icon: ""
    property color iconInk: Tokens.color.red
    property real iconTurn: 0
    property string label: ""
    property string style: "resource"
    property color labelInk: Tokens.color.red
    property bool marquee: false
    property real extra: 0
    // Resource values stand on the resource baseline (inventory 57); the
    // smaller ones on the stat baseline, so their capitals sit level with
    // the tab labels.
    readonly property real valueLine: Nc.px(style === "resource" ? Tokens.shape.hubBar.resourceBaseline : Tokens.shape.hubBar.statBaseline)
    readonly property bool small: style !== "resource" && label !== ""
    readonly property real textRight: textBox.x + textBox.width
    readonly property bool hot: area.containsMouse

    signal clicked()
    signal context()
    signal wheel(int by)

    width: (textBox.visible ? textBox.x + textBox.width : glyph.visible ? glyph.width : 0) + extra
    // The band, as the row the slot stands in.
    height: parent ? parent.height : 0

    NcIcon {
      id: glyph

      visible: slot.icon !== ""
      // On the baseline beside a resource value; centred on the capitals
      // of a smaller one.
      y: slot.small ? Math.round(slot.valueLine - value.capHeight / 2 - height / 2) : slot.valueLine - height
      source: slot.icon !== "" ? Qt.resolvedUrl("kit/icons/" + slot.icon + ".svg") : ""
      color: slot.hot && Nc.lit(slot.iconInk) ? Tokens.color.redHot : slot.iconInk
      size: Nc.px(slot.style === "resource" ? Tokens.shape.iconSize : Tokens.shape.tabIconSize)
      rotation: slot.iconTurn
    }

    Item {
      id: textBox

      visible: slot.label !== ""
      x: glyph.visible ? glyph.width + Nc.px(Tokens.shape.hubBar.slotGap) : 0
      width: slot.marquee ? Math.min(value.implicitWidth, Nc.px(Tokens.shape.hubBar.marquee)) : value.implicitWidth
      height: parent.height
      clip: slot.marquee

      NcLabel {
        id: value

        y: slot.valueLine - baselineOffset
        text: slot.label
        style: slot.style
        color: slot.hot ? Tokens.color.redHot : slot.labelInk

        // A title longer than its window runs to its end and back.
        readonly property real overflow: Math.max(0, implicitWidth - textBox.width)
        readonly property int travel: Commons.Style.duration(overflow / Nc.s / Tokens.motion.bar.marqueePxPerSecond * 1000)

        SequentialAnimation on x {
          running: slot.marquee && slot.visible && value.overflow > 0 && value.travel > 0
          loops: Animation.Infinite
          onRunningChanged: if (!running) value.x = 0

          PauseAnimation { duration: Commons.Style.duration(Tokens.motion.bar.marqueePauseMs) }
          NumberAnimation { to: -value.overflow; duration: value.travel }
          PauseAnimation { duration: Commons.Style.duration(Tokens.motion.bar.marqueePauseMs) }
          NumberAnimation { to: 0; duration: value.travel }
        }
      }
    }

    MouseArea {
      id: area

      anchors.fill: parent
      hoverEnabled: true
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      cursorShape: Qt.PointingHandCursor
      onClicked: mouse => mouse.button === Qt.RightButton ? slot.context() : slot.clicked()
      onWheel: wheel => slot.wheel(wheel.angleDelta.y > 0 ? -1 : 1)
    }
  }

  // What this bar shows and where, for Bar.qml's state() IPC call: the
  // scenes read it to check the bar and to find where to click.
  function describe() {
    const centre = item => {
      if (!item || !item.visible) return null
      const p = item.mapToItem(null, item.width / 2, item.height / 2)
      return [Math.round(p.x), Math.round(p.y)]
    }
    const first = strip.x + Nc.px(Tokens.shape.keyChip.size + Tokens.shape.controlHeight + Tokens.shape.chamfer.md)
    const tabAt = []
    for (let i = 0; i < win.ids.length; i++)
      tabAt.push([Math.round(first + (frame.tabStops[i] || 0) + Nc.px(Tokens.shape.tabIconSize) / 2), Math.round(strip.y + strip.height / 2)])
    return {
      active: win.activeId, ids: win.ids, tabs: win.tabs.map(t => t.label), app: win.appName,
      windows: win.activeWindows.length, stops: frame.tabStops, thickness: win.thickness,
      at: {
        tabs: tabAt, workspace: centre(workspaceStat), network: centre(networkSlot), volume: centre(volumeSlot),
        battery: centre(batterySlot), memory: centre(memorySlot), clock: centre(clockSlot), media: centre(mediaSlot), tray: centre(traySlot)
      }
    }
  }

  Component.onCompleted: win.bar.enlist(win)
  Component.onDestruction: win.bar.delist(win)
}
