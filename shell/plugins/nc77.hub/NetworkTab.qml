// NETWORK: Wi-Fi (switch and the networks in range), the wired connections,
// VPN connections and Bluetooth (switch and devices). Each part talks to the
// system the way upstream's panels do (shell/plugins/panels/network and
// bluetooth, Omarchy 4.5):
//   - Wi-Fi through Quickshell.Networking (NetworkManager): the switch is
//     Networking.wifiEnabled, a network connects with connect() or, when it
//     asks for a password, connectWithPsk(password) (the password goes from
//     the dialog's field straight to NetworkManager; it is never logged nor
//     written anywhere of ours); disconnect() and forget() as upstream. The
//     device scans while the hub is open.
//   - Wired and VPN connections from NetworkManager (nmcli), read again on
//     each change `nmcli monitor` reports while the tab is open; connect and
//     disconnect with nmcli device / connection up|down.
//   - Bluetooth through Quickshell.Bluetooth; the switch is
//     omarchy-bluetooth-power, the devices pair, connect, disconnect and
//     forget through omarchy-bluetooth-device. The adapter discovers while
//     the tab is open.
// Disconnecting and forgetting ask first (the hub's confirm dialog).
// Hardware the machine lacks shows one dim row. A test can show sample Wi-Fi
// networks and Bluetooth devices instead (Hub.qml preview): their actions
// only record what they would do (info.did).
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Bluetooth
import "kit"

HubTab {
  id: tab

  readonly property var preview: hub && hub.preview ? hub.preview : ({})
  readonly property bool wifiPreview: Array.isArray(preview.wifi)
  readonly property bool btPreview: Array.isArray(preview.bluetooth)

  // ---- Wi-Fi (NetworkManager through Quickshell.Networking) ----
  readonly property var devices: Networking.devices ? Networking.devices.values : []
  readonly property var wifiDevice: findDevice(DeviceType.Wifi)
  readonly property var networks: wifiDevice && wifiDevice.networks ? wifiDevice.networks.values : []
  readonly property bool hasWifi: wifiPreview || !!wifiDevice
  // The preview's switch, kept here; the real one is Networking's.
  property bool previewWifiOn: true
  readonly property bool wifiOn: wifiPreview ? previewWifiOn : Networking.wifiEnabled
  // The networks as rows ({ ssid }); values are looked up live (wifiOf).
  property var wifiRows: []
  property var scanned: null

  // ---- Wired and VPN (NetworkManager through nmcli) ----
  // [{ device, state, connection, ip }] and [{ uuid, type, active, name }]
  property var wired: []
  property var vpns: []
  // Which there are (the rows' structure), changed only when that changes.
  property var wiredDevs: []
  property var vpnIds: []
  property bool netRead: false
  property bool netAgain: false

  // ---- Bluetooth (BlueZ through Quickshell.Bluetooth) ----
  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool hasBt: btPreview || !!adapter
  property bool previewBtOn: true
  readonly property bool btOn: btPreview ? previewBtOn : !!(adapter && adapter.enabled)
  readonly property var btDevices: Bluetooth.devices ? Bluetooth.devices.values : []
  property var btRows: []
  property bool discovering: false

  // What a preview row's action would have done (scene checks).
  property string did: ""

  function findDevice(type): var {
    let fallback = null
    for (let i = 0; i < devices.length; i++) {
      let d = devices[i]
      if (!d || d.type !== type) continue
      if (d.connected) return d
      if (!fallback) fallback = d
    }
    return fallback
  }

  function same(a, b): bool {
    return JSON.stringify(a) === JSON.stringify(b)
  }

  // ---- Wi-Fi ----

  function networkFor(ssid): var {
    for (let i = 0; i < networks.length; i++)
      if (networks[i] && networks[i].name === ssid) return networks[i]
    return null
  }

  // One network's state, from the preview or the live object.
  function wifiOf(ssid): var {
    let list = preview.wifi
    if (Array.isArray(list)) {
      for (let i = 0; i < list.length; i++)
        if (list[i] && String(list[i].ssid) === ssid) {
          let p = list[i]
          return { connected: p.connected === true, known: p.known === true, signal: Number(p.signal) || 0, secure: p.secure !== false, eap: p.eap === true, busy: false }
        }
      return null
    }
    let n = networkFor(ssid)
    if (!n) return null
    return {
      connected: !!n.connected, known: !!n.known, signal: Math.round((n.signalStrength || 0) * 100),
      secure: n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Owe,
      eap: n.security === WifiSecurityType.Wpa2Eap || n.security === WifiSecurityType.WpaEap,
      busy: !!n.stateChanging
    }
  }

  // Connected first, then known, then by strength (upstream's order).
  function snapshotWifi() {
    let rows = []
    if (wifiPreview) {
      rows = preview.wifi.filter(function(p) { return p && p.ssid }).map(function(p) {
        return { ssid: String(p.ssid), connected: p.connected === true, known: p.known === true, signal: Number(p.signal) || 0 }
      })
    } else {
      for (let i = 0; i < networks.length; i++) {
        let n = networks[i]
        if (n && n.name) rows.push({ ssid: String(n.name), connected: !!n.connected, known: !!n.known, signal: Math.round((n.signalStrength || 0) * 100) })
      }
    }
    rows.sort(function(a, b) {
      if (a.connected !== b.connected) return a.connected ? -1 : 1
      if (a.known !== b.known) return a.known ? -1 : 1
      return b.signal - a.signal
    })
    let next = rows.map(function(r) { return { ssid: r.ssid } })
    if (!same(next, wifiRows)) wifiRows = next
  }

  function setWifi(on) {
    if (wifiPreview) previewWifiOn = on
    else Networking.wifiEnabled = on
  }

  function wifiActions(ssid): var {
    let w = wifiOf(ssid)
    if (!w || w.busy) return []
    let out = []
    if (w.connected) out.push({ key: "ENTER", label: t("network.disconnect", "Disconnect"), run: function() { tab.askDisconnect(ssid) } })
    else if (!w.eap) out.push({ key: "ENTER", label: t("network.connect", "Connect"), run: function() { tab.connect(ssid) } })
    if (w.known && !w.connected) out.push({ key: "F", label: t("network.forget", "Forget"), run: function() { tab.askForget(ssid) } })
    return out
  }

  function connect(ssid) {
    let w = wifiOf(ssid)
    if (!w || !hub) return
    if (w.secure && !w.known) {
      hub.ask({
        kind: "confirm", icon: "network-node", input: "password",
        text: t("network.ask", "Enter the password for %1").replace("%1", ssid),
        placeholder: t("network.password", "Password"),
        confirmText: t("network.connect", "Connect")
      }, function(password) {
        if (password === "") return
        if (tab.wifiPreview) tab.did = "connect " + ssid + " with a password"
        else {
          let n = tab.networkFor(ssid)
          if (n) n.connectWithPsk(password)
        }
      })
      return
    }
    if (wifiPreview) did = "connect " + ssid
    else {
      let n = networkFor(ssid)
      if (n) n.connect()
    }
  }

  function askDisconnect(ssid) {
    hub.ask({
      text: t("network.ask.disconnect", "Disconnect from %1?").replace("%1", ssid),
      detail: t("network.ask.disconnect.detail", "This machine goes offline until it joins a network again."),
      icon: "network-node", confirmText: t("network.disconnect", "Disconnect")
    }, function() {
      if (tab.wifiPreview) tab.did = "disconnect " + ssid
      else {
        let n = tab.networkFor(ssid)
        if (n) n.disconnect()
      }
    })
  }

  function askForget(ssid) {
    hub.ask({
      text: t("network.ask.forget", "Forget %1?").replace("%1", ssid),
      detail: t("network.ask.forget.detail", "Its saved password is removed."),
      icon: "network-node", confirmText: t("network.forget", "Forget")
    }, function() {
      if (tab.wifiPreview) tab.did = "forget " + ssid
      else {
        let n = tab.networkFor(ssid)
        if (n) n.forget()
      }
    })
  }

  // The scanner runs while the hub shows this tab (upstream: while its panel
  // is open); the device it was turned on for is the one turned off.
  function scan(on) {
    if (scanned && scanned !== wifiDevice) scanned.scannerEnabled = false
    scanned = on ? wifiDevice : null
    if (scanned) scanned.scannerEnabled = true
  }

  // ---- Wired and VPN ----

  function readNet() {
    if (netQuery.running) {
      netAgain = true
      return
    }
    netQuery.running = true
  }

  function parseNet(text) {
    let w = [], v = []
    String(text).split("\n").forEach(function(line) {
      let f = line.split("\t")
      if (f[0] === "eth" && f.length >= 5) w.push({ device: f[1], state: f[2], connection: f[3], ip: f[4] })
      else if (f[0] === "vpn" && f.length >= 5) v.push({ uuid: f[1], type: f[2], active: f[3] === "yes", name: f.slice(4).join("\t") })
    })
    wired = w
    vpns = v
    let devs = w.map(function(e) { return e.device }), ids = v.map(function(e) { return e.uuid })
    if (!same(devs, wiredDevs)) wiredDevs = devs
    if (!same(ids, vpnIds)) vpnIds = ids
    netRead = true
  }

  function wiredOf(device): var {
    for (let i = 0; i < wired.length; i++)
      if (wired[i].device === device) return wired[i]
    return null
  }

  function vpnOf(uuid): var {
    for (let i = 0; i < vpns.length; i++)
      if (vpns[i].uuid === uuid) return vpns[i]
    return null
  }

  function wiredText(e): string {
    if (!e) return ""
    if (e.state === "connected") return e.ip !== "" ? e.ip.replace(/\/.*$/, "") : t("network.connected", "Connected")
    if (e.state === "unavailable") return t("network.unplugged", "Unplugged")
    if (e.state.indexOf("connecting") === 0) return t("network.connecting", "Connecting")
    return t("network.off", "Disconnected")
  }

  function wiredActions(device): var {
    let e = wiredOf(device)
    if (!e || e.state === "unavailable" || e.state === "unmanaged") return []
    if (e.state === "connected") return [{ key: "ENTER", label: t("network.disconnect", "Disconnect"), run: function() {
      tab.hub.ask({
        text: t("network.ask.disconnect", "Disconnect from %1?").replace("%1", e.connection || device),
        detail: t("network.ask.disconnect.detail", "This machine goes offline until it joins a network again."),
        icon: "network-node", confirmText: t("network.disconnect", "Disconnect")
      }, function() { tab.nm(["nmcli", "device", "disconnect", device]) })
    } }]
    return [{ key: "ENTER", label: t("network.connect", "Connect"), run: function() { tab.nm(["nmcli", "device", "connect", device]) } }]
  }

  function vpnActions(uuid): var {
    let e = vpnOf(uuid)
    if (!e) return []
    if (e.active) return [{ key: "ENTER", label: t("network.disconnect", "Disconnect"), run: function() {
      tab.hub.ask({
        text: t("network.ask.disconnect", "Disconnect from %1?").replace("%1", e.name),
        icon: "network-node", confirmText: t("network.disconnect", "Disconnect")
      }, function() { tab.nm(["nmcli", "connection", "down", "uuid", uuid]) })
    } }]
    return [{ key: "ENTER", label: t("network.connect", "Connect"), run: function() { tab.nm(["nmcli", "connection", "up", "uuid", uuid]) } }]
  }

  function nm(argv) {
    if (hub) hub.run(argv)
  }

  // ---- Bluetooth ----

  function named(d): bool {
    let label = String(d.deviceName || d.name || "").trim()
    return label !== "" && !/^([0-9a-f]{2}[:-]){5}[0-9a-f]{2}$/i.test(label)
  }

  function btOf(address): var {
    if (btPreview) {
      let list = preview.bluetooth
      for (let i = 0; i < list.length; i++)
        if (list[i] && String(list[i].address) === address) {
          let p = list[i]
          return { name: String(p.name || address), connected: p.connected === true, paired: p.paired === true || p.connected === true }
        }
      return null
    }
    for (let i = 0; i < btDevices.length; i++) {
      let d = btDevices[i]
      if (d && d.address === address) return { name: String(d.deviceName || d.name || address), connected: !!d.connected, paired: !!(d.paired || d.bonded || d.trusted), device: d }
    }
    return null
  }

  function snapshotBt() {
    let rows = []
    if (btPreview) {
      rows = preview.bluetooth.filter(function(p) { return p && p.address }).map(function(p) {
        return { address: String(p.address), connected: p.connected === true, paired: p.paired === true }
      })
    } else {
      for (let i = 0; i < btDevices.length; i++) {
        let d = btDevices[i]
        if (d && d.address && named(d)) rows.push({ address: String(d.address), connected: !!d.connected, paired: !!(d.paired || d.bonded || d.trusted) })
      }
    }
    rows.sort(function(a, b) {
      if (a.connected !== b.connected) return a.connected ? -1 : 1
      if (a.paired !== b.paired) return a.paired ? -1 : 1
      return 0
    })
    let next = rows.map(function(r) { return { address: r.address } })
    if (!same(next, btRows)) btRows = next
  }

  function setBt(on) {
    if (btPreview) previewBtOn = on
    else if (hub) hub.run(["omarchy-bluetooth-power", on ? "on" : "off"])
  }

  function btRun(action, address) {
    if (btPreview) did = action + " " + address
    else if (hub) hub.run(["omarchy-bluetooth-device", action, address])
  }

  function btText(address): string {
    let b = btOf(address)
    if (!b) return ""
    return b.connected ? t("network.connected", "Connected") : b.paired ? t("bluetooth.paired", "Paired") : ""
  }

  function btActions(address): var {
    let b = btOf(address)
    if (!b) return []
    let out = []
    if (b.connected) out.push({ key: "ENTER", label: t("network.disconnect", "Disconnect"), run: function() {
      tab.hub.ask({
        text: t("bluetooth.ask.disconnect", "Disconnect %1?").replace("%1", b.name),
        icon: "network-node", confirmText: t("network.disconnect", "Disconnect")
      }, function() { tab.btRun("disconnect", address) })
    } })
    else if (b.paired) out.push({ key: "ENTER", label: t("network.connect", "Connect"), run: function() { tab.btRun("connect", address) } })
    else out.push({ key: "ENTER", label: t("bluetooth.pair", "Pair"), run: function() { tab.btRun("pair", address) } })
    if (b.paired) out.push({ key: "F", label: t("network.forget", "Forget"), run: function() {
      tab.hub.ask({
        text: t("bluetooth.ask.forget", "Forget %1?").replace("%1", b.name),
        detail: t("bluetooth.ask.forget.detail", "It has to be paired again before it connects."),
        icon: "network-node", confirmText: t("network.forget", "Forget")
      }, function() { tab.btRun("forget", address) })
    } })
    return out
  }

  // Discovery while the tab is open, as upstream's panel does; stopped
  // again only if this tab started it.
  function discover(on) {
    if (!adapter) return
    if (on && adapter.enabled && !adapter.discovering) {
      adapter.discovering = true
      discovering = true
    } else if (!on && discovering) {
      adapter.discovering = false
      discovering = false
    }
  }

  onNetworksChanged: Qt.callLater(snapshotWifi)
  onPreviewChanged: {
    Qt.callLater(snapshotWifi)
    Qt.callLater(snapshotBt)
  }
  onBtDevicesChanged: Qt.callLater(snapshotBt)
  onWifiDeviceChanged: scan(true)
  onBtOnChanged: if (btOn) discover(true)
  Component.onCompleted: {
    snapshotWifi()
    snapshotBt()
    scan(true)
    discover(true)
    readNet()
  }
  Component.onDestruction: {
    scan(false)
    discover(false)
  }

  // Each network's own changes (connected, known, strength) reorder the list.
  Instantiator {
    model: tab.wifiPreview ? [] : tab.networks

    Connections {
      required property var modelData

      target: modelData
      ignoreUnknownSignals: true
      function onConnectedChanged() { Qt.callLater(tab.snapshotWifi) }
      function onKnownChanged() { Qt.callLater(tab.snapshotWifi) }
    }
  }

  Instantiator {
    model: tab.btPreview ? [] : tab.btDevices

    Connections {
      required property var modelData

      target: modelData
      ignoreUnknownSignals: true
      function onConnectedChanged() { Qt.callLater(tab.snapshotBt) }
      function onPairedChanged() { Qt.callLater(tab.snapshotBt) }
      function onNameChanged() { Qt.callLater(tab.snapshotBt) }
    }
  }

  // NetworkManager's own change feed: each line is a change, the wired and
  // VPN state is read again (at most one read at a time, one more queued).
  Process {
    running: true
    command: ["nmcli", "monitor"]
    stdout: SplitParser {
      onRead: Qt.callLater(tab.readNet)
    }
  }

  Process {
    id: netQuery

    command: ["sh", "-c", "nmcli -t --escape no -f DEVICE,TYPE,STATE,CONNECTION device status 2>/dev/null | while IFS=: read -r dev type state con; do [ \"$type\" = ethernet ] || continue; ip=$(ip -4 -o addr show dev \"$dev\" 2>/dev/null | awk '{print $4; exit}'); printf 'eth\\t%s\\t%s\\t%s\\t%s\\n' \"$dev\" \"${state%% *}\" \"$con\" \"$ip\"; done; nmcli -t --escape no -f UUID,TYPE,ACTIVE,NAME connection show 2>/dev/null | while IFS=: read -r uuid type active name; do case $type in vpn|wireguard) printf 'vpn\\t%s\\t%s\\t%s\\t%s\\n' \"$uuid\" \"$type\" \"$active\" \"$name\";; esac; done"]
    stdout: StdioCollector {
      id: netOut

      onStreamFinished: tab.parseNet(netOut.text)
    }
    onExited: if (tab.netAgain) {
      tab.netAgain = false
      Qt.callLater(tab.readNet)
    }
  }

  info: ({
    wifiDevice: wifiDevice ? String(wifiDevice.name) : null, wifiOn: wifiOn, preview: wifiPreview || btPreview,
    networks: wifiRows.map(function(r) { return r.ssid }),
    wired: wired, vpns: vpns.map(function(v) { return { name: v.name, type: v.type, active: v.active } }),
    bluetooth: hasBt ? { on: btOn, devices: btRows.map(function(r) { return r.address }) } : null,
    did: did
  })

  rows: {
    let out = [{ band: t("network.wifi", "Wi-Fi") }]
    if (!hasWifi) out.push({ label: t("network.noWifi", "No Wi-Fi adapter on this machine"), control: "note" })
    else {
      out.push({
        label: t("network.wifi", "Wi-Fi"), control: "toggle", reset: true,
        get: function() { return tab.wifiOn },
        set: tab.setWifi
      })
      if (!wifiOn) out.push({ label: t("network.wifiOff", "Wi-Fi is off"), control: "note" })
      else if (wifiRows.length === 0) out.push({ label: t("network.searching", "Searching for networks"), control: "note" })
      else wifiRows.forEach(function(r) {
        out.push({
          control: "item", label: r.ssid,
          value: function() { let w = tab.wifiOf(r.ssid); return w && w.connected ? tab.t("network.connected", "Connected") : w && w.busy ? tab.t("network.connecting", "Connecting") : w && w.known ? tab.t("network.saved", "Saved") : "" },
          active: function() { let w = tab.wifiOf(r.ssid); return !!(w && w.connected) },
          locked: function() { let w = tab.wifiOf(r.ssid); return !!(w && w.secure) },
          bars: function() { let w = tab.wifiOf(r.ssid); return w ? Math.max(1, Math.min(Tokens.shape.strength.bars, Math.ceil(w.signal / 100 * Tokens.shape.strength.bars))) : 0 },
          actions: function() { return tab.wifiActions(r.ssid) },
          enabled: function() { return !!tab.wifiOf(r.ssid) }
        })
      })
    }

    out.push({ band: t("network.wired", "Wired") })
    if (netRead && wiredDevs.length === 0) out.push({ label: t("network.noWired", "No wired adapter on this machine"), control: "note" })
    wiredDevs.forEach(function(device) {
      out.push({
        control: "item", label: function() { let w = tab.wiredOf(device); return w && w.connection !== "" ? w.connection : device },
        value: function() { return tab.wiredText(tab.wiredOf(device)) },
        active: function() { let w = tab.wiredOf(device); return !!(w && w.state === "connected") },
        actions: function() { return tab.wiredActions(device) }
      })
    })

    out.push({ band: t("network.vpn", "VPN") })
    if (vpnIds.length === 0) out.push({ label: t("network.noVpn", "No VPN connection is set up"), control: "note" })
    vpnIds.forEach(function(uuid) {
      out.push({
        control: "item", label: function() { let v = tab.vpnOf(uuid); return v ? v.name : uuid },
        value: function() { let v = tab.vpnOf(uuid); return v && v.active ? tab.t("network.connected", "Connected") : tab.t("network.off", "Disconnected") },
        active: function() { let v = tab.vpnOf(uuid); return !!(v && v.active) },
        actions: function() { return tab.vpnActions(uuid) }
      })
    })

    out.push({ band: t("bluetooth", "Bluetooth") })
    if (!hasBt) out.push({ label: t("bluetooth.none", "No Bluetooth adapter on this machine"), control: "note" })
    else {
      out.push({
        label: t("bluetooth", "Bluetooth"), control: "toggle", reset: true,
        get: function() { return tab.btOn },
        set: tab.setBt
      })
      if (!btOn) out.push({ label: t("bluetooth.off", "Bluetooth is off"), control: "note" })
      else if (btRows.length === 0) out.push({ label: t("bluetooth.searching", "Searching for devices"), control: "note" })
      else btRows.forEach(function(r) {
        out.push({
          control: "item", label: function() { let b = tab.btOf(r.address); return b ? b.name : r.address },
          value: function() { return tab.btText(r.address) },
          active: function() { let b = tab.btOf(r.address); return !!(b && b.connected) },
          actions: function() { return tab.btActions(r.address) },
          enabled: function() { return !!tab.btOf(r.address) }
        })
      })
    }
    return out
  }

  side: [
    {
      label: t("network.side.panel", "Network Panel"), key: "Z",
      run: function() {
        if (!tab.hub) return
        tab.hub.dismiss()
        tab.hub.run(["omarchy-shell", "shell", "summon", "omarchy.network", "{}"])
      }
    },
    {
      label: t("network.side.bluetooth", "Bluetooth Panel"), key: "X",
      run: function() {
        if (!tab.hub) return
        tab.hub.dismiss()
        tab.hub.run(["omarchy-shell", "shell", "summon", "omarchy.bluetooth", "{}"])
      }
    }
  ]
}
