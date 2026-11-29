// POWER: the power profile, the battery, and when the screen idles.
//
// Everything goes through what upstream's own panels and commands use:
// - Profile: the list and the active one from omarchy-powerprofiles-list
//   (read again whenever power-profiles-daemon reports a change, through
//   Quickshell's PowerProfiles), set with omarchy-powerprofiles-set for the
//   current power source, as the power panel does
//   (shell/plugins/panels/power).
// - Battery: UPower's display device, read as UPower signals it; no battery,
//   one dim row.
// - Screensaver after / Lock after: shell.json's idle.screensaver and
//   idle.lock in seconds (manual "Toggles, Idle & the Screensaver"; 0 is
//   never), written with omarchy-shell-config's commit, the helper every
//   shell.json command uses, which also tells the shell to read it again.
// - Stay Awake: omarchy-toggle-idle, read back from the flag file it keeps.
// Nothing here polls: the tab follows files, UPower and the profile daemon.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Qt.labs.folderlistmodel
import "kit"

HubTab {
  id: tab

  readonly property string home: Quickshell.env("HOME")
  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"
  readonly property string stayAwakePath: home + "/.local/state/omarchy/indicators/stay-awake"

  // Profiles the daemon offers, in upstream's order, and the active one.
  property var profiles: []
  property string profile: ""
  property bool profilesRead: false

  // shell.json as the shell reads it: the user's file, else Omarchy's.
  readonly property var shellConfig: userShell.content && userShell.content.idle !== undefined ? userShell.content : defaultShell.content
  readonly property var idleConfig: shellConfig && shellConfig.idle ? shellConfig.idle : ({})
  readonly property var defaultIdle: defaultShell.content && defaultShell.content.idle ? defaultShell.content.idle : ({})
  // Choices for the idle times, in seconds; 0 is never.
  readonly property var idleChoices: [0, 60, 150, 300, 600, 900, 1800, 3600]

  readonly property bool stayAwake: stayFlag.count > 0

  readonly property var battery: UPower.displayDevice
  readonly property bool hasBattery: !!(battery && battery.isPresent)

  function profileName(name) {
    let english = String(name).split("-").map(function(w) { return w.charAt(0).toUpperCase() + w.slice(1) }).join(" ")
    return t("power.profile." + name, english)
  }

  function setProfile(index) {
    if (index < 0 || index >= profiles.length) return
    profile = profiles[index]
    run(["omarchy-powerprofiles-set", UPower.onBattery ? "battery" : "ac", profiles[index]])
  }

  function readProfiles() {
    if (!profileList.running) profileList.running = true
  }

  // Seconds of shell.json's idle.<key>; upstream's default when unset.
  function idleSeconds(key) {
    let v = Number(idleConfig[key])
    if (isFinite(v) && v >= 0) return Math.floor(v)
    v = Number(defaultIdle[key])
    return isFinite(v) && v >= 0 ? Math.floor(v) : 0
  }

  // The choices, with the configured value among them when it is not one.
  function idleOptions(key) {
    let list = idleChoices.slice(), now = idleSeconds(key)
    if (list.indexOf(now) < 0) {
      list.push(now)
      list.sort(function(a, b) { return a - b })
    }
    return list
  }

  function idleText(seconds) {
    if (seconds <= 0) return t("power.idle.never", "Never")
    if (seconds < 60) return t("power.idle.seconds", "%1 s").replace("%1", seconds)
    if (seconds < 3600) return t("power.idle.minutes", "%1 min").replace("%1", Math.round(seconds / 6) / 10)
    return t("power.idle.hours", "%1 h").replace("%1", Math.round(seconds / 360) / 10)
  }

  // `choice` is an index into idleOptions(key), or { seconds } (DEFAULTS).
  // Changes made together (DEFAULTS sets both) go in one commit.
  function setIdle(key, choice) {
    let list = idleOptions(key)
    let seconds = typeof choice === "object" && choice ? Number(choice.seconds) : list[choice]
    if (!(seconds >= 0)) return
    let next = Object.assign({}, pendingIdle)
    next[key] = Math.floor(seconds)
    pendingIdle = next
    Qt.callLater(flushIdle)
  }

  property var pendingIdle: ({})

  function flushIdle() {
    let keys = Object.keys(pendingIdle)
    if (keys.length === 0) return
    let program = keys.map(function(k) { return ".idle." + k + " = " + tab.pendingIdle[k] }).join(" | ")
    pendingIdle = {}
    settle(["bash", "-c", "source omarchy-shell-config && commit \"$1\"", "omarchy-2077-hub", program])
  }

  function duration(seconds) {
    let minutes = Math.round(Number(seconds) / 60)
    if (!(minutes > 0)) return t("power.battery.unknown", "Unknown")
    let h = Math.floor(minutes / 60), m = minutes % 60
    if (h === 0) return t("power.idle.minutes", "%1 min").replace("%1", m)
    return t("power.duration", "%1 h %2 min").replace("%1", h).replace("%2", m)
  }

  function batteryState() {
    if (!hasBattery) return ""
    let s = battery.state
    if (s === UPowerDeviceState.Charging) return t("power.battery.charging", "Charging")
    if (s === UPowerDeviceState.Discharging) return t("power.battery.discharging", "On Battery")
    if (s === UPowerDeviceState.FullyCharged) return t("power.battery.full", "Fully Charged")
    if (s === UPowerDeviceState.PendingCharge) return t("power.battery.holding", "Holding Charge")
    return t("power.battery.idle", "Plugged In")
  }

  // A command that changes shell.json: the shell reloads its plugins, so
  // the hub opens itself again afterwards (Hub.runAndReturn).
  function settle(argv) {
    if (hub) hub.runAndReturn(argv)
    else run(argv)
  }

  function run(argv) {
    queued = queued.concat([argv])
    pump()
  }

  function pump() {
    if (toolRun.running || queued.length === 0) return
    toolRun.command = queued[0]
    queued = queued.slice(1)
    toolRun.running = true
  }

  // Commands asked for while one runs, run in turn.
  property var queued: []

  Component.onCompleted: readProfiles()

  // The daemon reports a change made anywhere (powerprofilesctl, the bar,
  // a hotkey): the list is read again.
  Connections {
    target: PowerProfiles

    function onProfileChanged() {
      tab.readProfiles()
    }
  }

  Process {
    id: profileList

    command: ["omarchy-powerprofiles-list", "--active-state"]
    stdout: StdioCollector {
      id: listed

      onStreamFinished: {
        let names = [], active = ""
        String(listed.text).split("\n").forEach(function(line) {
          let parts = line.trim().split("\t")
          if (!parts[0]) return
          names.push(parts[0])
          if (parts[1] === "1") active = parts[0]
        })
        if (JSON.stringify(names) !== JSON.stringify(tab.profiles)) tab.profiles = names
        tab.profile = active
        tab.profilesRead = true
      }
    }
  }

  // Omarchy's commands; afterwards what they changed is read again.
  Process {
    id: toolRun

    onExited: {
      userShell.reload()
      tab.readProfiles()
    }
    // The next command goes now. Not from onExited: the process still
    // reports running while it signals its exit.
    onRunningChanged: if (!running) tab.pump()
  }

  JsonFile {
    id: userShell

    path: tab.configHome + "/omarchy/shell.json"
  }

  FileView {
    id: defaultShell

    property var content: ({})

    path: Quickshell.env("OMARCHY_PATH") + "/config/omarchy/shell.json"
    printErrors: false
    onLoaded: {
      try {
        defaultShell.content = JSON.parse(defaultShell.text() || "{}") || {}
      } catch (e) {
        defaultShell.content = {}
      }
    }
  }

  // Made if missing, so the listing below can watch it.
  Process {
    running: true
    command: ["mkdir", "-p", tab.stayAwakePath.replace(/\/[^\/]*$/, "")]
    onExited: stayFlag.folder = "file://" + tab.stayAwakePath.replace(/\/[^\/]*$/, "")
  }

  FolderListModel {
    id: stayFlag

    nameFilters: [tab.stayAwakePath.replace(/^.*\//, "")]
    showDirs: false
    showHidden: true
  }

  info: ({
    profiles: profiles, profile: profile, battery: hasBattery, onBattery: UPower.onBattery,
    screensaver: idleSeconds("screensaver"), lock: idleSeconds("lock"), stayAwake: stayAwake
  })

  rows: {
    let out = [{ band: t("power.profile", "Power Profile") }]
    if (profiles.length > 0) {
      out.push({
        label: t("power.profile.mode", "Power Profile"), control: "selector",
        options: function() { return tab.profiles.map(tab.profileName) },
        get: function() { return Math.max(0, tab.profiles.indexOf(tab.profile)) },
        set: tab.setProfile,
        enabled: function() { return tab.profiles.length > 1 }
      })
    } else {
      out.push({ label: profilesRead ? t("power.profile.none", "Power profiles are not available") : t("power.profile.reading", "Reading power profiles"), control: "note" })
    }

    out.push({ band: t("power.battery", "Battery") })
    if (hasBattery) {
      out.push(
        {
          label: t("power.battery.charge", "Charge"), control: "stat",
          text: function() { return tab.hasBattery ? Math.round(tab.battery.percentage * 100) + "%" : "" },
          level: function() { return tab.hasBattery ? Math.max(0, Math.min(1, tab.battery.percentage)) : 0 }
        },
        {
          label: t("power.battery.state", "Status"), control: "stat",
          text: tab.batteryState
        },
        {
          label: function() { return tab.hasBattery && tab.battery.state === UPowerDeviceState.Charging ? tab.t("power.battery.toFull", "Time to Full") : tab.t("power.battery.left", "Time Left") },
          control: "stat",
          text: function() {
            if (!tab.hasBattery) return ""
            if (tab.battery.state === UPowerDeviceState.Charging) return tab.duration(tab.battery.timeToFull)
            if (tab.battery.state === UPowerDeviceState.Discharging) return tab.duration(tab.battery.timeToEmpty)
            return tab.t("power.battery.notCounting", "Not counting")
          }
        },
        {
          label: t("power.battery.rate", "Power Draw"), control: "stat",
          text: function() { return tab.hasBattery ? Math.abs(Math.round(tab.battery.changeRate * 10) / 10) + " W" : "" }
        },
        {
          label: t("power.battery.capacity", "Capacity"), control: "stat",
          text: function() { return tab.hasBattery ? Math.round(tab.battery.energyCapacity) + " Wh" : "" }
        },
        {
          label: t("power.battery.health", "Health"), control: "stat",
          text: function() { return tab.hasBattery && tab.battery.healthSupported ? Math.round(tab.battery.healthPercentage) + "%" : tab.t("power.battery.unknown", "Unknown") },
          level: function() { return tab.hasBattery && tab.battery.healthSupported ? Math.max(0, Math.min(1, tab.battery.healthPercentage / 100)) : -1 }
        }
      )
    } else {
      out.push({ label: t("power.battery.none", "No battery"), control: "note" })
    }

    out.push(
      { band: t("power.idle", "Idle") },
      {
        label: t("power.idle.screensaver", "Screensaver After"), control: "selector",
        reset: ({ seconds: Number(defaultIdle.screensaver) }),
        options: function() { return tab.idleOptions("screensaver").map(tab.idleText) },
        get: function() { return tab.idleOptions("screensaver").indexOf(tab.idleSeconds("screensaver")) },
        set: function(index) { tab.setIdle("screensaver", index) }
      },
      {
        label: t("power.idle.lock", "Lock After"), control: "selector",
        reset: ({ seconds: Number(defaultIdle.lock) }),
        options: function() { return tab.idleOptions("lock").map(tab.idleText) },
        get: function() { return tab.idleOptions("lock").indexOf(tab.idleSeconds("lock")) },
        set: function(index) { tab.setIdle("lock", index) }
      },
      {
        label: t("power.stayAwake", "Stay Awake"), control: "toggle", reset: false,
        get: function() { return tab.stayAwake },
        set: function(on) { tab.run(["omarchy-toggle-idle", on ? "stay-awake" : "allow-idle"]) }
      }
    )
    return out
  }

  side: [
    {
      label: t("power.side.screensaver", "Screensaver"), key: "Z",
      run: function() {
        if (!tab.hub) return
        // Run first: hiding the hub unloads it.
        tab.hub.run(["omarchy-launch-screensaver", "force"])
        tab.hub.dismiss()
      }
    }
  ]
}
