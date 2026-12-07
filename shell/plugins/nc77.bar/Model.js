.pragma library

// Pure helpers of the bar: what an app is called and drawn as, which
// workspaces a monitor's bar shows, memory and the display cutout. No state.

// Hyprland numbers workspaces in a block of ten per monitor: 1-10, 11-20...
// (upstream default/hypr/monitor-workspaces.lua, bar/widgets/Workspaces.qml).
var SLOTS = 10

// The glyph kind of a tab, from its app's class (kit icons ws-<kind>.svg).
var KINDS = [
  ["terminal", /ghostty|alacritty|kitty|foot|wezterm|xterm|konsole|terminal|tmux/],
  ["browser", /chrom|firefox|brave|zen|vivaldi|qutebrowser|librewolf|browser|epiphany/],
  ["files", /\bfolio\b|nautilus|thunar|dolphin|nemo|pcmanfm|files|yazi/],
  ["editor", /code|codium|nvim|neovide|zed|vim|cursor|sublime|typora|obsidian|libreoffice|editor|writer/],
  ["media", /mpv|vlc|spotify|imv|celluloid|player|music|video|obs|kdenlive|pinta/],
  ["chat", /signal|discord|slack|telegram|whatsapp|element|vesktop|teams|zoom|chat|hey/]
]

function kindOf(appClass) {
  var name = String(appClass || "").toLowerCase()
  if (name === "") return "empty"
  for (var i = 0; i < KINDS.length; i++) {
    if (KINDS[i][1].test(name)) return KINDS[i][0]
  }
  return "app"
}

// A window class as a short caps name: the last part of a reverse-domain id
// (com.mitchellh.ghostty), without a trailing -browser or -desktop, cut to
// `limit` characters.
function shortName(appClass, limit) {
  var name = String(appClass || "")
  var parts = name.split(".")
  name = parts[parts.length - 1] || name
  name = name.replace(/[-_](browser|desktop|bin|app|stable|beta|client)$/i, "")
  name = name.replace(/[-_]+/g, " ").trim()
  if (limit > 0 && name.length > limit) name = name.slice(0, limit).trim()
  return name.toUpperCase()
}

function blockOf(id) {
  return Math.floor((id - 1) / SLOTS)
}

function slotOf(id) {
  return (id - 1) % SLOTS + 1
}

// The key that focuses a workspace: its slot's digit, 0 for the tenth.
function keyOf(id) {
  return id > 0 ? String(slotOf(id) % SLOTS) : ""
}

// The workspaces a monitor's bar shows, as upstream's workspace widget lists
// them: the first five of its block, any others of the block that exist, then
// visitors from a monitor that is gone. `workspaces` are Quickshell's.
function workspaceIds(workspaces, block, monitorName) {
  var base = block * SLOTS
  var ids = [base + 1, base + 2, base + 3, base + 4, base + 5]
  var guests = []
  var list = workspaces || []
  for (var i = 0; i < list.length; i++) {
    var ws = list[i]
    var id = ws ? ws.id : 0
    if (!(id > 0)) continue
    if (blockOf(id) === block) {
      if (ids.indexOf(id) === -1) ids.push(id)
    } else if (ws.monitor && ws.monitor.name === monitorName && guests.indexOf(id) === -1) {
      guests.push(id)
    }
  }
  ids.sort(function(a, b) { return a - b })
  guests.sort(function(a, b) { return a - b })
  return ids.concat(guests)
}

// Hyprland writes addresses with 0x in IPC and without it elsewhere.
function sameAddress(a, b) {
  var x = String(a || "").replace(/^0x/, "")
  var y = String(b || "").replace(/^0x/, "")
  return x !== "" && x === y
}

// /proc/meminfo as { total, used } in GiB, or null.
function memory(text) {
  var total = 0, available = -1
  var lines = String(text || "").split("\n")
  for (var i = 0; i < lines.length; i++) {
    var m = /^(MemTotal|MemAvailable):\s+(\d+)/.exec(lines[i])
    if (!m) continue
    if (m[1] === "MemTotal") total = Number(m[2])
    else available = Number(m[2])
  }
  if (!(total > 0) || available < 0) return null
  var gib = 1024 * 1024
  return { total: total / gib, used: (total - available) / gib }
}

// "5.1/16": used with one decimal, total whole.
function memoryText(mem) {
  if (!mem) return ""
  return mem.used.toFixed(1) + "/" + Math.round(mem.total)
}

// Display cutouts as upstream's bar reads them from
// /usr/share/omarchy-platform/display-cutouts.json (docs/omarchy-shell.md,
// bar/BarModel.js): [{ connector, width, height, top }] in physical px.
function parseCutouts(text) {
  var parsed
  try {
    parsed = JSON.parse(String(text || ""))
  } catch (e) {
    return []
  }
  var panels = parsed && Array.isArray(parsed.panels) ? parsed.panels : []
  var out = []
  for (var i = 0; i < panels.length; i++) {
    var p = panels[i] || {}
    var w = Number(p.width), h = Number(p.height), top = Number(p.top)
    if (typeof p.connector !== "string" || p.connector === "") continue
    if (!(w > 0) || !(h > 0) || !(top > 0) || top >= h) continue
    out.push({ connector: p.connector, width: w, height: h, top: top })
  }
  return out
}

// Logical rows a top bar must cover on this screen for its camera cutout, or
// 0. `mode` is Hyprland's { width, height, transform } for the screen.
function cutoutFloor(cutouts, screenName, logicalWidth, mode) {
  var name = String(screenName || "")
  var w = Number(mode && mode.width), h = Number(mode && mode.height)
  if (!(w > 0) || !(h > 0) || !(logicalWidth > 0)) return 0
  var transform = Number(mode.transform) || 0
  if (transform !== 0 && transform !== 4) return 0
  for (var i = 0; i < cutouts.length; i++) {
    var c = cutouts[i]
    if (name.indexOf(c.connector) !== 0) continue
    if (Math.abs(w - c.width) <= 4 && Math.abs(h - c.height) <= 4)
      return Math.ceil(c.top * logicalWidth / w)
  }
  return 0
}
