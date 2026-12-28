import QtQuick
import Quickshell
import qs.Services
import "../search.js" as Search

// Shell and session actions (prefix "/"), e.g. "/lock" or "/night"
QtObject {
  required property var launcher
  property string armed: ""         // action waiting for a second Enter

  readonly property var actions: [
    { id: "lock", name: "Lock", glyph: "\uf023", cmd: ["loginctl", "lock-session"] },
    { id: "logout", name: "Log out", glyph: "\uf2f5", cmd: ["hyprctl", "dispatch", "exit"], confirm: true },
    { id: "suspend", name: "Suspend", glyph: "\uf186", cmd: ["systemctl", "suspend"] },
    { id: "reboot", name: "Reboot", glyph: "\uf01e", cmd: ["systemctl", "reboot"], confirm: true },
    { id: "shutdown", name: "Shut down", glyph: "\uf011", cmd: ["systemctl", "poweroff"], confirm: true },
    { id: "night", name: "Toggle night light", glyph: "\uf186", fn: () => Controls.toggleNightLight() },
    { id: "caffeine", name: "Toggle caffeine", glyph: "\uf0f4", fn: () => Controls.caffeine = !Controls.caffeine },
    { id: "wifi", name: "Toggle Wi-Fi", glyph: "\uf1eb", fn: () => Controls.toggleWifi() },
    { id: "bluetooth", name: "Toggle Bluetooth", glyph: "\uf293", fn: () => Controls.toggleBluetooth() },
    { id: "dnd", name: "Toggle do not disturb", glyph: "\uf1f6", fn: () => Notifs.dnd = !Notifs.dnd },
    { id: "reload", name: "Reload Quickshell", glyph: "\uf021", fn: () => Quickshell.reload(true) }
  ]

  function items(text) {
    const q = text.trim().toLowerCase()
    const all = actions.map(a => ({
          key: "action:" + a.id,
          name: a.name,
          sub: armed === a.id ? "Press Enter again to " + a.name.toLowerCase() : "/" + a.id,
          icon: "",
          glyph: a.glyph,
          group: "Actions",
          provider: "actions",
          data: a
        }))
    if (q === "")
      return all
    return all.filter(it => it.data.id.startsWith(q) || Search.score(it, q) >= 400)
  }

  function activate(item, alt) {
    const a = item.data
    // logout, reboot and shutdown need a second Enter
    if (a.confirm && armed !== a.id) {
      armed = a.id
      return false
    }
    armed = ""
    if (a.fn)
      a.fn()
    else
      launcher.runLater(a.cmd)
    return true
  }
}
