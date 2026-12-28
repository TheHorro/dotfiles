import QtQuick
import Quickshell
import Quickshell.Io
import "../search.js" as Search

// File browser for queries starting with "~" or "/": "~/Doc" lists ~ filtered by "Doc"
Item {
  id: root
  required property var launcher
  property string dir: ""          // absolute path of the listed folder
  property var entries: []         // [{name, dir}]

  function expand(p) {
    return p.startsWith("~") ? launcher.home + p.slice(1) : p
  }
  function shorten(p) {
    return p.startsWith(launcher.home) ? "~" + p.slice(launcher.home.length) : p
  }

  function split(text) {
    const full = expand(text)
    const cut = full.lastIndexOf("/")
    return { dir: cut <= 0 ? "/" : full.slice(0, cut), filter: full.slice(cut + 1) }
  }

  // called when the query changes; lists the folder if it is a new one
  function prepare(text) {
    const d = split(text).dir
    if (d === dir)
      return
    dir = d
    entries = []
    ls.running = false
    ls.running = true
  }

  function items(text) {
    const p = split(text)
    if (p.dir !== dir)
      return []
    const d = dir
    const filter = p.filter
    const showHidden = filter.startsWith(".")
    const all = entries.filter(e => showHidden || !e.name.startsWith(".")).map(e => ({
          key: "file:" + d + "/" + e.name,
          name: e.name + (e.dir ? "/" : ""),
          sub: "",
          icon: "",
          glyph: e.dir ? "\uf07b" : "\uf15b",
          group: shorten(d === "/" ? "/" : d + "/"),
          provider: "files",
          data: { path: (d === "/" ? "" : d) + "/" + e.name, dir: e.dir }
        }))
    if (filter === "")
      return all
    return Search.rank(all, filter.toLowerCase(), null)
  }

  function activate(item, alt) {
    if (item.data.dir) {
      launcher.setQuery(shorten(item.data.path) + "/")
      return false
    }
    if (launcher.pickFor)
      launcher.providerFor(launcher.pickFor).launch(launcher.pickFor.data, item.data.path, false)
    else
      launcher.spawn(["xdg-open", item.data.path])
    return true
  }

  Process {
    id: ls
    command: ["ls", "-1ApL", "--group-directories-first", "--", root.dir]
    stdout: StdioCollector {
      onStreamFinished: root.entries = text.split("\n").filter(l => l !== "").map(l => l.endsWith("/")
        ? { name: l.slice(0, -1), dir: true } : { name: l, dir: false })
    }
  }
}
