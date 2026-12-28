import QtQuick
import Quickshell
import Quickshell.Io

// Calculator and unit conversion via qalc, e.g. "2*pi" or "5 km to mi"
Item {
  id: root
  required property var launcher

  property string expr: ""
  property string resultFor: ""
  property string result: ""

  // Only ask qalc when the text looks like math, not like an app name
  function looksLikeMath(t) {
    return /\d/.test(t) && (/[-+*\/^%()=!]/.test(t) || /\s(to|in)\s/.test(t)
                            || /^(sqrt|sin|cos|tan|log|ln|exp|abs)\b/.test(t))
  }

  // called when the query changes; starts qalc after a short pause
  function prepare(text) {
    const t = text.trim()
    if (!looksLikeMath(t) || t === expr)
      return
    expr = t
    debounce.restart()
  }

  function items(text) {
    const t = text.trim()
    if (!looksLikeMath(t) || resultFor !== t || result === "" || result === t)
      return []
    return [{
        key: "math:" + t,
        name: result,
        sub: t + "  ·  Enter to copy",
        icon: "",
        glyph: "\uf1ec",
        group: "Math",
        provider: "math",
        data: result
      }]
  }

  function activate(item, alt) {
    Quickshell.execDetached(["wl-copy", "--", item.data])
    return true
  }

  Timer {
    id: debounce
    interval: 120
    onTriggered: {
      proc.running = false
      proc.command = ["qalc", "-t", "--", root.expr]
      proc.running = true
    }
  }

  Process {
    id: proc
    property string forExpr: ""
    onStarted: forExpr = root.expr
    stdout: StdioCollector {
      onStreamFinished: {
        const r = text.trim().split("\n").pop()
        root.result = r.startsWith("error") ? "" : r
        root.resultFor = proc.forExpr
      }
    }
  }
}
