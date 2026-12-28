pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Networking

Singleton {
  id: root

  property bool nightLight: false
  property real brightness: 0
  property string uptime: ""

  readonly property bool bluetooth: Bluetooth.defaultAdapter ? Bluetooth.defaultAdapter.enabled :
                                                               false
  readonly property var btConnected: Bluetooth.defaultAdapter
                                     ? Bluetooth.defaultAdapter.devices.values.filter(d
                                                                                      => d.connected) :
                                       []

  // ---------- network (NetworkManager via Quickshell.Networking) ----------
  readonly property var devices: Networking.devices.values
  readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) ?? null
  readonly property bool ethernet: devices.some(d => d.type === DeviceType.Wired && d.connected)
  readonly property bool wifi: Networking.wifiEnabled
  property bool networkWatch: false   // set by the control center while open: scan for networks

  // [{ssid, signal, secure, inUse, known, net}] strongest first, connected on top
  readonly property var wifiNetworks: {
    if (!wifiDevice)
      return []
    const best = {}
    for (const n of wifiDevice.networks.values) {
      if (!n.name)
        continue
      const s = n.signalStrength
      const item = {
        ssid: n.name,
        signal: Math.round(s <= 1 ? s * 100 : s),
        secure: n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Owe,
        inUse: n.connected,
        known: n.known,
        net: n
      }
      const old = best[n.name]
      if (!old || item.inUse || (!old.inUse && item.signal > old.signal))
        best[n.name] = item
    }
    return Object.values(best).sort((a, b) => (b.inUse - a.inUse) || (b.signal - a.signal))
  }
    readonly property string wifiSsid: wifiNetworks.find(n => n.inUse)?.ssid ?? ""
    readonly property bool connecting: wifiNetworks.some(n => n.net.stateChanging)
    property string netStatus: ""

    Binding {
    when: root.wifiDevice !== null
    target: root.wifiDevice
    property: "scannerEnabled"
    value: root.networkWatch
  }

    // Report failed connection attempts in the Wi-Fi panel
    Instantiator {
    model: root.wifiDevice ? root.wifiDevice.networks : []
    delegate: Connections {
    required property var modelData
    target: modelData
    function onConnectionFailed(reason) {
    root.netStatus = "Could not connect to " + modelData.name + " (" + ConnectionFailReason.toString(
    reason) + ")"
  }
    function onConnectedChanged() {
    if (modelData.connected)
    root.netStatus = ""
  }
  }
  }

    function scan() {
    if (wifiDevice)
    wifiDevice.scannerEnabled = true
  }

    function connectWifi(ssid, password) {
    const n = wifiNetworks.find(x => x.ssid === ssid)
    if (!n)
    return
    netStatus = ""
    if (password)
    n.net.connectWithPsk(password)
    else
    n.net.connect()
  }

    function disconnectWifi() {
    if (wifiDevice)
    wifiDevice.disconnect()
  }

    function toggleWifi() {
    Networking.wifiEnabled = !Networking.wifiEnabled
  }

    // ---------- everything else ----------
    PersistentProperties {
    id: persist
    reloadableId: "controls"
    property bool caffeine: false
  }
    property alias caffeine: persist.caffeine

    function refresh() {
    nightProc.running = true
    brightProc.running = true
    uptimeProc.running = true
  }

    function toggleBluetooth() {
    if (Bluetooth.defaultAdapter)
    Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled
  }

    function toggleNightLight() {
    Quickshell.execDetached(nightLight ? ["pkill", "-x", "hyprsunset"] : ["hyprsunset", "-t",
    "4000"])
    nightLight = !nightLight
  }

    function setBrightness(v) {
    brightness = Math.max(0.01, Math.min(1, v))
    brightTimer.restart()
  }

    Timer {
    id: brightTimer
    interval: 60
    onTriggered: Quickshell.execDetached(["brightnessctl", "set", Math.round(root.brightness * 100)
    + "%"])
  }

    Process {
    id: caffeineProc
    running: root.caffeine
    command: ["systemd-inhibit", "--what=idle", "--who=quickshell", "--why=Caffeine", "sleep",
    "infinity"]
  }

    Process {
    id: nightProc
    command: ["pgrep", "-x", "hyprsunset"]
    onExited: code => root.nightLight = (code === 0)
  }

    Process {
    id: brightProc
    command: ["brightnessctl", "-m"]
    stdout: StdioCollector {
    onStreamFinished: {
    const pct = parseInt(text.split(",")[3])
    if (!isNaN(pct))
    root.brightness = pct / 100
  }
  }
  }

    Process {
    id: uptimeProc
    command: ["uptime", "-p"]
    stdout: StdioCollector {
    onStreamFinished: root.uptime = text.trim().replace(/^up /, "")
  }
  }

    Component.onCompleted: refresh()
  }
