// One screen's HUD, on the Bottom layer: over the wallpaper, under every
// window. It takes the area the bar leaves free, so it sits under a top bar
// and above a bottom one. Places are hotspot.png's and elevator.png's
// (Tokens.shape.hud):
// - top right, the minimap: this workspace's windows as outlined rectangles
//   in proportion to the screen (the focused one cyan, the others red) on a
//   faint grid, an arrow at the focused window, the monitor's name and mode
//   in microtext above it and the clock under it. A click on a window there
//   focuses it; the minimap is the only part that takes input.
// - under it, the tracker: a red caps title and a gold line (the track
//   playing), hidden when there is nothing to track.
// - bottom right, the tickers: CPU and memory in percent with the change
//   since the last reading (green up, red down) and the network rate.
// - top centre, the marquee: the focused window's title on one line.
// - top left, the identity: the brush wordmark and the hostname.
// Each corner group is drawn on the curved screen (NcTilt, the dialog lens,
// whose slope there matches the game's minimap edges: -0.057 at the top,
// -0.036 at the bottom), so it turns towards the screen centre.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons as Commons
import "kit"
import "Model.js" as Model

// The layer-shell window itself (Quickshell.Wayland), which PanelWindow
// stands for on Wayland: qmllint reads PanelWindow as not creatable.
WlrLayershell {
  id: win

  // The shared state (Hud.qml).
  required property var hud

  // ---- this screen's workspace and windows ----

  readonly property var hyprMonitor: Hyprland.monitorFor(win.screen)
  readonly property string monitorName: win.hyprMonitor ? String(win.hyprMonitor.name) : (win.screen ? String(win.screen.name) : "")
  readonly property var activeWs: win.hyprMonitor ? win.hyprMonitor.activeWorkspace : null
  readonly property int wsId: win.activeWs ? win.activeWs.id : -1
  readonly property var toplevels: Hyprland.toplevels ? Hyprland.toplevels.values : []
  readonly property var here: {
    const out = []
    for (let i = 0; i < win.toplevels.length; i++) {
      const t = win.toplevels[i]
      if (t && t.workspace && t.workspace.id === win.wsId) out.push(t)
    }
    return out
  }
  readonly property int tiledCount: {
    let n = 0
    for (let i = 0; i < win.here.length; i++) if (Model.tiled(win.here[i])) n++
    return n
  }
  readonly property bool coveredFull: {
    for (let i = 0; i < win.here.length; i++) if (Model.fullscreenOf(win.here[i]) >= 2) return true
    return false
  }
  readonly property var focusedTop: {
    const a = Hyprland.activeToplevel
    return a && win.here.indexOf(a) >= 0 ? a : null
  }

  readonly property bool shown: win.hud.showMode !== "off" && !win.coveredFull && (win.hud.showMode === "always" || win.tiledCount === 0)
  readonly property bool minimapOn: win.shown && win.hud.widgetOn("minimap")
  readonly property bool trackerOn: win.shown && win.hud.widgetOn("tracker") && win.hud.trackerItem !== null
  readonly property bool tickersOn: win.shown && win.hud.widgetOn("tickers")
  readonly property bool marqueeOn: win.shown && win.hud.widgetOn("marquee") && win.marqueeText !== ""
  readonly property bool identityOn: win.shown && win.hud.widgetOn("identity")

  readonly property string marqueeText: win.focusedTop ? Model.oneLine(win.focusedTop.title) : ""
  readonly property string focusedClass: {
    const f = win.focusedTop
    if (!f) return ""
    if (f.wayland && f.wayland.appId) return String(f.wayland.appId)
    return f.lastIpcObject ? String(f.lastIpcObject["class"] || "") : ""
  }

  // The monitor in layout coordinates, as the window list gives them.
  readonly property var area: {
    const m = win.hyprMonitor
    const o = m && m.lastIpcObject ? m.lastIpcObject : {}
    const scale = Number(o.scale) || (m ? m.scale : 1) || 1
    const w = Number(o.width) || (m ? m.width : 0)
    const h = Number(o.height) || (m ? m.height : 0)
    const turned = (Number(o.transform) || 0) % 2 === 1
    return { x: Number(o.x) || 0, y: Number(o.y) || 0, width: (turned ? h : w) / scale, height: (turned ? w : h) / scale }
  }
  readonly property string modeText: {
    const m = win.hyprMonitor
    return m ? m.width + "X" + m.height : ""
  }

  // The windows on the minimap, bottom first: { x, y, w, h, focused, address }.
  readonly property var places: {
    const out = []
    const a = win.area
    for (let i = 0; i < win.here.length; i++) {
      const t = win.here[i]
      const p = Model.placeOf(t, a)
      if (!p) continue
      p.focused = t === win.focusedTop
      p.address = String(t.address || "")
      if (p.focused) continue
      out.push(p)
    }
    // The focused window is drawn last, over the others.
    for (let i = 0; i < win.here.length; i++) {
      const t = win.here[i]
      if (t !== win.focusedTop) continue
      const p = Model.placeOf(t, a)
      if (!p) continue
      p.focused = true
      p.address = String(t.address || "")
      out.push(p)
    }
    return out
  }

  onShownChanged: if (win.shown) win.hud.refreshWindows()

  // ---- the window ----

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }
  // Inside what other layers keep for themselves (the bar), and keeping
  // nothing.
  exclusionMode: ExclusionMode.Normal
  exclusiveZone: 0
  color: "transparent"
  visible: win.shown
  namespace: "nc77-hud"
  layer: WlrLayer.Bottom
  keyboardFocus: WlrKeyboardFocus.None
  // Input on the minimap only: everything else is the desktop's.
  mask: Region {
    item: win.minimapOn ? mapHit : null
  }

  readonly property real reservedTop: {
    const m = win.hyprMonitor
    const r = m && m.lastIpcObject && m.lastIpcObject.reserved ? m.lastIpcObject.reserved : [0, 0, 0, 0]
    return Number(r[1]) || 0
  }

  Item {
    id: frame

    // The kit's curve reads this (Nc.fromCentre): the area's corner on the
    // screen, in canvas px from the screen centre.
    readonly property point lensOrigin: Qt.point(-width / 2 / Nc.s, (win.reservedTop - (win.screen ? win.screen.height : height) / 2) / Nc.s)
    readonly property bool fx: win.hud.fx
    readonly property var lens: Tokens.shape.lens.dialog

    width: parent.width
    height: parent.height

    // ---- top right: the minimap ----

    NcTilt {
      id: minimap

      readonly property real mapW: Nc.px(Tokens.shape.hud.minimap.w)
      readonly property real mapH: Nc.px(Tokens.shape.hud.minimap.h)
      readonly property real mapPad: Nc.px(Tokens.shape.hud.minimap.pad)
      // The screen's floor inside the frame, in proportion to it.
      readonly property var floor: Model.fit(mapW - mapPad * 2, mapH - mapPad * 2, win.area.height > 0 ? win.area.width / win.area.height : 16 / 9)

      // Room above the frame for the header and the ring, right of it for
      // the ring column, and under it for the clock: the block is drawn
      // from a texture of its own bounds, so everything sits inside them.
      readonly property real head: Nc.px(Tokens.shape.hud.minimap.ring)
      readonly property real aside: Nc.px(Tokens.shape.hud.minimap.ringGap + Tokens.shape.hud.minimap.ring)

      x: frame.width - Nc.px(Tokens.shape.hud.side) - mapW
      y: Nc.px(Tokens.shape.hud.top)
      width: mapW + aside
      height: head + mapH + Nc.px(Tokens.shape.hud.minimap.timeGap) + clock.height
      lens: frame.lens
      visible: win.minimapOn

      Item {
        id: mapBody

        y: minimap.head
        width: minimap.mapW
        height: minimap.mapH

        // The monitor's name and mode as the microtext above the frame.
        NcLabel {
          x: minimap.mapW - width
          y: -Nc.px(Tokens.shape.hud.minimap.microGap) - baselineOffset
          text: win.monitorName + "  " + win.modeText
          style: "microLabel"
          color: Tokens.color.red
      }

      NcIcon {
        id: mapRing

        x: minimap.mapW + Nc.px(Tokens.shape.hud.minimap.ringGap)
        y: -minimap.head
        size: Nc.px(Tokens.shape.hud.minimap.ring)
        source: Qt.resolvedUrl("icons/ring.svg")
        color: Tokens.color.red
      }

      NcMicro {
        x: mapRing.x
        y: mapRing.y + mapRing.height + Nc.px(Tokens.shape.hud.minimap.microGap)
        seed: "nc77-hud-map-" + win.monitorName
        lines: 3
        chars: 6
        color: Tokens.color.redMid
      }

      NcCutRect {
        id: mapFrame

        width: minimap.mapW
        height: minimap.mapH
        bottomRight: 0
        fill: Tokens.color.bg
        outline: Tokens.color.cyan
        notchLength: Nc.px(Tokens.shape.hud.minimap.notchLength)
        notchDepth: Nc.px(Tokens.shape.hud.minimap.notchDepth)
      }

      // The faint grid: a red dash at every crossing.
      Repeater {
        model: Math.max(0, Math.floor((minimap.mapW - minimap.mapPad * 2) / Nc.px(Tokens.shape.hud.minimap.grid)) + 1) * Math.max(0, Math.floor((minimap.mapH - minimap.mapPad * 2) / Nc.px(Tokens.shape.hud.minimap.grid)) + 1)

        delegate: NcCutRect {
          required property int index

          readonly property real pitch: Nc.px(Tokens.shape.hud.minimap.grid)
          readonly property int columns: Math.floor((minimap.mapW - minimap.mapPad * 2) / pitch) + 1

          x: Nc.snap(minimap.mapPad + (index % columns) * pitch)
          y: Nc.snap(minimap.mapPad + Math.floor(index / columns) * pitch)
          width: Nc.px(Tokens.shape.hud.minimap.dash)
          height: Nc.px(Tokens.shape.hud.minimap.dash) / 2
          bottomRight: 0
          outline: Tokens.color.redFaint
          bloom: false
        }
      }

      Item {
        id: floorArea

        x: minimap.mapPad + minimap.floor.x
        y: minimap.mapPad + minimap.floor.y
        width: minimap.floor.w
        height: minimap.floor.h

        NcCutRect {
          anchors.fill: parent
          bottomRight: 0
          outline: Tokens.color.cyanFaint
          bloom: false
        }

        Repeater {
          model: win.places

          delegate: NcCutRect {
            required property var modelData

            readonly property real least: Nc.px(Tokens.shape.hud.minimap.windowMin)

            x: Nc.snap(modelData.x * floorArea.width)
            y: Nc.snap(modelData.y * floorArea.height)
            width: Math.max(least, Nc.snap(modelData.w * floorArea.width))
            height: Math.max(least, Nc.snap(modelData.h * floorArea.height))
            bottomRight: 0
            fill: modelData.focused ? Tokens.color.cyanFaint : Tokens.color.redFaint
            outline: modelData.focused ? Tokens.color.cyan : Tokens.color.red
          }
        }

        // Where you are: the focused window's middle, or the screen's.
        NcIcon {
          readonly property var spot: {
            const p = win.places.length > 0 ? win.places[win.places.length - 1] : null
            return p && p.focused ? Qt.point(p.x + p.w / 2, p.y + p.h / 2) : Qt.point(0.5, 0.5)
          }

          x: Nc.snap(spot.x * floorArea.width - width / 2)
          y: Nc.snap(spot.y * floorArea.height - height / 2)
          size: Nc.px(Tokens.shape.hud.minimap.arrow)
          source: Qt.resolvedUrl("icons/you.svg")
          color: Tokens.color.cyan
        }
      }

      MouseArea {
        id: mapHit

        width: minimap.mapW
        height: minimap.mapH
        acceptedButtons: Qt.LeftButton
        onClicked: mouse => {
          const mx = (mouse.x - floorArea.x) / Math.max(1, floorArea.width)
          const my = (mouse.y - floorArea.y) / Math.max(1, floorArea.height)
          for (let i = win.places.length - 1; i >= 0; i--) {
            const p = win.places[i]
            if (mx >= p.x && mx <= p.x + p.w && my >= p.y && my <= p.y + p.h) {
              win.hud.focusWindow(p.address)
              return
            }
          }
        }
      }

      NcLabel {
        id: clock

        x: minimap.mapPad
        y: minimap.mapH + Nc.px(Tokens.shape.hud.minimap.timeGap) - (baselineOffset - capHeight)
        text: win.hud.clockText
        style: "hudClock"
        color: Tokens.color.cyan
      }
      }
    }

    // ---- under it: the tracker ----

    NcTilt {
      id: tracker

      readonly property real blockW: Nc.px(Tokens.shape.hud.tracker.w)
      readonly property var item: win.hud.trackerItem || ({ title: "", line: "" })

      readonly property real head: trackMicro.height + Nc.px(Tokens.shape.hud.minimap.microGap) * 2

      x: frame.width - Nc.px(Tokens.shape.hud.side) - blockW
      y: minimap.y + minimap.head + minimap.mapH + Nc.px(Tokens.shape.hud.tracker.gap) - head
      width: blockW + minimap.aside
      height: head + trackLine.y + trackLine.height
      lens: frame.lens
      opacity: Tokens.shape.hud.alpha
      visible: win.trackerOn

      Item {
        y: tracker.head
        width: tracker.blockW
        height: trackLine.y + trackLine.height

        NcMicro {
          id: trackMicro

          x: tracker.blockW - width
          y: -tracker.head
          seed: "nc77-hud-track-" + win.monitorName
          lines: 1
          chars: 26
          color: Tokens.color.redMid
      }

      NcIcon {
        x: tracker.blockW + Nc.px(Tokens.shape.hud.minimap.ringGap)
        y: (trackTitle.capHeight - height) / 2
        size: Nc.px(Tokens.shape.hud.minimap.ring)
        source: Qt.resolvedUrl("icons/ring.svg")
        color: Tokens.color.red
      }

      NcLabel {
        id: trackTitle

        // Cap top at the block's top.
        y: -(baselineOffset - capHeight)
        width: tracker.blockW
        text: tracker.item.title
        style: "hudTitle"
        color: Tokens.color.red
        elide: Text.ElideRight
      }

      NcIcon {
        id: marker

        x: Nc.px(Tokens.shape.hud.tracker.indent)
        y: trackLine.y + trackLine.baselineOffset - height + Nc.line(Tokens.shape.stroke)
        size: Nc.px(Tokens.shape.hud.tracker.marker)
        source: Qt.resolvedUrl("icons/objective.svg")
        color: Tokens.color.gold
      }

      NcLabel {
        id: trackLine

        x: marker.x + marker.width + Nc.px(Tokens.shape.hud.tracker.markerGap)
        y: trackTitle.y + trackTitle.baselineOffset + Nc.px(Tokens.shape.hud.tracker.lineGap) - baselineOffset
        width: tracker.blockW - x
        text: tracker.item.line
        style: "hudLine"
        color: Tokens.color.gold
        elide: Text.ElideRight
      }
      }
    }

    // ---- bottom right: the tickers ----

    NcTilt {
      id: tickers

      readonly property real head: Math.max(0, Nc.px(Tokens.shape.hud.ticker.microGap) + tickMicro.height - tickerRow.baseY)

      x: frame.width - Nc.px(Tokens.shape.hud.ticker.side) - width
      y: frame.height - Nc.px(Tokens.shape.hud.ticker.bottom) - tickerRow.baseY - head
      width: tickerRow.width
      height: head + tickerRow.height
      lens: frame.lens
      opacity: Tokens.shape.hud.alpha
      visible: win.tickersOn

      NcMicro {
        id: tickMicro

        x: tickerRow.width - width
        y: tickers.head + tickerRow.baseY - Nc.px(Tokens.shape.hud.ticker.microGap) - height
        seed: "nc77-hud-ticker-" + win.monitorName
        lines: 1
        chars: 22
        color: Tokens.color.cyanDim
      }

      NcLabel {
        id: tickMetric

        visible: false
        text: "0"
        style: "hudTicker"
      }

      Row {
        id: tickerRow

        readonly property real baseY: tickMetric.baselineOffset

        y: tickers.head

        spacing: Nc.px(Tokens.shape.hud.ticker.itemGap)

        Repeater {
          model: win.hud.tickers

          delegate: Item {
            id: tick

            required property var modelData

            width: tickDelta.visible ? tickDelta.x + tickDelta.width : tickName.width
            height: tickName.height

            NcLabel {
              id: tickName

              text: tick.modelData.name + " " + tick.modelData.value
              style: "hudTicker"
              color: Tokens.color.cyan
            }

            NcIcon {
              id: tickArrow

              x: tickName.width + Nc.px(Tokens.shape.hud.ticker.arrowGap)
              y: tickName.baselineOffset - height
              visible: tick.modelData.arrow
              size: Nc.px(Tokens.shape.hud.ticker.arrow)
              source: Qt.resolvedUrl(tick.modelData.rising ? "icons/rise.svg" : "icons/fall.svg")
              color: tick.modelData.rising ? Tokens.color.green : Tokens.color.red
            }

            NcLabel {
              id: tickDelta

              x: tickArrow.x + tickArrow.width + Nc.px(Tokens.shape.hud.ticker.deltaGap)
              visible: tick.modelData.arrow
              text: tick.modelData.delta
              style: "hudTicker"
              color: Tokens.color.cyan
            }
          }
        }
      }
    }

    // ---- top centre: the marquee ----

    Item {
      id: marquee

      readonly property real lineW: Nc.px(Tokens.shape.hud.marquee.w)
      readonly property real overflow: Math.max(0, marqueeLabel.width - lineW)
      readonly property bool moving: marquee.visible && marquee.overflow > 0 && Commons.Style.duration(Tokens.motion.hud.marqueePauseMs) > 0

      x: Nc.snap((frame.width - lineW) / 2)
      y: Nc.px(Tokens.shape.hud.top)
      width: lineW
      height: marqueeClip.y + marqueeClip.height
      opacity: Tokens.shape.hud.alpha
      visible: win.marqueeOn

      NcLabel {
        y: Nc.px(Tokens.shape.hud.marquee.header) - baselineOffset
        width: marquee.lineW / 2
        text: win.focusedTopClass
        style: "hudSmall"
        color: Tokens.color.cyanDim
        elide: Text.ElideRight
      }

      NcMicro {
        x: marquee.lineW - width
        y: Nc.px(Tokens.shape.hud.marquee.header) - height
        seed: "nc77-hud-marquee-" + win.monitorName
        lines: 1
        chars: 18
        bars: 12
        color: Tokens.color.cyanDim
      }

      NcRule {
        y: Nc.px(Tokens.shape.hud.marquee.rule)
        width: marquee.lineW
        color: Tokens.color.cyanDim
      }

      Item {
        id: marqueeClip

        y: Nc.px(Tokens.shape.hud.marquee.rule) + Nc.line(Tokens.shape.stroke)
        width: marquee.lineW
        height: Nc.px(Tokens.shape.hud.marquee.baseline - Tokens.shape.hud.marquee.rule) + marqueeLabel.height - marqueeLabel.baselineOffset
        clip: true

        NcLabel {
          id: marqueeLabel

          y: marqueeClip.height - height
          text: win.marqueeText
          style: "hudTitle"
          color: Tokens.color.cyan
        }
      }

      // A title too long for the line scrolls to its end and back, resting
      // at each end; it stands still with animations off.
      SequentialAnimation {
        id: marqueeRun

        running: marquee.moving
        loops: Animation.Infinite
        onRunningChanged: if (!marqueeRun.running) marqueeLabel.x = 0

        PauseAnimation {
          duration: Commons.Style.duration(Tokens.motion.hud.marqueePauseMs)
        }
        NumberAnimation {
          target: marqueeLabel
          property: "x"
          from: 0
          to: -marquee.overflow
          duration: Commons.Style.duration(marquee.overflow * 1000 / Tokens.motion.hud.marqueePxPerSecond)
        }
        PauseAnimation {
          duration: Commons.Style.duration(Tokens.motion.hud.marqueePauseMs)
        }
        NumberAnimation {
          target: marqueeLabel
          property: "x"
          from: -marquee.overflow
          to: 0
          duration: Commons.Style.duration(marquee.overflow * 1000 / Tokens.motion.hud.marqueePxPerSecond)
        }
      }
    }

    // ---- top left: the identity ----

    NcTilt {
      id: identity

      x: Nc.px(Tokens.shape.hud.identity.x)
      y: Nc.px(Tokens.shape.hud.identity.y)
      width: wordmark.width
      height: hostLabel.y + hostLabel.height
      lens: frame.lens
      opacity: Tokens.shape.hud.alpha
      visible: win.identityOn

      Image {
        id: wordmark

        width: Nc.px(Tokens.shape.hud.identity.wordmark)
        height: Math.round(width * sourceSize.height / Math.max(1, sourceSize.width)) || Nc.px(Tokens.shape.hud.identity.wordmark / 5)
        source: Qt.resolvedUrl("wordmark-brush.svg")
        sourceSize.width: Math.round(width * Nc.dpr)
        fillMode: Image.PreserveAspectFit
        smooth: true
      }

      NcLabel {
        id: hostLabel

        y: wordmark.height + Nc.px(Tokens.shape.hud.identity.hostGap)
        text: win.hud.hostName.toUpperCase()
        style: "hudSmall"
        color: Tokens.color.cyan
      }
    }
  }

  // ---- tests ----

  function describe(): var {
    const box = item => {
      if (!item || !item.visible) return null
      const p = item.mapToItem(null, 0, 0)
      return [Math.round(p.x), Math.round(p.y), Math.round(item.width), Math.round(item.height)]
    }
    return {
      monitor: win.monitorName, workspace: win.wsId, shown: win.shown, tiled: win.tiledCount,
      fullscreen: win.coveredFull, windows: win.places.length, focusedTitle: win.marqueeText,
      area: win.area, size: [win.width, win.height],
      minimap: box(minimap), tracker: box(tracker), tickers: box(tickers), marquee: box(marquee), identity: box(identity)
    }
  }

  Component.onCompleted: win.hud.enlist(win)
  Component.onDestruction: win.hud.delist(win)
}
