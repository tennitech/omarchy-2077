.pragma library

// Pure helpers of the desktop HUD: the tickers' readings from /proc, the
// minimap's geometry, and the window list as Hyprland reports it. No state.

// ---- tickers ----

// The first line of /proc/stat as { busy, total } jiffies.
function cpuTimes(text) {
  const line = String(text || "").split("\n")[0] || ""
  const f = line.trim().split(/\s+/)
  if (f[0] !== "cpu") return null
  let total = 0
  for (let i = 1; i < f.length && i <= 8; i++) total += Number(f[i]) || 0
  const idle = (Number(f[4]) || 0) + (Number(f[5]) || 0)
  return { busy: total - idle, total: total }
}

// CPU use in percent between two readings, or -1 without both.
function cpuPercent(before, after) {
  if (!before || !after) return -1
  const total = after.total - before.total
  if (total <= 0) return -1
  return Math.max(0, Math.min(100, (after.busy - before.busy) * 100 / total))
}

// Memory in use in percent, from /proc/meminfo; -1 when it cannot be read.
function memPercent(text) {
  const total = /MemTotal:\s+(\d+)/.exec(String(text || ""))
  const avail = /MemAvailable:\s+(\d+)/.exec(String(text || ""))
  if (!total || !avail || Number(total[1]) <= 0) return -1
  return Math.max(0, Math.min(100, (1 - Number(avail[1]) / Number(total[1])) * 100))
}

// Bytes received and sent by every interface but loopback, from /proc/net/dev.
function netBytes(text) {
  const lines = String(text || "").split("\n")
  let bytes = 0
  let seen = false
  for (let i = 2; i < lines.length; i++) {
    const m = /^\s*([^:\s]+):\s*(.*)$/.exec(lines[i])
    if (!m || m[1] === "lo") continue
    const f = m[2].trim().split(/\s+/)
    bytes += (Number(f[0]) || 0) + (Number(f[8]) || 0)
    seen = true
  }
  return seen ? bytes : -1
}

// A rate in bytes per second as a short figure: 820, 14K, 2.1M, 1.3G.
function rateText(bytesPerSecond) {
  const v = Math.max(0, Number(bytesPerSecond) || 0)
  const units = [["G", 1e9], ["M", 1e6], ["K", 1e3]]
  for (let i = 0; i < units.length; i++) {
    if (v >= units[i][1]) {
      const n = v / units[i][1]
      return (n < 10 ? n.toFixed(1) : String(Math.round(n))) + units[i][0]
    }
  }
  return String(Math.round(v))
}

// The change since the last reading, one decimal, without its sign.
function deltaText(now, before) {
  if (now < 0 || before < 0) return "0.0"
  return Math.abs(now - before).toFixed(1)
}

// ---- windows ----

function ipc(toplevel) {
  return toplevel && toplevel.lastIpcObject ? toplevel.lastIpcObject : {}
}

// Whether a window takes part in the layout of its workspace: mapped, not
// hidden and not floating.
function tiled(toplevel) {
  const o = ipc(toplevel)
  if (o.mapped === false || o.hidden === true) return false
  return o.floating !== true
}

// Hyprland's fullscreen state: 0 none, 1 maximized, 2 and 3 fullscreen.
function fullscreenOf(toplevel) {
  const o = ipc(toplevel)
  return Number(o.fullscreen) || 0
}

function sameAddress(a, b) {
  const x = String(a || "").replace(/^0x/, "")
  const y = String(b || "").replace(/^0x/, "")
  return x !== "" && x === y
}

// A window's rectangle on the monitor's area, as fractions of it:
// { x, y, w, h } in 0..1, or null when Hyprland has not said where it is.
function placeOf(toplevel, area) {
  const o = ipc(toplevel)
  if (!o.at || !o.size || !area || area.width <= 0 || area.height <= 0) return null
  const x = (Number(o.at[0]) - area.x) / area.width
  const y = (Number(o.at[1]) - area.y) / area.height
  const w = Number(o.size[0]) / area.width
  const h = Number(o.size[1]) / area.height
  if (!(w > 0) || !(h > 0)) return null
  const x0 = Math.max(0, Math.min(1, x))
  const y0 = Math.max(0, Math.min(1, y))
  return { x: x0, y: y0, w: Math.max(0, Math.min(1, x + w) - x0), h: Math.max(0, Math.min(1, y + h) - y0) }
}

// The largest rectangle of the given aspect (width over height) that fits
// in a box, centred in it: { x, y, w, h }.
function fit(boxW, boxH, aspect) {
  if (!(aspect > 0) || boxW <= 0 || boxH <= 0) return { x: 0, y: 0, w: Math.max(0, boxW), h: Math.max(0, boxH) }
  let w = boxW
  let h = w / aspect
  if (h > boxH) {
    h = boxH
    w = h * aspect
  }
  return { x: (boxW - w) / 2, y: (boxH - h) / 2, w: w, h: h }
}

// A title for the marquee: one line, no runs of white space.
function oneLine(text) {
  return String(text || "").replace(/\s+/g, " ").trim()
}
