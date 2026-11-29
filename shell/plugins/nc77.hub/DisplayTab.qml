// DISPLAY: one group per monitor (resolution and refresh, scale,
// orientation, brightness where the display has a control) and Night Light
// (switch and warmth). The commands are upstream's (Omarchy 4.5 monitor
// panel and night light, shell/plugins/panels/monitor,
// shell/plugins/services/nightlight):
//   - monitors read with hyprctl monitors -j, again on Hyprland's monitor
//     events and after each change;
//   - scale: omarchy-hyprland-monitor-scaling <scale> (on the focused
//     monitor, so another monitor is focused first), from upstream's presets
//     that divide the mode cleanly (its Model.js availableScales, ported);
//   - resolution and orientation: omarchy-hyprland-monitor-resolution /
//     -rotate where Omarchy has them (after 4.5), else hl.monitor through
//     hyprctl eval, as those commands and 4.5's scaling do. A change asks
//     "Keep this display mode?" and goes back to the old mode on Revert, Esc
//     or no answer within Tokens.motion.keepMode.ms;
//   - brightness: omarchy-brightness-display [--no-osd] --monitor <name>;
//   - Night Light: omarchy-toggle-nightlight (--status to read), the warmth
//     with hyprctl hyprsunset temperature, after which the shell's night
//     light service is told to read it again.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.Commons as Commons
import "kit"

HubTab {
  id: tab

  // Upstream's scale presets (omarchy-hyprland-monitor-scaling SCALES).
  readonly property var scalePresets: [1, 1.25, 1.6, 2, 3, 4]
  readonly property var turns: [t("display.turn.0", "Normal"), t("display.turn.90", "90°"), t("display.turn.180", "180°"), t("display.turn.270", "270°")]
  // Night light: off is 6500 K; on is 4000 K (upstream's toggle); warmth
  // runs from warmCool (0) to warmCool - 100 * warmStep (100).
  readonly property int warmCool: 5500
  readonly property int warmStep: 30

  // hyprctl monitors -j as read.
  property var monitors: []
  // The groups' structure: [{ name, bright }], changed only when that changes.
  property var groups: []
  // name -> brightness percent; a missing name has no control.
  property var brightness: ({})
  property bool brightRead: false
  property var night: ({ enabled: false, temperature: null })
  property bool nightRead: false
  // The action running and the one waiting after it (argv).
  property var queued: null
  // A read asked for while one runs: that one may have started before the
  // change it is wanted for (a revert landing mid-read), so it runs again.
  property bool readAgain: false

  function same(a, b): bool {
    return JSON.stringify(a) === JSON.stringify(b)
  }

  function monitorOf(name): var {
    for (let i = 0; i < monitors.length; i++)
      if (monitors[i] && monitors[i].name === name) return monitors[i]
    return null
  }

  function safe(name): bool {
    return /^[A-Za-z0-9._-]+$/.test(String(name))
  }

  // ---- modes ----

  // "1920x1080@60.00Hz" -> { w, h, r }
  function parseMode(text): var {
    let m = /^(\d+)x(\d+)@([0-9.]+)Hz$/.exec(String(text))
    return m ? { w: Number(m[1]), h: Number(m[2]), r: Number(m[3]), raw: String(text).replace(/Hz$/, "") } : null
  }

  function modesOf(name): var {
    let m = monitorOf(name), out = [], seen = {}
    let list = m && Array.isArray(m.availableModes) ? m.availableModes : []
    for (let i = 0; i < list.length; i++) {
      let p = parseMode(list[i])
      if (!p) continue
      let key = p.w + "x" + p.h + "@" + Math.round(p.r)
      if (seen[key]) continue
      seen[key] = true
      out.push(p)
    }
    if (out.length === 0 && m) out.push({ w: m.width, h: m.height, r: m.refreshRate, raw: m.width + "x" + m.height + "@" + m.refreshRate })
    return out
  }

  // The sizes the monitor offers, in its order; each at its fastest rate
  // (as omarchy-hyprland-monitor-resolution picks one).
  function sizesOf(name): var {
    let out = [], at = {}
    modesOf(name).forEach(function(p) {
      let key = p.w + "x" + p.h
      if (at[key] === undefined) {
        at[key] = out.length
        out.push(p)
      } else if (p.r > out[at[key]].r) out[at[key]] = p
    })
    return out
  }

  function sizeIndex(name): int {
    let m = monitorOf(name), list = sizesOf(name)
    for (let i = 0; m && i < list.length; i++)
      if (list[i].w === m.width && list[i].h === m.height) return i
    return 0
  }

  // The rates of the current size, fastest first.
  function ratesOf(name): var {
    let m = monitorOf(name)
    if (!m) return []
    return modesOf(name).filter(function(p) { return p.w === m.width && p.h === m.height }).sort(function(a, b) { return b.r - a.r })
  }

  function rateIndex(name): int {
    let m = monitorOf(name), list = ratesOf(name), best = 0, dist = Infinity
    for (let i = 0; m && i < list.length; i++) {
      let d = Math.abs(list[i].r - m.refreshRate)
      if (d < dist) {
        dist = d
        best = i
      }
    }
    return best
  }

  // ---- scale (upstream's Model.js: cleanScale, availableScales,
  // matchingScaleIndex) ----

  function gcd(a, b): int {
    while (b) {
      let r = a % b
      a = b
      b = r
    }
    return a
  }

  // Hyprland takes a scale only where the mode divides into whole logical
  // pixels (1/120 steps): the requested scale rounded up to the next such.
  function cleanScale(scale, w, h): real {
    let d = gcd(Math.round(w * 120), Math.round(h * 120))
    let k = Math.round(scale * 120)
    if (k > d) k = d
    while (d % k !== 0) k++
    return Math.round(k / 120 * 100) / 100
  }

  function scalesOf(name): var {
    let m = monitorOf(name)
    if (!m) return scalePresets
    let byClean = {}, order = []
    for (let i = 0; i < scalePresets.length; i++) {
      let c = cleanScale(scalePresets[i], m.width, m.height), key = String(c)
      let dist = Math.abs(scalePresets[i] - c)
      if (byClean[key] === undefined) {
        order.push(key)
        byClean[key] = { value: scalePresets[i], dist: dist }
      } else if (dist < byClean[key].dist) byClean[key] = { value: scalePresets[i], dist: dist }
    }
    return order.map(function(k) { return byClean[k].value })
  }

  function scaleIndex(name): int {
    let m = monitorOf(name), list = scalesOf(name)
    if (!m) return 0
    let best = 0, dist = Infinity
    for (let i = 0; i < list.length; i++) {
      let d = Math.abs(cleanScale(list[i], m.width, m.height) - m.scale)
      if (d < dist) {
        dist = d
        best = i
      }
    }
    return best
  }

  // ---- changing ----

  function act(argv) {
    if (actor.running) {
      queued = argv
      return
    }
    actor.command = argv
    actor.running = true
  }

  function hlMonitor(name, mode, scale, transform): var {
    return ["hyprctl", "eval", "hl.monitor({ output = \"" + name + "\", mode = \"" + mode + "\", position = \"auto\", scale = " + scale + ", transform = " + transform + " })"]
  }

  // Applies a mode or turn, then asks to keep it; Revert, Esc or silence
  // puts the old one back.
  function guarded(apply, revert) {
    act(apply)
    if (!hub) return
    hub.ask({
      kind: "destructive", icon: "display-panel",
      text: t("display.keep", "Keep this display mode?"),
      detail: t("display.keep.detail", "The old one comes back in %1 seconds.").replace("%1", Math.round(Tokens.motion.keepMode.ms / 1000)),
      confirmText: t("display.keep.yes", "Keep"), cancelText: t("display.keep.no", "Revert"),
      timeout: Tokens.motion.keepMode.ms
    }, null, function() { tab.act(revert) })
  }

  function setMode(name, p) {
    let m = monitorOf(name)
    if (!m || !p || !safe(name)) return
    if (p.w === m.width && p.h === m.height && Math.abs(p.r - m.refreshRate) < 0.01) return
    let oldMode = m.width + "x" + m.height + "@" + m.refreshRate
    let newMode = p.w + "x" + p.h + "@" + p.r
    let turn = m.transform || 0
    guarded(
      ["sh", "-c", "n=$1 m=$2; shift 2; if command -v omarchy-hyprland-monitor-resolution >/dev/null; then omarchy-hyprland-monitor-resolution --monitor \"$n\" \"$m\"; else \"$@\"; fi", "sh", name, newMode].concat(hlMonitor(name, newMode, cleanScale(m.scale, p.w, p.h), turn)),
      hlMonitor(name, oldMode, m.scale, turn))
  }

  function setTurn(name, index) {
    let m = monitorOf(name)
    if (!m || !safe(name) || index === (m.transform || 0) % 4) return
    let mode = m.width + "x" + m.height + "@" + m.refreshRate
    guarded(
      ["sh", "-c", "n=$1 d=$2; shift 2; if command -v omarchy-hyprland-monitor-rotate >/dev/null; then omarchy-hyprland-monitor-rotate --monitor \"$n\" \"$d\"; else \"$@\"; fi", "sh", name, String(index * 90)].concat(hlMonitor(name, mode, m.scale, index)),
      hlMonitor(name, mode, m.scale, m.transform || 0))
  }

  function setScale(name, index) {
    let m = monitorOf(name), s = scalesOf(name)[index]
    if (!m || s === undefined || !safe(name)) return
    // The command scales the focused monitor.
    act(["sh", "-c", "[ \"$3\" = true ] || hyprctl dispatch \"hl.dsp.focus({ monitor = \\\"$1\\\" })\" >/dev/null; omarchy-hyprland-monitor-scaling \"$2\"", "sh", name, String(s), m.focused ? "true" : "false"])
  }

  function setBrightness(name, value) {
    let next = Object.assign({}, brightness)
    next[name] = Math.round(value)
    brightness = next
    if (hub) hub.run(["omarchy-brightness-display", "--no-osd", "--monitor", name, Math.max(1, Math.round(value)) + "%"])
  }

  // ---- night light ----

  function warmthOf(temperature): int {
    if (temperature === null || temperature === undefined) return 50
    return Math.max(0, Math.min(100, Math.round((warmCool - temperature) / warmStep)))
  }

  function setNight(on) {
    if (on === (night.enabled === true)) return
    night = { enabled: on, temperature: on ? 4000 : 6500 }
    act(["omarchy-toggle-nightlight"])
  }

  function setWarmth(value) {
    let temp = warmCool - Math.round(value) * warmStep
    night = { enabled: true, temperature: temp }
    act(["sh", "-c", "pgrep -x hyprsunset >/dev/null || { setsid uwsm-app -- hyprsunset >/dev/null 2>&1 & sleep 1; }; hyprctl hyprsunset temperature \"$1\"", "sh", String(temp)])
  }

  // ---- reading ----

  function readAll() {
    if (reader.running) readAgain = true
    else reader.running = true
    if (!nightReader.running) nightReader.running = true
  }

  function parseMonitors(text) {
    let list = []
    try {
      list = JSON.parse(String(text)) || []
    } catch (e) {
      return
    }
    if (!Array.isArray(list)) return
    monitors = list
    regroup()
    let names = list.map(function(m) { return String(m.name) }).filter(safe)
    if (names.length > 0 && !brightReader.running) {
      brightReader.command = ["sh", "-c", "for m in \"$@\"; do printf '%s\\t%s\\n' \"$m\" \"$(omarchy-brightness-display --monitor \"$m\" 2>/dev/null | head -n 1)\"; done", "sh"].concat(names)
      brightReader.running = true
    }
  }

  function parseBrightness(text) {
    let next = {}
    String(text).split("\n").forEach(function(line) {
      let f = line.split("\t")
      if (f.length === 2 && /^\d+$/.test(f[1].trim())) next[f[0]] = Number(f[1].trim())
    })
    brightness = next
    brightRead = true
    regroup()
  }

  function regroup() {
    let g = monitors.map(function(m) { return { name: String(m.name), bright: tab.brightness[m.name] !== undefined } })
    if (!same(g, groups)) groups = g
  }

  Component.onCompleted: readAll()

  // Hyprland's events about monitors: read them again.
  Connections {
    target: Hyprland

    function onRawEvent(event) {
      if (/^monitor|^configreloaded/.test(String(event.name))) Qt.callLater(tab.readAll)
    }
  }

  Process {
    id: reader

    command: ["hyprctl", "monitors", "-j"]
    stdout: StdioCollector {
      id: readOut

      onStreamFinished: tab.parseMonitors(readOut.text)
    }
    onExited: {
      if (!tab.readAgain) return
      tab.readAgain = false
      Qt.callLater(function() { reader.running = true })
    }
  }

  Process {
    id: brightReader

    stdout: StdioCollector {
      id: brightOut

      onStreamFinished: tab.parseBrightness(brightOut.text)
    }
  }

  Process {
    id: nightReader

    command: ["omarchy-toggle-nightlight", "--status"]
    stdout: StdioCollector {
      id: nightOut

      onStreamFinished: {
        try {
          let s = JSON.parse(String(nightOut.text)) || {}
          tab.night = { enabled: s.enabled === true, temperature: typeof s.temperature === "number" ? s.temperature : null }
        } catch (e) {
          tab.night = { enabled: false, temperature: null }
        }
        tab.nightRead = true
      }
    }
  }

  // Runs one change at a time; afterwards the state is read again, and the
  // shell's night light service is told to read its own.
  Process {
    id: actor

    onExited: {
      Commons.IpcRegistry.call("nightlight", "refresh", [])
      if (tab.queued) {
        let next = tab.queued
        tab.queued = null
        tab.act(next)
      } else tab.readAll()
    }
  }

  info: ({
    monitors: monitors.map(function(m) {
      return { name: m.name, mode: m.width + "x" + m.height + "@" + (m.refreshRate || 0).toFixed(2), scale: m.scale, transform: m.transform, focused: m.focused }
    }),
    brightness: brightness, brightRead: brightRead, night: night, nightRead: nightRead
  })

  rows: {
    let out = []
    if (groups.length === 0) {
      out.push({ band: t("display.band", "Display") })
      out.push({ label: t("display.none", "No display found"), control: "note" })
    }
    groups.forEach(function(g) {
      const name = g.name
      out.push({ band: groups.length > 1 ? t("display.band.of", "Display %1").replace("%1", name) : t("display.band", "Display") })
      out.push({
        label: t("display.resolution", "Resolution"), control: "selector",
        options: function() { return tab.sizesOf(name).map(function(p) { return p.w + "x" + p.h }) },
        get: function() { return tab.sizeIndex(name) },
        set: function(i) { tab.setMode(name, tab.sizesOf(name)[i]) }
      })
      out.push({
        label: t("display.refresh", "Refresh Rate"), control: "selector",
        options: function() { return tab.ratesOf(name).map(function(p) { return (Math.round(p.r * 100) / 100) + " Hz" }) },
        get: function() { return tab.rateIndex(name) },
        set: function(i) { tab.setMode(name, tab.ratesOf(name)[i]) },
        enabled: function() { return tab.ratesOf(name).length > 1 }
      })
      out.push({
        label: t("display.scale", "Scale"), control: "selector",
        options: function() { return tab.scalesOf(name).map(function(s) { return Math.round(s * 100) + "%" }) },
        get: function() { return tab.scaleIndex(name) },
        set: function(i) { tab.setScale(name, i) }
      })
      out.push({
        label: t("display.orientation", "Orientation"), control: "selector",
        options: tab.turns,
        get: function() { let m = tab.monitorOf(name); return m ? (m.transform || 0) % 4 : 0 },
        set: function(i) { tab.setTurn(name, i) }
      })
      if (g.bright) out.push({
        label: t("display.brightness", "Brightness"), control: "slider", from: 1, to: 100, step: 5,
        get: function() { return tab.brightness[name] !== undefined ? tab.brightness[name] : 0 },
        set: function(v) { tab.setBrightness(name, v) },
        text: function(v) { return Math.round(v) + "%" }
      })
      else if (tab.brightRead) out.push({ label: t("display.noBrightness", "No brightness control on this display"), control: "note" })
    })
    out.push(
      { band: t("display.night", "Night Light") },
      {
        label: t("display.night", "Night Light"), control: "toggle", reset: false,
        get: function() { return tab.night.enabled === true },
        set: tab.setNight
      },
      {
        label: t("display.warmth", "Warmth"), control: "slider", from: 0, to: 100, step: 5, reset: 50,
        get: function() { return tab.night.enabled === true ? tab.warmthOf(tab.night.temperature) : 50 },
        set: tab.setWarmth,
        text: function(v) { return (tab.warmCool - Math.round(v) * tab.warmStep) + " K" },
        enabled: function() { return tab.night.enabled === true }
      }
    )
    return out
  }

  side: [
    {
      label: t("display.side.panel", "Monitor Panel"), key: "Z",
      run: function() {
        if (!tab.hub) return
        tab.hub.dismiss()
        tab.hub.run(["omarchy-shell", "shell", "summon", "omarchy.monitor", "{}"])
      }
    },
    {
      label: t("display.side.config", "Monitor Config"), key: "X",
      run: function() {
        if (!tab.hub) return
        tab.hub.dismiss()
        tab.hub.run(["omarchy-launch-editor", Quickshell.env("HOME") + "/.config/hypr/monitors.lua"])
      }
    }
  ]
}
