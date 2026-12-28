import QtQuick
import Quickshell
import Quickshell.Io

// Emoji search by Unicode name (prefix ":"); Enter copies, Shift+Enter types it if wtype exists
Item {
  id: root
  required property var launcher
  property var emoji: []           // [[char, name]]

  FileView {
    path: Qt.resolvedUrl("../emoji.json")
    onLoaded: root.emoji = JSON.parse(text())
  }

  function items(text) {
    const q = text.trim().toLowerCase()
    // "smile" should also find "smiling": drop common endings from longer words
    const words = q.split(/\s+/).filter(w => w).map(w => w.length > 4 ? w.replace(/(ing|es|e|s)$/, "") : w)
    const out = []
    for (const e of emoji) {
      if (words.every(w => e[1].includes(w)))
        out.push({
          key: "emoji:" + e[0],
          name: e[1],
          sub: "",
          icon: "",
          glyph: e[0],
          group: "Emoji",
          provider: "emoji",
          data: e[0]
        })
      if (out.length >= 200)
        break
    }
    return out
  }

  function activate(item, alt) {
    if (alt)
      Quickshell.execDetached(["sh", "-c", 'sleep 0.2; wtype -- "$1" || wl-copy -- "$1"', "sh", item.data])
    else
      Quickshell.execDetached(["wl-copy", "--", item.data])
    return true
  }
}
