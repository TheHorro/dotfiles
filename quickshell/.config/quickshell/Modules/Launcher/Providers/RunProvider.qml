import QtQuick
import Quickshell
import Quickshell.Io
import "../search.js" as Search

// Commands from PATH (prefix ">"); extra words are passed as arguments
Item {
  id: root
  required property var launcher
  property var commands: []

  function reload() {
    if (!proc.running)
      proc.running = true
  }

  function items(text) {
    const t = text.replace(/^\s+/, "")
    const word = t.split(/\s+/)[0].toLowerCase()
    const args = t.slice(t.split(/\s+/)[0].length)
    const h = launcher.history
    const all = commands.map(c => ({
          key: "run:" + c,
          name: c + args,
          sub: "",
          icon: "",
          glyph: "\uf120",
          group: "Commands",
          provider: "run",
          data: c + args,
          match: c
        }))
    const hist = it => h["run:" + it.match] || 0
    if (word === "")
      return all.sort((a, b) => hist(b) - hist(a)).slice(0, 200)
    return Search.rank(all.map(it => Object.assign({}, it, { name: it.match })), word, hist)
      .slice(0, 200).map(it => Object.assign(it, { name: it.data }))
  }

  function activate(item, alt) {
    launcher.bump("run:" + item.match)
    const argv = ["sh", "-c", item.data]
    launcher.spawn(alt ? launcher.terminal.concat(argv) : argv)
    return true
  }

  Process {
    id: proc
    command: ["sh", "-c", "IFS=:; find $1 -maxdepth 1 \\( -type f -o -type l \\) -executable -printf '%f\\n' 2>/dev/null | sort -u", "sh", root.launcher.userPath !== "" ? root.launcher.userPath : Quickshell.env("PATH")]
    stdout: StdioCollector {
      onStreamFinished: root.commands = text.split("\n").filter(l => l !== "")
    }
  }
}
