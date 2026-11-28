// GRAPHICS: the effects level and its four switches, named after the game's
// own Graphics settings, the motion switches and the background.
//
// Effects and idle motion are ours, in ~/.config/omarchy-2077/fx.json, the
// file the screen shader (ADR-006, T14) and every surface's effects switch
// read: { "level": "off" | "subtle" | "full", "filmGrain",
// "chromaticAberration", "scanlines", "curvature", "idleMotion" }. Picking a
// level sets the four switches to that level's values (Tokens.fx: a value
// above 0 is on); a switch changed after that keeps its own value.
// Animations is Omarchy's own switch (omarchy-toggle-animations, read back
// through Style.reduceMotion); Login Intro is Omarchy's background intro
// switch (omarchy-theme-bg-intro, the toggle file it keeps).
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import ".."
import "../kit"

Tab {
  id: tab

  readonly property string home: Quickshell.env("HOME")
  readonly property string fxPath: (Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/omarchy-2077/fx.json"
  readonly property string introOff: home + "/.local/state/omarchy/toggles/background-intros-off"
  readonly property var effects: ["filmGrain", "chromaticAberration", "scanlines", "curvature"]

  // fx.json as read; a key it lacks takes the level's value.
  property var fx: ({})
  property var fxPending: null
  property bool introOn: true
  // Background files of the current theme, and the one in use.
  property var backgrounds: []
  property string background: ""

  readonly property string level: Tokens.fx.levels.indexOf(String(fx.level)) >= 0 ? String(fx.level) : Tokens.fx.initial

  function levelHas(lvl, name) {
    var spec = Tokens.fx[name]
    return lvl !== "off" && !!spec && Number(spec[lvl]) > 0
  }

  function effect(name) {
    return typeof fx[name] === "boolean" ? fx[name] : levelHas(level, name)
  }

  function idle() {
    return fx.idleMotion !== false
  }

  function setFx(change) {
    var next = {}
    for (var k in fx) next[k] = fx[k]
    for (var c in change) next[c] = change[c]
    fx = next
    fxPending = JSON.stringify(next, null, 2) + "\n"
    if (!writer.running) flush()
  }

  function setLevel(index) {
    var lvl = Tokens.fx.levels[index], change = { level: lvl }
    for (var i = 0; i < effects.length; i++) change[effects[i]] = levelHas(lvl, effects[i])
    setFx(change)
  }

  function flush() {
    if (fxPending === null) return
    writer.command = ["sh", "-c", "mkdir -p \"$(dirname \"$2\")\" && printf %s \"$1\" > \"$2.tmp\" && mv \"$2.tmp\" \"$2\"", "sh", fxPending, fxPath]
    fxPending = null
    writer.running = true
  }

  function pretty(path) {
    var name = String(path).replace(/^.*\//, "").replace(/\.[^.]+$/, "").replace(/^\d+-/, "").replace(/[-_]+/g, " ")
    return name.replace(/\b\w/g, function(c) { return c.toUpperCase() })
  }

  function setBackground(index) {
    if (index < 0 || index >= backgrounds.length) return
    background = backgrounds[index]
    toolRun.command = ["omarchy-theme-bg-set", background]
    toolRun.running = true
  }

  function setAnimations(on) {
    toolRun.command = ["omarchy-toggle-animations", on ? "on" : "off"]
    toolRun.running = true
  }

  function setIntro(on) {
    introOn = on
    toolRun.command = ["omarchy-theme-bg-intro", on ? "enable" : "disable"]
    toolRun.running = true
  }

  FileView {
    id: fxFile

    path: tab.fxPath
    watchChanges: true
    printErrors: false
    onLoaded: {
      var read = {}
      try {
        read = JSON.parse(fxFile.text() || "{}") || {}
      } catch (e) {
        read = {}
      }
      tab.fx = read
    }
    onLoadFailed: tab.fx = ({})
    onFileChanged: fxFile.reload()
  }

  FileView {
    id: introFile

    path: tab.introOff
    watchChanges: true
    printErrors: false
    onLoaded: tab.introOn = false
    onLoadFailed: tab.introOn = true
    onFileChanged: introFile.reload()
  }

  Process {
    id: writer

    onExited: tab.flush()
  }

  // Omarchy's own switches and the background setter; afterwards what they
  // changed is read again.
  Process {
    id: toolRun

    onExited: {
      introFile.reload()
      lister.running = true
    }
  }

  Process {
    id: lister

    running: true
    command: ["sh", "-c", "readlink -f \"$HOME/.local/state/omarchy/current/background\"; t=$(cat \"$HOME/.local/state/omarchy/current/theme.name\" 2>/dev/null); find -L \"$HOME/.config/omarchy/current/theme/backgrounds\" \"$HOME/.config/omarchy/backgrounds/$t\" -maxdepth 1 -type f 2>/dev/null | sort -u"]
    stdout: StdioCollector {
      onStreamFinished: {
        var lines = String(text).split("\n").filter(function(l) { return l.length > 0 })
        tab.background = lines.length ? lines[0] : ""
        tab.backgrounds = lines.slice(1).filter(function(l) { return /\.(png|jpe?g|webp|gif|mp4|webm|mkv|mov)$/i.test(l) })
      }
    }
  }

  rows: [
    { band: t("graphics.effects", "Effects") },
    {
      label: t("graphics.level", "Effects Level"), control: "selector", reset: Tokens.fx.levels.indexOf(Tokens.fx.initial),
      options: Tokens.fx.levels.map(function(l) { return tab.t("graphics.level." + l, l.charAt(0).toUpperCase() + l.slice(1)) }),
      get: function() { return Tokens.fx.levels.indexOf(tab.level) },
      set: tab.setLevel
    },
    {
      label: t("graphics.filmGrain", "Film Grain"), control: "toggle",
      get: function() { return tab.effect("filmGrain") },
      set: function(on) { tab.setFx({ filmGrain: on }) }
    },
    {
      label: t("graphics.chromaticAberration", "Chromatic Aberration"), control: "toggle",
      get: function() { return tab.effect("chromaticAberration") },
      set: function(on) { tab.setFx({ chromaticAberration: on }) }
    },
    {
      label: t("graphics.scanlines", "Scanlines"), control: "toggle",
      get: function() { return tab.effect("scanlines") },
      set: function(on) { tab.setFx({ scanlines: on }) }
    },
    {
      label: t("graphics.curvature", "Curvature"), control: "toggle",
      get: function() { return tab.effect("curvature") },
      set: function(on) { tab.setFx({ curvature: on }) }
    },
    { band: t("graphics.motion", "Motion") },
    {
      label: t("graphics.animations", "Animations"), control: "toggle",
      get: function() { return !Commons.Style.reduceMotion },
      set: tab.setAnimations
    },
    {
      label: t("graphics.idle", "Idle Motion"), control: "toggle", reset: true,
      get: function() { return tab.idle() },
      set: function(on) { tab.setFx({ idleMotion: on }) }
    },
    {
      label: t("graphics.intro", "Login Intro"), control: "toggle", reset: true,
      get: function() { return tab.introOn },
      set: tab.setIntro
    },
    { band: t("graphics.background", "Background") },
    {
      label: t("graphics.wallpaper", "Wallpaper"), control: "selector",
      options: function() { return tab.backgrounds.length ? tab.backgrounds.map(tab.pretty) : [tab.t("graphics.wallpaper.none", "None")] },
      get: function() { return Math.max(0, tab.backgrounds.indexOf(tab.background)) },
      set: tab.setBackground,
      enabled: function() { return tab.backgrounds.length > 1 }
    }
  ]

  side: [
    {
      label: t("graphics.side.wallpapers", "Wallpapers"), key: "Z",
      run: function() {
        if (!tab.hub) return
        tab.hub.dismiss()
        tab.hub.run(["omarchy-shell", "shell", "summon", "omarchy.image-picker", "{\"source\":\"backgrounds\"}"])
      }
    },
    {
      label: t("graphics.side.theme", "Theme"), key: "X",
      run: function() {
        if (!tab.hub) return
        tab.hub.dismiss()
        tab.hub.run(["omarchy-shell", "shell", "summon", "omarchy.menu", "{\"menu\":\"theme\"}"])
      }
    }
  ]
}
