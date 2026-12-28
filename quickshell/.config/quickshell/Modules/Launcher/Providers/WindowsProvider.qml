import QtQuick
import Quickshell
import Quickshell.Wayland
import "../search.js" as Search

// Open windows; only shown while searching
QtObject {
  required property var launcher

  function items(text) {
    const q = text.trim().toLowerCase()
    if (q === "")
      return []
    const all = ToplevelManager.toplevels.values.map(t => ({
          key: "win:" + t.appId + t.title,
          name: t.title || t.appId,
          sub: t.appId,
          icon: t.appId,
          glyph: "\uf2d0",
          group: "Windows",
          provider: "windows",
          data: t
        }))
    return Search.rank(all, q, null)
  }

  function activate(item, alt) {
    item.data.activate()
    return true
  }
}
