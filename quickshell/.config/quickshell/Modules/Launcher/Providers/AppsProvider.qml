import QtQuick
import Quickshell
import "../search.js" as Search

// Desktop applications, ranked by match and launch history
QtObject {
  id: root
  required property var launcher

  function items(text) {
    const q = text.trim().toLowerCase()
    const h = launcher.history
    const all = DesktopEntries.applications.values.filter(e => !e.noDisplay).map(e => ({
          key: "drun:" + e.id,
          name: e.name,
          sub: e.comment || e.genericName || "",
          icon: e.icon,
          glyph: "\uf2d0",
          group: "Apps",
          provider: "apps",
          data: e
        }))
    const hist = it => h[it.key] || 0
    if (q === "")
      return all.sort((a, b) => hist(b) - hist(a) || a.name.localeCompare(b.name))
    return Search.rank(all, q, hist)
  }

  function launch(e, file, inTerminal) {
    const argv = Search.stripFieldCodes(e.command).concat(file ? [file] : [])
    if (e.runInTerminal || inTerminal)
      launcher.spawn(launcher.terminal.concat(argv))
    else
      launcher.spawn(argv)
  }

  function activate(item, alt) {
    launcher.bump(item.key)
    launch(item.data, null, alt)
    return true
  }
}
