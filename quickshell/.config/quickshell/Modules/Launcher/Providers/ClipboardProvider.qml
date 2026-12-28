import QtQuick
import Quickshell
import Quickshell.Io
import "../search.js" as Search

// Clipboard history from cliphist (prefix ";")
Item {
  id: root
  required property var launcher
  property var entries: []         // [{id, text}]

  function reload() {
    listProc.running = false
    listProc.running = true
  }

  function items(text) {
    const q = text.trim().toLowerCase()
    const all = entries.map(e => {
      const img = e.text.startsWith("[[ binary data")
      return {
        key: "clip:" + e.id,
        name: img ? "Image" : e.text.replace(/\s+/g, " ").slice(0, 200),
        sub: img ? e.text.replace(/^\[\[ binary data |\]\]$/g, "") : "",
        icon: "",
        glyph: img ? "\uf03e" : "\uf0ea",
        group: "Clipboard",
        provider: "clipboard",
        data: e.id
      }
    })
    if (q === "")
      return all
    return all.filter(it => (it.name + " " + it.sub).toLowerCase().includes(q))
  }

  function activate(item, alt) {
    // decode to the original bytes (also images) and put them back on the clipboard
    Quickshell.execDetached(["sh", "-c", 'printf "%s\\t\\n" "$1" | cliphist decode | wl-copy', "sh", item.data])
    return true
  }

  Process {
    id: listProc
    command: ["cliphist", "list"]
    stdout: StdioCollector {
      onStreamFinished: root.entries = text.split("\n").filter(l => l.includes("\t")).map(l => {
        const i = l.indexOf("\t")
        return { id: l.slice(0, i), text: l.slice(i + 1) }
      })
    }
  }
}
