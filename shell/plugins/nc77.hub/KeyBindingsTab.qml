// KEY BINDINGS: every binding Hyprland has, read-only, under a band per
// group, each row its action and the keys as chips (key-bindings), with a
// filter on top.
//
// The list is Omarchy's own: `omarchy-menu-keybindings --print`, the
// keybindings menu's list (Hyprland's binds with their descriptions, keys
// named for the keyboard layout, alternative chords on one row, in the
// menu's order). The groups are the files Omarchy declares them in
// ($OMARCHY_PATH/default/hypr/bindings/<group>.lua, and the user's
// ~/.config/hypr/bindings.lua): a binding goes under the file whose o.bind
// carries its description; the groups follow Omarchy's own order. It is read once when the tab opens; the side
// button opens the user's bindings file in the editor.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import "kit"

HubTab {
  id: tab

  readonly property string userFile: Quickshell.env("HOME") + "/.config/hypr/bindings.lua"

  // [{ name, items: [{ action, chords, text }] }], in the order the menu
  // lists the first binding of each group.
  property var groups: []
  property bool read: false
  property string filter: ""
  readonly property string needle: filter.trim().toLowerCase()
  readonly property int total: groups.reduce(function(n, g) { return n + g.items.length }, 0)
  readonly property int matching: {
    let n = 0
    for (let i = 0; i < groups.length; i++)
      for (let j = 0; j < groups[i].items.length; j++)
        if (matches(groups[i].items[j])) n++
    return n
  }

  readonly property var groupOrder: ["applications.lua", "tiling.lua", "utilities.lua", "media.lua", "clipboard.lua", "input-method.lua", "dictation.lua", "jis.lua"]
  readonly property url mouse: Qt.resolvedUrl("kit/icons/mouse.svg")
  // Hyprland's names for the media keys, as the keycaps print them.
  readonly property var keyNames: ({
    XF86AudioRaiseVolume: "VOL+", XF86AudioLowerVolume: "VOL-", XF86AudioMute: "MUTE", XF86AudioMicMute: "MIC",
    XF86MonBrightnessUp: "BRT+", XF86MonBrightnessDown: "BRT-", XF86KbdBrightnessUp: "KBD+", XF86KbdBrightnessDown: "KBD-",
    XF86AudioPlay: "PLAY", XF86AudioPause: "PAUSE", XF86AudioNext: "NEXT", XF86AudioPrev: "PREV", XF86AudioStop: "STOP",
    XF86Calculator: "CALC", XF86PowerOff: "POWER", XF86TouchpadToggle: "PAD", XF86Search: "SEARCH",
    mouse_down: "WHEEL DOWN", mouse_up: "WHEEL UP", grave: "~", Print: "PRINT"
  })

  function matches(item) {
    return needle === "" || item.text.indexOf(needle) >= 0
  }

  function groupShown(group) {
    for (let i = 0; i < group.items.length; i++)
      if (matches(group.items[i])) return true
    return false
  }

  function key(name) {
    let n = String(name).trim()
    if (/MOUSE BUTTON$/i.test(n)) return { icon: tab.mouse }
    if (keyNames[n] !== undefined) return { label: keyNames[n] }
    return { label: n.replace(/^XF86/, "").toUpperCase() }
  }

  // "SUPER SHIFT + RETURN / SUPER SHIFT + B" to chords of keys.
  function chordsOf(text) {
    return text.split(" / ").map(function(chord) {
      let plus = chord.lastIndexOf(" + ")
      let mods = plus >= 0 ? chord.slice(0, plus).trim().split(/\s+/).filter(function(m) { return m.length > 0 }) : []
      let last = plus >= 0 ? chord.slice(plus + 3) : chord
      return mods.map(tab.key).concat([tab.key(last)])
    })
  }

  function groupName(file) {
    if (file === "user") return t("keys.group.user", "Your Bindings")
    if (file === "") return t("keys.group.other", "Other")
    let base = file.replace(/\.lua$/, "")
    let english = base.length <= 3 ? base.toUpperCase() : base.split("-").map(function(w) { return w.charAt(0).toUpperCase() + w.slice(1) }).join(" ")
    return t("keys.group." + base, english)
  }

  function parse(text) {
    let parts = String(text).split("\n@@sources@@\n")
    let sources = [], prefixes = []
    String(parts[1] || "").split("\n").forEach(function(line) {
      let f = line.split("\t")
      if (f.length < 3 || !f[1]) return
      // A description built in a loop ("Switch to workspace " .. n) matches by
      // its start.
      if (f[2] === "+") prefixes.push({ file: f[0], text: f[1] })
      else sources.push({ file: f[0], text: f[1] })
    })
    let fileOf = function(action) {
      let file = ""
      for (let i = 0; i < sources.length; i++)
        if (sources[i].text === action) file = sources[i].file
      if (file !== "") return file
      for (let i = 0; i < prefixes.length; i++)
        if (action.indexOf(prefixes[i].text) === 0) file = prefixes[i].file
      return file
    }
    let order = [], byFile = {}
    String(parts[0]).split("\n").forEach(function(line) {
      let arrow = line.indexOf(" → ")
      if (arrow < 0) return
      let keys = line.slice(0, arrow).trim(), action = line.slice(arrow + 3).trim()
      if (keys === "" || action === "") return
      let file = fileOf(action)
      if (byFile[file] === undefined) {
        byFile[file] = []
        order.push(file)
      }
      byFile[file].push({ action: action, chords: tab.chordsOf(keys), text: (action + " " + keys).toLowerCase() })
    })
    // Omarchy's groups in the order of its manual (apps, windows, the
    // rest), any other file after them, then the user's, then Other.
    let rank = function(f) {
      let i = tab.groupOrder.indexOf(f)
      return i >= 0 ? i : f === "user" ? tab.groupOrder.length + 1 : f === "" ? tab.groupOrder.length + 2 : tab.groupOrder.length
    }
    order.sort(function(a, b) { return rank(a) - rank(b) })
    groups = order.map(function(f) { return { name: tab.groupName(f), items: byFile[f] } })
    read = true
  }

  Process {
    running: true
    command: ["bash", "-c", "omarchy-menu-keybindings --print 2>/dev/null\n"
      + "printf '\\n@@sources@@\\n'\n"
      + "for f in \"$OMARCHY_PATH\"/default/hypr/bindings/*.lua \"$1\"; do\n"
      + "  [[ -f $f ]] || continue\n"
      + "  n=${f##*/}; [[ $f == \"$1\" ]] && n=user\n"
      + "  sed -nE 's/^[[:space:]]*o\\.(re)?bind\\([^,]*,[[:space:]]*\"([^\"]*)\"[[:space:]]*(\\.\\.)?.*/\\2\\t\\3/p' \"$f\" |\n"
      + "    while IFS=$'\\t' read -r d c; do printf '%s\\t%s\\t%s\\n' \"$n\" \"$d\" \"${c:+${c/../+}}\"; done\n"
      + "done", "omarchy-2077-hub", tab.userFile]
    stdout: StdioCollector {
      id: listed

      onStreamFinished: tab.parse(listed.text)
    }
  }

  info: ({ read: read, total: total, matching: matching, filter: filter, groups: groups.map(function(g) { return g.name + ":" + g.items.length }) })

  rows: {
    let out = [{
      label: t("keys.filter", "Search"), control: "field", reset: "",
      placeholder: t("keys.filter.hint", "Type an action or a key"),
      get: function() { return tab.filter },
      set: function(text) { tab.filter = String(text) }
    }]
    if (!read) {
      out.push({ label: t("keys.reading", "Reading key bindings"), control: "note" })
      return out
    }
    if (groups.length === 0) {
      out.push({ label: t("keys.none", "No key bindings could be read"), control: "note" })
      return out
    }
    groups.forEach(function(group) {
      out.push({ band: group.name, shown: function() { return tab.groupShown(group) } })
      group.items.forEach(function(item) {
        out.push({ label: item.action, control: "keys", keys: item.chords, shown: function() { return tab.matches(item) } })
      })
    })
    out.push({ label: t("keys.noMatch", "No binding matches"), control: "note", shown: function() { return tab.matching === 0 } })
    return out
  }

  side: [
    {
      label: t("keys.side.edit", "Edit Bindings"), key: "Z",
      run: function() {
        if (!tab.hub) return
        // Run first: hiding the hub unloads it.
        tab.hub.run(["omarchy-launch-config-editor", tab.userFile])
        tab.hub.dismiss()
      }
    }
  ]
}
