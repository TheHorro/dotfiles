import QtQuick
import Quickshell

// Always last: run the typed text as a command or search the web for it
QtObject {
  required property var launcher

  function items(text) {
    const t = text.trim()
    if (t === "")
      return []
    return [{
        key: "fallback:run",
        name: "Run  " + t,
        sub: "Shift+Enter opens it in the terminal",
        icon: "",
        glyph: "\uf120",
        group: "Other",
        provider: "fallback",
        data: { run: t }
      }, {
        key: "fallback:web",
        name: "Search the web for  " + t,
        sub: "DuckDuckGo",
        icon: "",
        glyph: "\uf002",
        group: "Other",
        provider: "fallback",
        data: { web: t }
      }]
  }

  function activate(item, alt) {
    if (item.data.run !== undefined) {
      const argv = ["sh", "-c", item.data.run]
      launcher.spawn(alt ? launcher.terminal.concat(argv) : argv)
    } else {
      launcher.spawn(["xdg-open", "https://duckduckgo.com/?q=" + encodeURIComponent(item.data.web)])
    }
    return true
  }
}
